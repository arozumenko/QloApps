<?php
/**
 * QloApps fork — local override
 *
 * Show payment module selectors to anonymous (pre-login) guests on the OPC page.
 * The actual order validation still enforces customer binding server-side; this
 * only lets the UI render the card selectors before the guest saves their info.
 *
 * Approach A: override _getPaymentMethods() and _assignPayment() in the core
 * OrderOpcControllerCore so no core file is touched.
 */

class OrderOpcController extends OrderOpcControllerCore
{
    /**
     * Override _assignPayment() so HOOK_TOP_PAYMENT also fires for anonymous
     * users (the parent gated it behind $this->isLogged).
     */
    protected function _assignPayment()
    {
        if ((bool)Configuration::get('PS_ADVANCED_PAYMENT_API')) {
            $this->context->smarty->assign(array(
                'HOOK_TOP_PAYMENT' => Hook::exec('displayPaymentTop'),
                'HOOK_PAYMENT'     => $this->_getPaymentMethods(),
                'HOOK_ADVANCED_PAYMENT' => Hook::exec('advancedPaymentOptions', array(), null, true),
                'link_conditions'  => $this->link_conditions
            ));
        } else {
            $this->context->smarty->assign(array(
                'HOOK_TOP_PAYMENT' => Hook::exec('displayPaymentTop'),
                'HOOK_PAYMENT'     => $this->_getPaymentMethods()
            ));
        }
    }

    /**
     * Override _getPaymentMethods() to:
     * 1. Remove the !$this->isLogged gate — payment modules render fine without a real customer.
     * 2. Remove the cart->id_customer existence check for anonymous visitors.
     * 3. Inject a minimal stub Customer into context before firing the hook so that
     *    any module that reads $context->customer->id without null-checks won't crash
     *    (id = 0 is the conventional "no customer" sentinel).
     *
     * All other guards (order already exists, no carrier, no currency, TOS, quantities,
     * minimum purchase) are kept — they relate to cart state, not login state.
     */
    protected function _getPaymentMethods()
    {
        if ($this->context->cart->OrderExists()) {
            return '<p class="warning">'.Tools::displayError('Error: This order has already been validated.').'</p>';
        }

        // For anonymous carts (no customer yet) we skip the customer-existence check
        // that the parent enforces.  Logged-in / guest users still go through the full
        // customer validation below.
        $isAnonymous = !$this->isLogged
            && (!$this->context->cart->id_customer
                || !Customer::customerIdExistsStatic($this->context->cart->id_customer));

        if (!$isAnonymous) {
            // Logged-in path: keep the original customer validity check.
            if (!$this->context->cart->id_customer
                || !Customer::customerIdExistsStatic($this->context->cart->id_customer)
                || Customer::isBanned($this->context->cart->id_customer)) {
                return '<p class="warning">'.Tools::displayError('Error: No customer.').'</p>';
            }
        }

        $address_delivery = new Address($this->context->cart->id_address_delivery);
        $address_invoice  = ($this->context->cart->id_address_delivery == $this->context->cart->id_address_invoice
            ? $address_delivery
            : new Address($this->context->cart->id_address_invoice));

        if (count($this->context->cart->getDeliveryOptionList()) == 0 && !$this->context->cart->isVirtualCart()) {
            if ($this->context->cart->isMultiAddressDelivery()) {
                return '<p class="warning">'.Tools::displayError('Error: None of your chosen carriers deliver to some of the addresses you have selected.').'</p>';
            } else {
                return '<p class="warning">'.Tools::displayError('Error: None of your chosen carriers deliver to the address you have selected.').'</p>';
            }
        }
        if (!$this->context->cart->getDeliveryOption(null, false) && !$this->context->cart->isVirtualCart()) {
            return '<p class="warning">'.Tools::displayError('Error: Please choose a carrier.').'</p>';
        }
        if (!$this->context->cart->id_currency) {
            return '<p class="warning">'.Tools::displayError('Error: No currency has been selected.').'</p>';
        }
        if (!$this->context->cookie->checkedTOS && Configuration::get('PS_CONDITIONS')) {
            return '<p class="warning">'.Tools::displayError('Please accept the Terms of Service.').'</p>';
        }

        /* If some products have disappeared */
        if (is_array($product = $this->context->cart->checkQuantities(true))) {
            return '<p class="warning">'.sprintf(
                Tools::displayError('An item (%s) in your cart is no longer available in this quantity. You cannot proceed with your order until the quantity is adjusted.'),
                $product['name']
            ).'</p>';
        }

        if ((int)$id_product = $this->context->cart->checkProductsAccess()) {
            return '<p class="warning">'.sprintf(
                Tools::displayError('An item in your cart is no longer available (%s). You cannot proceed with your order.'),
                Product::getProductName((int)$id_product)
            ).'</p>';
        }

        /* Check minimal amount */
        $currency = Currency::getCurrency((int)$this->context->cart->id_currency);
        $minimal_purchase = Tools::convertPrice((float)Configuration::get('PS_PURCHASE_MINIMUM'), $currency);
        if ($this->context->cart->getOrderTotal(false, Cart::ONLY_PRODUCTS) < $minimal_purchase) {
            return '<p class="warning">'.sprintf(
                Tools::displayError('A minimum purchase total of %1s (tax excl.) is required to validate your order, current purchase total is %2s (tax excl.).'),
                Tools::displayPrice($minimal_purchase, $currency),
                Tools::displayPrice($this->context->cart->getOrderTotal(false, Cart::ONLY_PRODUCTS), $currency)
            ).'</p>';
        }

        // check if customer has chosen advance payment option for this cart
        if ($this->context->cart->is_advance_payment) {
            $orderTotal = $this->context->cart->getOrderTotal(true, Cart::ADVANCE_PAYMENT);
        } else {
            $orderTotal = $this->context->cart->getOrderTotal();
        }

        /* Bypass payment step if total is 0 */
        if ($orderTotal <= 0) {
            return '<p class="center"><button class="button btn btn-default button-medium" name="confirmOrder" id="confirmOrder" onclick="confirmFreeOrder();" type="submit"> <span>'.Tools::displayError('I confirm my order.').'</span></button></p>';
        }

        // For anonymous carts: inject a sentinel Customer so payment modules that
        // unconditionally read $context->customer->id don't throw a PHP notice.
        // We restore the original customer after firing the hook.
        $originalCustomer = null;
        if ($isAnonymous && (!$this->context->customer || !$this->context->customer->id)) {
            $originalCustomer = $this->context->customer;
            $stub = new Customer();
            $stub->id = 0;
            $stub->email = '';
            $stub->firstname = '';
            $stub->lastname = '';
            $this->context->customer = $stub;
        }

        $return = Hook::exec('displayPayment');

        // Restore original customer context so nothing downstream is misled.
        if ($originalCustomer !== null) {
            $this->context->customer = $originalCustomer;
        }

        if (!$return) {
            return '<p class="warning">'.Tools::displayError('No payment method is available for use at this time. ').'</p>';
        }
        return $return;
    }
}
