import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:kk_thotix_norvex_lunaro/utill/images.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_button_widget.dart';

class OrderPlaceDialogWidget extends StatelessWidget {
  final bool isFailed;
  final double rotateAngle;
  final IconData icon;
  final String? title;
  final String? description;
  const OrderPlaceDialogWidget({super.key, this.isFailed = false, this.rotateAngle = 0, required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(padding: const EdgeInsets.symmetric(vertical : Dimensions.paddingSizeLarge),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
            child: SizedBox(width: 60,child: Image.asset(Images.orderPlaceIcon)),),
          Text(title!, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge?.color), maxLines: 2, textAlign: TextAlign.center),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text(description!, textAlign: TextAlign.center, style: titilliumRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
          const SizedBox(height: Dimensions.paddingSizeExtraLarge),
          SizedBox(height: 40, width: 130, child: CustomButton(
            radius: 12, buttonText: getTranslated('ok', context) ?? 'OK', onTap: () {
              Navigator.pop(context);
              RouterHelper.getOrderScreenRoute(action: RouteAction.push);
            })),
        ]),
      ),
    );
  }
}
