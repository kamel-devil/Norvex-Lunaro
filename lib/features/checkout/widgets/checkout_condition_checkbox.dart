import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/checkout/controllers/checkout_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/domain/models/business_pages_model.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_palette.dart';

class CheckoutConditionCheckBox extends StatelessWidget {
  const CheckoutConditionCheckBox({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashController splashController = Provider.of<SplashController>(context, listen: false);
    final Color linkColor = AppPalette.isDark(context) ? AppPalette.secondary : Theme.of(context).primaryColor;

    return Padding(
      padding: EdgeInsets.zero,
      child: Consumer<CheckoutController>(
          builder: (ctx, checkoutController, _){
            return Row(mainAxisAlignment: MainAxisAlignment.start, children: [
              Semantics(
                checked: checkoutController.isAcceptTerms,
                child: InkWell(
                  onTap: ()=> checkoutController.toggleTermsCheck(),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 22, height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: checkoutController.isAcceptTerms ? linkColor : Colors.transparent,
                        border: Border.all(color: linkColor, width: 1.6),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(CupertinoIcons.checkmark_alt, size: 15,
                          color: checkoutController.isAcceptTerms ? Colors.white : Colors.transparent),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),


              Flexible(
                child: RichText(
                  text: TextSpan(
                    style: DefaultTextStyle.of(context).style.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color),
                    children: <InlineSpan>[
                      TextSpan(
                        text: getTranslated('i_have_read_and_agree_to_the_website', context) ?? '',
                        style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color)
                      ),
                
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: IntrinsicWidth(
                          child: InkWell(
                            onTap: () {
                              final page = getPageBySlug('terms-and-conditions', splashController.defaultBusinessPages);
                              if (page != null) {
                                RouterHelper.getHtmlViewRoute(page: page);
                              }
                            },
                            child: Text(getTranslated('terms_condition', context)!, style: textMedium.copyWith(
                              fontSize: Dimensions.fontSizeSmall, color: linkColor,
                              decoration: TextDecoration.underline, decorationColor: linkColor,
                            )),
                          ),
                        ),
                      ),
                      const TextSpan(text: ', '),
                
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: IntrinsicWidth(
                          child: InkWell(
                            onTap: () {
                              final page = getPageBySlug('privacy-policy', splashController.defaultBusinessPages);
                              if (page != null) {
                                RouterHelper.getHtmlViewRoute(page: page);
                              }
                            },
                            child: Text(getTranslated('privacy_policy', context)!, style: textMedium.copyWith(
                              fontSize: Dimensions.fontSizeSmall, color: linkColor,
                              decoration: TextDecoration.underline, decorationColor: linkColor,
                            )),
                          ),
                        ),
                      ),
                      const TextSpan(text: ', '),
                
                      if(getPageBySlug('refund-policy', splashController.defaultBusinessPages) != null)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: IntrinsicWidth(
                          child: InkWell(
                            onTap: () {
                              final page = getPageBySlug('refund-policy', splashController.defaultBusinessPages);
                              if (page != null) {
                                RouterHelper.getHtmlViewRoute(page: page);
                              }
                            },
                            child: Text(getTranslated('refund_policy', context)!, style: textMedium.copyWith(
                              fontSize: Dimensions.fontSizeSmall, color: linkColor,
                              decoration: TextDecoration.underline, decorationColor: linkColor,
                            )),
                          ),
                        ),
                      ),
                
                    ],
                  ),
                  textAlign: TextAlign.start,
                ),
              ),






            ]);
          }
      ),
    );
  }

  BusinessPageModel? getPageBySlug(String slug, List<BusinessPageModel>? pagesList) {
    BusinessPageModel? pageModel;
    if(pagesList != null && pagesList.isNotEmpty){
      for (var page in pagesList) {
        if(page.slug == slug) {
          pageModel = page;
        }
      }
    }

    return pageModel;
  }

}
