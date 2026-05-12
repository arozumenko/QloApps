{*
 * Custom hotels.com-inspired search form (clean rewrite).
 * Preserves all form behavior — IDs, hidden inputs, occupancy dropdown —
 * but with a flat structure and `hc-*` class names so styling doesn't
 * collide with the original theme/module CSS.
 *}

<form method="POST" id="search_hotel_block_form" class="hc-search-form">

    {* ───── Hidden form data the backend / JS depend on ───── *}
    {if count($hotels_info) <= 1 && !$show_hotel_name}
        <input type="hidden" id="max_order_date" name="max_order_date" value="{if isset($hotels_info[0]['max_order_date'])}{$hotels_info[0]['max_order_date']|escape:'htmlall':'UTF-8'}{/if}">
        <input type="hidden" id="min_booking_offset" name="min_booking_offset" value="{if isset($hotels_info[0]['min_booking_offset'])}{$hotels_info[0]['min_booking_offset']|escape:'htmlall':'UTF-8'}{/if}">
        <input type="hidden" id="hotel_cat_id" name="hotel_cat_id" value="{$hotels_info[0]['id_category']}">
        <input type="hidden" id="id_hotel" name="id_hotel" value="{$hotels_info[0]['id']|escape:'htmlall':'UTF-8'}">
        <input type="hidden" id="htl_name" value="{$hotels_info[0]['hotel_name']}" readonly>
    {/if}

    {* ───── Visible search bar (4 pills + button on one row) ───── *}
    <div class="hc-search-bar">
      <div class="hc-search-bar__inner">

        {* Where to — decorative for single-hotel deployment *}
        <div class="hc-pill hc-pill--where">
            <i class="icon icon-map-marker hc-pill__icon"></i>
            <div class="hc-pill__body">
                <span class="hc-pill__label">{l s='Where to?' mod='wkroomsearchblock'}</span>
                <span class="hc-pill__value">{if isset($hotels_info[0]['hotel_name'])}{$hotels_info[0]['hotel_name']|escape:'htmlall':'UTF-8'}{else}{l s='Destination or property' mod='wkroomsearchblock'}{/if}</span>
            </div>
        </div>

        {* Dates *}
        <div class="hc-pill hc-pill--dates" id="daterange_value" tabindex="-1">
            <i class="icon icon-calendar hc-pill__icon"></i>
            <input type="hidden" id="check_in_time" name="check_in_time" {if isset($search_data['date_from'])}value="{$search_data['date_from']|escape:'htmlall':'UTF-8'}"{/if}>
            <input type="hidden" id="check_out_time" name="check_out_time" {if isset($search_data['date_to'])}value="{$search_data['date_to']|escape:'htmlall':'UTF-8'}"{/if}>
            <div class="hc-pill__body">
                <span class="hc-pill__label">{l s='Dates' mod='wkroomsearchblock'}</span>
                <span class="hc-pill__value">
                    {l s='Check-in' mod='wkroomsearchblock'} <i class="icon icon-minus hc-pill__sep"></i> {l s='Check-out' mod='wkroomsearchblock'}
                </span>
            </div>
        </div>

        {* Travelers (occupancy) *}
        <div class="hc-pill hc-pill--travelers">
            <i class="icon icon-users hc-pill__icon"></i>
            <div class="hc-pill__body">
                <span class="hc-pill__label">{l s='Travelers' mod='wkroomsearchblock'}</span>
                <div class="dropdown">
                    <button class="hc-pill__value hc-pill__trigger {if isset($error) && $error == 1}error_border{/if}" type="button" data-toggle="dropdown" id="guest_occupancy">
                        {if (isset($search_data['occupancy_adults']) && $search_data['occupancy_adults'])}{$search_data['occupancy_adults']} {if $search_data['occupancy_adults'] > 1}{l s='Adults' mod='wkroomsearchblock'}{else}{l s='Adult' mod='wkroomsearchblock'}{/if}, {if isset($search_data['occupancy_children']) && $search_data['occupancy_children']}{$search_data['occupancy_children']} {if $search_data['occupancy_children'] > 1}{l s='Children' mod='wkroomsearchblock'}{else}{l s='Child' mod='wkroomsearchblock'}{/if}, {/if}{$search_data['occupancies']|count} {if $search_data['occupancies']|count > 1}{l s='Rooms' mod='wkroomsearchblock'}{else}{l s='Room' mod='wkroomsearchblock'}{/if}{else}{l s='1 Adult, 1 Room' mod='wkroomsearchblock'}{/if}
                    </button>
                    {* Keep the existing occupancy dropdown markup verbatim — JS attaches by these IDs/classes *}
                    <div id="search_occupancy_wrapper" class="dropdown-menu">
                        <div id="occupancy_inner_wrapper">
                            {if isset($search_data['occupancies']) && $search_data['occupancies']}
                                {assign var=countRoom value=1}
                                {foreach from=$search_data['occupancies'] key=key item=$occupancy name=occupancyInfo}
                                    <div class="occupancy-room-block">
                                        <div class="occupancy_info_head"><span class="room_num_wrapper">{l s='Room' mod='wkroomsearchblock'} - {$countRoom|escape:'htmlall':'UTF-8'}</span>{if !$smarty.foreach.occupancyInfo.first}<a class="remove-room-link pull-right" href="#">{l s='Remove' mod='wkroomsearchblock'}</a>{/if}</div>
                                        <div class="occupancy_info_block" occ_block_index="{$key|escape:'htmlall':'UTF-8'}">
                                            <div class="row">
                                                <div class="form-group occupancy_count_block col-sm-5 col-xs-6">
                                                    <label>{l s='Adults' mod='wkroomsearchblock'}</label>
                                                    <div>
                                                        <input type="hidden" class="num_occupancy num_adults room_occupancies" name="occupancy[{$key|escape:'htmlall':'UTF-8'}][adults]" value="{$occupancy['adults']|escape:'htmlall':'UTF-8'}">
                                                        <div class="occupancy_count pull-left"><span>{$occupancy['adults']|escape:'htmlall':'UTF-8'}</span></div>
                                                        <div class="qty_direction pull-left">
                                                            <a href="#" data-field-qty="qty" class="btn btn-default occupancy_quantity_up"><span><i class="icon-plus"></i></span></a>
                                                            <a href="#" data-field-qty="qty" class="btn btn-default occupancy_quantity_down"><span><i class="icon-minus"></i></span></a>
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="form-group occupancy_count_block col-sm-7 col-xs-6">
                                                    <label>{l s='Children' mod='wkroomsearchblock'}</label>
                                                    <div class="clearfix">
                                                        <input type="hidden" class="num_occupancy num_children room_occupancies" name="occupancy[{$key|escape:'htmlall':'UTF-8'}][children]" value="{$occupancy['children']|escape:'htmlall':'UTF-8'}">
                                                        <div class="occupancy_count pull-left"><span>{$occupancy['children']|escape:'htmlall':'UTF-8'}</span></div>
                                                        <div class="qty_direction pull-left">
                                                            <a href="#" data-field-qty="qty" class="btn btn-default occupancy_quantity_up"><span><i class="icon-plus"></i></span></a>
                                                            <a href="#" data-field-qty="qty" class="btn btn-default occupancy_quantity_down"><span><i class="icon-minus"></i></span></a>
                                                        </div>
                                                    </div>
                                                    <p class="label-desc-txt">({l s='Below' mod='wkroomsearchblock'} {$max_child_age|escape:'htmlall':'UTF-8'} {l s='years' mod='wkroomsearchblock'})</p>
                                                </div>
                                            </div>
                                            <p style="display:none;"><span class="text-danger occupancy-input-errors"></span></p>
                                            <div class="row">
                                                <div class="form-group children_age_info_block col-sm-12" {if isset($occupancy['child_ages']) && $occupancy['child_ages']}style="display:block;"{/if}>
                                                    <label>{l s='All Children' mod='wkroomsearchblock'}</label>
                                                    <div class="children_ages">
                                                        {if isset($occupancy['child_ages']) && $occupancy['child_ages']}
                                                            {foreach $occupancy['child_ages'] as $childAge}
                                                                <div>
                                                                    <select class="guest_child_age room_occupancies" name="occupancy[{$key|escape:'htmlall':'UTF-8'}][child_ages][]">
                                                                        <option value="-1" {if $childAge == -1}selected{/if}>{l s='Select 1' mod='wkroomsearchblock'}</option>
                                                                        <option value="0" {if $childAge == 0}selected{/if}>{l s='Under 1' mod='wkroomsearchblock'}</option>
                                                                        {for $age=1 to ($max_child_age-1)}
                                                                            <option value="{$age|escape:'htmlall':'UTF-8'}" {if $childAge == $age}selected{/if}>{$age|escape:'htmlall':'UTF-8'}</option>
                                                                        {/for}
                                                                    </select>
                                                                </div>
                                                            {/foreach}
                                                        {/if}
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                        <hr class="occupancy-info-separator">
                                    </div>
                                    {assign var=countRoom value=$countRoom+1}
                                {/foreach}
                            {else}
                                <div class="occupancy-room-block">
                                    <div class="occupancy_info_head"><span class="room_num_wrapper">{l s='Room - 1' mod='wkroomsearchblock'}</span></div>
                                    <div class="occupancy_info_block" occ_block_index="0">
                                        <div class="row">
                                            <div class="form-group occupancy_count_block col-sm-5 col-xs-6">
                                                <label>{l s='Adults' mod='wkroomsearchblock'}</label>
                                                <div>
                                                    <input type="hidden" class="num_occupancy num_adults room_occupancies" name="occupancy[0][adults]" value="1">
                                                    <div class="occupancy_count pull-left"><span>1</span></div>
                                                    <div class="qty_direction pull-left">
                                                        <a href="#" data-field-qty="qty" class="btn btn-default occupancy_quantity_up"><span><i class="icon-plus"></i></span></a>
                                                        <a href="#" data-field-qty="qty" class="btn btn-default occupancy_quantity_down"><span><i class="icon-minus"></i></span></a>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="form-group occupancy_count_block col-sm-7 col-xs-6">
                                                <label>{l s='Children' mod='wkroomsearchblock'}</label>
                                                <div class="clearfix">
                                                    <input type="hidden" class="num_occupancy num_children room_occupancies" name="occupancy[0][children]" value="0">
                                                    <div class="occupancy_count pull-left"><span>0</span></div>
                                                    <div class="qty_direction pull-left">
                                                        <a href="#" data-field-qty="qty" class="btn btn-default occupancy_quantity_up"><span><i class="icon-plus"></i></span></a>
                                                        <a href="#" data-field-qty="qty" class="btn btn-default occupancy_quantity_down"><span><i class="icon-minus"></i></span></a>
                                                    </div>
                                                </div>
                                                <p class="label-desc-txt">({l s='Below' mod='wkroomsearchblock'} {$max_child_age|escape:'htmlall':'UTF-8'} {l s='years' mod='wkroomsearchblock'})</p>
                                            </div>
                                        </div>
                                        <p style="display:none;"><span class="text-danger occupancy-input-errors"></span></p>
                                        <div class="row">
                                            <div class="form-group children_age_info_block col-sm-12">
                                                <label>{l s='All Children' mod='wkroomsearchblock'}</label>
                                                <div class="children_ages"></div>
                                            </div>
                                        </div>
                                    </div>
                                    <hr class="occupancy-info-separator">
                                </div>
                            {/if}
                        </div>
                        <div class="occupancy_block_actions">
                            <span id="add_new_occupancy"><a class="add_new_occupancy_btn" href="#"><i class="icon-plus"></i> <span>{l s='Add Room' mod='wkroomsearchblock'}</span></a></span>
                            <span><button class="submit_occupancy_btn btn btn-primary">{l s='Done' mod='wkroomsearchblock'}</button></span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        {* Search button *}
        <button type="submit" class="hc-search-btn" name="search_room_submit" id="search_room_submit" aria-label="Search">
            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            <span class="sr-only">{l s='Search' mod='wkroomsearchblock'}</span>
        </button>
      </div>{* /.hc-search-bar__inner *}

      {* "I'm traveling for business" row — inside the white card, below the field row *}
      <div class="hc-business">
          <label class="hc-business__label">
              <input type="checkbox" disabled>
              <span>{l s="I'm traveling for business" mod='wkroomsearchblock'}</span>
          </label>
          <i class="icon icon-info-circle hc-business__info" title="{l s='Business travel benefits' mod='wkroomsearchblock'}"></i>
      </div>
    </div>{* /.hc-search-bar *}
</form>
