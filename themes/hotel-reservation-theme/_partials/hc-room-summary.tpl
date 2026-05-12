{*
 * Hotels.com-style room summary card for the OPC right column.
 * Uses $cart_htl_data passed from shopping-cart-detail context.
 * Approach B: new partial, legacy markup hidden via CSS.
 * Added v69.
 *}

{if isset($cart_htl_data) && $cart_htl_data}
    {foreach from=$cart_htl_data key=data_k item=data_v}
        {foreach from=$data_v['date_diff'] key=rm_k item=rm_v}
            <div class="hc-room-card">
                <div class="hc-room-card__media">
                    <img
                        src="{$data_v['cover_img']|escape:'html':'UTF-8'}"
                        alt="{$data_v['name']|escape:'htmlall':'UTF-8'}"
                        class="hc-room-card__img"
                    />
                    <span class="hc-room-card__badge">
                        <span class="hc-room-card__badge-icon">&#9654;</span>
                        {l s='Photos'}
                    </span>
                    <button type="button" class="hc-room-card__chev" aria-label="{l s='View photos'}">&#8250;</button>
                </div>
                <div class="hc-room-card__body">
                    {* Hotel name — from hotel_info if present, else from hotel_name field *}
                    {if isset($data_v['hotel_info']['hotel_name']) && $data_v['hotel_info']['hotel_name']}
                        <h3 class="hc-room-card__hotel">{$data_v['hotel_info']['hotel_name']|escape:'htmlall':'UTF-8'}</h3>
                    {elseif isset($data_v['hotel_name']) && $data_v['hotel_name']}
                        <h3 class="hc-room-card__hotel">{$data_v['hotel_name']|escape:'htmlall':'UTF-8'}</h3>
                    {/if}

                    {* Room type subtitle *}
                    <p class="hc-room-card__type">{$data_v['name']|escape:'htmlall':'UTF-8'}</p>

                    {* Facts row: adults/children *}
                    <p class="hc-room-card__facts">
                        {if $rm_v['adults'] > 0}
                            {l s='Sleeps'} {$rm_v['adults']|escape:'htmlall':'UTF-8'}
                            {if $rm_v['children'] > 0}
                                &nbsp;+&nbsp;{$rm_v['children']|escape:'htmlall':'UTF-8'} {l s='child(ren)'}
                            {/if}
                        {/if}
                        {if $rm_v['num_rm'] > 1}
                            &nbsp;&bull;&nbsp;{$rm_v['num_rm']|escape:'htmlall':'UTF-8'} {l s='rooms'}
                        {/if}
                    </p>

                    {* Date range *}
                    <p class="hc-room-card__dates">
                        <strong>
                            {$rm_v['data_form']|date_format:"%a, %b %e"}
                            &ndash;
                            {$rm_v['data_to']|date_format:"%a, %b %e"}
                        </strong>
                        {if $rm_v['num_days']}
                            ({$rm_v['num_days']|escape:'htmlall':'UTF-8'}&nbsp;{if $rm_v['num_days'] > 1}{l s='nights'}{else}{l s='night'}{/if})
                        {/if}
                    </p>

                    {* Refund status — use refund data if available, else static label *}
                    {if isset($rm_v['refundable']) && $rm_v['refundable']}
                        <a href="#" class="hc-room-card__refund">{l s='Refundable'}</a>
                    {else}
                        <a href="#" class="hc-room-card__refund">{l s='Non-refundable'}</a>
                    {/if}

                    <hr class="hc-room-card__divider" />

                    {* Special requests toggle *}
                    <a href="#"
                       class="hc-room-card__requests"
                       id="hc-toggle-requests"
                       data-show="{l s='Any special/accessibility requests?'}"
                       data-hide="{l s='Hide special requests'}">
                        {l s='Any special/accessibility requests?'}
                    </a>
                    <textarea
                        id="hc-special-requests"
                        name="message"
                        class="hc-room-card__requests-text form-control"
                        placeholder="{l s='Type your request here...'}"
                        style="display:none"
                        rows="3"
                    ></textarea>
                </div>
            </div>
        {/foreach}
    {/foreach}
{/if}
