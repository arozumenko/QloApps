{*
* Theme override for the hotel interior block.
* Replaces the owl-carousel with a static 4-up CSS grid matching the
* Amenities / Rooms / Reviews hc-themed design language.
* Fancybox lightbox is preserved via data-fancybox-group="interiorGallery".
*}

{block name='hotel_interior_block'}
    {if isset($InteriorImg) && $InteriorImg}
        <div id="hotelInteriorBlock" class="row home_block_container">
            <div class="col-xs-12 col-sm-12">
                {if $HOTEL_INTERIOR_HEADING && $HOTEL_INTERIOR_DESCRIPTION}
                    <div class="row home_block_desc_wrapper">
                        <div class="col-md-offset-1 col-md-10 col-lg-offset-2 col-lg-8">
                            {block name='hotel_interior_block_heading'}
                                <p class="home_block_heading">{$HOTEL_INTERIOR_HEADING|escape:'htmlall':'UTF-8'}</p>
                            {/block}
                            {block name='hotel_interior_block_description'}
                                <p class="home_block_description">{$HOTEL_INTERIOR_DESCRIPTION|escape:'htmlall':'UTF-8'}</p>
                            {/block}
                            {block name='displayInteriorExtraContent'}
                                {hook h="displayInteriorExtraContent"}
                            {/block}
                            <hr class="home_block_desc_line"/>
                        </div>
                    </div>
                {/if}
                {block name='hotel_interior_images'}
                    <div class="row home_block_content">
                        <div class="col-sm-12 col-xs-12 hc-interior-grid">
                            {foreach from=$InteriorImg item=img_name}
                                <a class="interiorbox"
                                   data-fancybox-group="interiorGallery"
                                   rel="interiorGallery"
                                   href="{$link->getMediaLink("`$module_dir|escape:'htmlall':'UTF-8'`views/img/hotel_interior/`$img_name['name']|escape:'htmlall':'UTF-8'`.jpg")}"
                                   title="{$img_name['display_name']|escape:'htmlall':'UTF-8'}">
                                    <div class="interiorboxInner">
                                        <img src="{$link->getMediaLink("`$module_dir|escape:'htmlall':'UTF-8'`views/img/hotel_interior/`$img_name['name']|escape:'htmlall':'UTF-8'`.jpg")}"
                                             class="interiorImg"
                                             alt="{$img_name['display_name']|escape:'htmlall':'UTF-8'}">
                                    </div>
                                    <div class="interiorHoverBlockWrapper">
                                        <div class="interiorHoverPrimaryBlock">
                                            <div class="interiorHoverSecondaryBlock">
                                                <i class="icon-search-plus"></i>
                                            </div>
                                        </div>
                                    </div>
                                </a>
                            {/foreach}
                        </div>
                    </div>
                {/block}
            </div>
            <hr class="home_block_seperator"/>
        </div>
    {/if}
{/block}
