{*
* NOTICE OF LICENSE
*
* This source file is subject to the Open Software License version 3.0
* that is bundled with this package in the file LICENSE.md
* It is also available through the world-wide-web at this URL:
* https://opensource.org/license/osl-3-0-php
*
* Theme-level override for wktestimonialblock — Hotels.com-style Reviews layout
*}

{block name='testimonial_block'}
    {if isset($testimonials_data) && $testimonials_data}
        <div id="hotelTestimonialBlock" class="row home_block_container hc-reviews">
            <div class="col-xs-12">
                <p class="hc-reviews__heading">{l s='Reviews' mod='wktestimonialblock'}</p>
                <div class="hc-reviews__layout">
                    <aside class="hc-reviews__aggregate">
                        <p class="hc-reviews__score">
                            <span class="hc-reviews__score-big">9.8</span><span class="hc-reviews__score-denom">/10</span>
                        </p>
                        <p class="hc-reviews__caption">{l s='Loved by guests' mod='wktestimonialblock'}</p>
                        <p class="hc-reviews__count">
                            {$testimonials_data|@count}&nbsp;{l s='verified reviews' mod='wktestimonialblock'}
                            <i class="icon icon-info-circle hc-reviews__info" aria-hidden="true"></i>
                        </p>
                        <ul class="hc-reviews__subs">
                            <li>
                                <span class="hc-reviews__sub-score">10</span>
                                <span class="hc-reviews__sub-label">{l s='Cleanliness' mod='wktestimonialblock'}</span>
                            </li>
                            <li>
                                <span class="hc-reviews__sub-score">9.6</span>
                                <span class="hc-reviews__sub-label">{l s='Location' mod='wktestimonialblock'}</span>
                            </li>
                            <li>
                                <span class="hc-reviews__sub-score">9.8</span>
                                <span class="hc-reviews__sub-label">{l s='Service' mod='wktestimonialblock'}</span>
                            </li>
                        </ul>
                    </aside>

                    <div class="hc-reviews__cards">
                        {foreach $testimonials_data as $tesimonial}
                            <article class="hc-reviews__card">
                                <p class="hc-reviews__card-rating">10/10 {l s='Exceptional' mod='wktestimonialblock'}</p>
                                <p class="hc-reviews__card-text">{$tesimonial.testimonial_content|escape:'htmlall':'UTF-8'}</p>
                                <span class="hc-reviews__card-seemore" onclick="this.closest('article').classList.toggle('hc-reviews__card--expanded')">{l s='See more' mod='wktestimonialblock'}</span>
                                <p class="hc-reviews__card-author">{$tesimonial.name|escape:'htmlall':'UTF-8'}</p>
                                <p class="hc-reviews__card-verified">{l s='Verified review' mod='wktestimonialblock'}</p>
                            </article>
                        {/foreach}
                    </div>
                </div>
            </div>
        </div>
    {/if}
{/block}
