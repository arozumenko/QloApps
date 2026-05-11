{*
* NOTICE OF LICENSE
*
* This source file is subject to the Open Software License version 3.0
* that is bundled with this package in the file LICENSE.md
* It is also available through the world-wide-web at this URL:
* https://opensource.org/license/osl-3-0-php
* If you did not receive a copy of the license and are unable to
* obtain it through the world-wide-web, please send an email
* to support@qloapps.com so we can send you a copy immediately.
*
* DISCLAIMER
*
* Do not edit or add to this file if you wish to upgrade this module to a newer
* versions in the future. If you wish to customize this module for your needs
* please refer to https://store.webkul.com/customisation-guidelines for more information.
*
* @author Webkul IN
* @copyright Since 2010 Webkul
* @license https://opensource.org/license/osl-3-0-php Open Software License version 3.0
*}

{block name='hotel_room_block'}
    {if isset($hotelRoomDisplay) && $hotelRoomDisplay}
        <div id="hotelRoomsBlock" class="row home_block_container">
            <div class="col-xs-12 col-sm-12">
                {if $HOTEL_ROOM_DISPLAY_HEADING && $HOTEL_ROOM_DISPLAY_DESCRIPTION}
                    <div class="row home_block_desc_wrapper">
                        <div class="col-md-offset-1 col-md-10 col-lg-offset-2 col-lg-8">
                            {block name='hotel_room_block_heading'}
                                <p class="home_block_heading">{$HOTEL_ROOM_DISPLAY_HEADING|escape:'htmlall':'UTF-8'}</p>
                            {/block}
                            {block name='hotel_room_block_description'}
                                <p class="home_block_description">{$HOTEL_ROOM_DISPLAY_DESCRIPTION|escape:'htmlall':'UTF-8'}</p>
                            {/block}
                            <hr class="home_block_desc_line"/>
                        </div>
                    </div>
                {/if}
                {block name='hotel_room_block_content'}
                    <div class="row home_block_content">
                        <div class="col-sm-12 col-xs-12">
                            {assign var='htlRoomBlockIteration' value=0}
                            {foreach from=$hotelRoomDisplay item=roomDisplay name=htlRoom}
                                {if $smarty.foreach.htlRoom.iteration%2}
                                    <div class="row">
                                {/if}
                                        <div class="col-sm-12 col-md-6 margin-btm-30">
                                            {block name='hotel_room_block_room_type_image'}
                                                <a href="{$link->getProductLink($roomDisplay.id_product)|escape:'html':'UTF-8'}" class="htlRoomTypeImageLink">
                                                    <img src="{$roomDisplay.image|escape:'htmlall':'UTF-8'}" alt="{$roomDisplay.name|escape:'htmlall':'UTF-8'}" class="img-responsive width-100">
                                                    {if isset($roomDisplay.image_count) && $roomDisplay.image_count > 1}
                                                        <span class="htlRoomTypePhotoCount"><i class="icon icon-camera"></i> {$roomDisplay.image_count|escape:'htmlall':'UTF-8'}</span>
                                                    {/if}
                                                </a>
                                            {/block}
                                            {block name='displayHotelRoomsBlockImageAfter'}
                                                {hook h='displayHotelRoomsBlockImageAfter' room_type=$roomDisplay}
                                            {/block}
                                            <div class="hotelRoomDescContainer">
                                                {block name='hotel_room_block_room_type_description'}
                                                    <p class="htlRoomTypeNameText">{$roomDisplay.name|escape:'htmlall':'UTF-8'}</p>
                                                    {assign var='roomDesc' value=$roomDisplay.description|strip_tags|trim}
                                                    {assign var='roomDescTruncated' value=$roomDesc|truncate:130:"…":false}
                                                    {* If truncate didn't run (text fits) but the stored text ends mid-word (no terminal punctuation), append ellipsis *}
                                                    {if $roomDescTruncated == $roomDesc}
                                                        {assign var='lastChar' value=$roomDesc|substr:-1}
                                                        {if $lastChar != '.' && $lastChar != '!' && $lastChar != '?' && $lastChar != '"' && $lastChar != "'"}
                                                            {assign var='roomDescTruncated' value=$roomDescTruncated|cat:'…'}
                                                        {/if}
                                                    {/if}
                                                    <div class="htlRoomTypeDescText">{$roomDescTruncated|escape:'htmlall':'UTF-8'}</div>
                                                {/block}
                                                {block name='hotel_room_block_feature_list'}
                                                    {if (isset($roomDisplay.adults) && $roomDisplay.adults) || (isset($roomDisplay.bed_types) && $roomDisplay.bed_types)}
                                                        <ul class="htlRoomTypeFeatures">
                                                            {if isset($roomDisplay.adults) && $roomDisplay.adults}
                                                                <li>
                                                                    <i class="icon icon-user"></i>
                                                                    {l s='Sleeps' mod='wkhotelroom'} {$roomDisplay.adults|escape:'htmlall':'UTF-8'}{if isset($roomDisplay.children) && $roomDisplay.children > 0} + {$roomDisplay.children|escape:'htmlall':'UTF-8'} {l s='children' mod='wkhotelroom'}{/if}
                                                                </li>
                                                            {/if}
                                                            {if isset($roomDisplay.bed_types) && $roomDisplay.bed_types}
                                                                {foreach from=$roomDisplay.bed_types item=bed}
                                                                    <li>
                                                                        <i class="icon icon-bed"></i>
                                                                        {$bed.bed_type_name|escape:'htmlall':'UTF-8'}
                                                                    </li>
                                                                {/foreach}
                                                            {/if}
                                                        </ul>
                                                    {/if}
                                                {/block}
                                                {block name='hotel_room_block_action'}
                                                    <a class="htlRoomTypeMoreDetails" href="{$link->getProductLink($roomDisplay.id_product)|escape:'html':'UTF-8'}">{l s='More details' mod='wkhotelroom'} &#8250;</a>
                                                    <div class="htlRoomTypePriceBlock">
                                                        {if $roomDisplay.show_price && !isset($restricted_country_mode) && !$PS_CATALOG_MODE}
                                                            <p class="htlRoomTypePriceText">
                                                                {if $roomDisplay.feature_price_diff > 0}
                                                                    <span class="wk_roomType_price room_type_old_price">{convertPrice price = $roomDisplay.price_without_reduction}</span>
                                                                {/if}
                                                                <span class="htlRoomTypePriceCurrentLine">
                                                                    {if $roomDisplay.feature_price_diff > 0}
                                                                        <span class="wk_roomType_price">{convertPrice price = $roomDisplay.feature_price}</span>
                                                                    {else}
                                                                        <span class="wk_roomType_price">{convertPrice price = $roomDisplay.price_without_reduction}</span>
                                                                    {/if}
                                                                    <span class="wk_roomType_price_type">/ {l s='Per Night' mod='wkhotelroom'}</span>
                                                                </span>
                                                            </p>
                                                        {/if}
                                                    </div>
                                                    <a class="btn htlRoomTypeBookNow" href="{$link->getProductLink($roomDisplay.id_product)|escape:'html':'UTF-8'}"><span>{if !isset($restricted_country_mode) && !$PS_CATALOG_MODE}{l s='book now' mod='wkhotelroom'}{else}{l s='View' mod='wkhotelroom'}{/if}</span></a>
                                                {/block}
                                            </div>
                                        </div>
                                {if !($smarty.foreach.htlRoom.iteration%2)}
                                    </div>
                                {/if}
                                {assign var='htlRoomBlockIteration' value=$smarty.foreach.htlRoom.iteration}
                            {/foreach}
                            {if $htlRoomBlockIteration%2}
                                </div>
                            {/if}
                        </div>
                    </div>
                {/block}
            </div>
            <hr class="home_block_seperator"/>
        </div>
    {/if}
{/block}
