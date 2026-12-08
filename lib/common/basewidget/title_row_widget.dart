import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/controllers/flash_deal_controller.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/theme/controllers/theme_controller.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:kk_thotix_norvex_lunaro/utill/images.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class TitleRowWidget extends StatelessWidget {
  final String? title;
  final Function? icon;
  final Function? onTap;
  final Duration? eventDuration;
  final bool? isDetailsPage;
  final bool isFlash;
  final Color? titleColor;
  final bool isBackExist;
  const TitleRowWidget({super.key, required this.title,this.icon, this.onTap, this.eventDuration, this.isDetailsPage, this.isFlash = false, this.titleColor, this.isBackExist = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: isFlash ? BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        gradient: AppPalette.offerGradient,
        boxShadow: [BoxShadow(color: AppPalette.accent.withValues(alpha: .25), blurRadius: 16, offset: const Offset(0, 6))],
      ) : null,

      child: Stack(children: [



        if(eventDuration != null && !Provider.of<ThemeController>(context, listen: false).darkTheme)
          Positioned(bottom: -20, left: -6, child: SizedBox(
            width: 60,
            child: Image.asset(Images.currentShape, opacity: const AlwaysStoppedAnimation(.05)),
          )),

        if(eventDuration != null && !Provider.of<ThemeController>(context, listen: false).darkTheme)
        Positioned(
          top: 5, left: MediaQuery.of(context).size.width / 3,
          child: SizedBox(width: 35, child: Image.asset(
            Images.currentShape, opacity: const AlwaysStoppedAnimation(.15),
          )),
        ),

        if(eventDuration != null && !Provider.of<ThemeController>(context, listen: false).darkTheme)
        Positioned(right: -2, top: -5, child: SizedBox(
          width: 25,
          child: Image.asset(Images.currentShape, opacity: const AlwaysStoppedAnimation(.17)),
        )),


        Positioned(child: Align(alignment: Alignment.center, child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isBackExist ? Dimensions.paddingSizeExtraSmall : Dimensions.paddingSizeDefault),
          child: Row(children: [

            if(isBackExist) IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded, size: 18,
                color: Colors.white,
              ), onPressed: ()=> Navigator.maybePop(context),
            ),



            // Expanded(
              //child:

              if(!isFlash) Container(
                width: 4, height: 18,
                margin: const EdgeInsetsDirectional.only(end: 8),
                decoration: BoxDecoration(
                  gradient: AppPalette.brandGradient,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              Text(title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(
                fontSize: isFlash ? Dimensions.fontSizeDefault : Dimensions.fontSizeLarge,
                color: titleColor ?? (isFlash? Colors.white : Theme.of(context).textTheme.bodyLarge?.color),
              )),
            // ),
            const SizedBox(width: Dimensions.paddingSizeExtraSmall),

            isFlash? Image.asset(Images.flashDeal, scale: 4):const SizedBox(),

            Flexible(
              child: eventDuration == null
                  ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Expanded(child: SizedBox.shrink())])
                  : RepaintBoundary(
                      child: ValueListenableBuilder<Duration?>(
                        valueListenable: Provider.of<FlashDealController>(context, listen: false).durationNotifier,
                        builder: (context, liveDuration, _) {
                          final Duration d = liveDuration ?? eventDuration!;
                          final int dd = d.inDays;
                          final int hh = d.inHours - dd * 24;
                          final int mm = d.inMinutes - (24 * dd * 60) - (hh * 60);
                          final int ss = d.inSeconds - (24 * dd * 60 * 60) - (hh * 60 * 60) - (mm * 60);
                          return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                const SizedBox(width: 5),
                                TimerBox(time: dd, day: getTranslated('day', context), isDetailsPage: isDetailsPage),
                                Padding(
                                  padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                                  child: Text(isFlash ? '' : ':', style: TextStyle(color: AppPalette.brandInk(context))),
                                ),
                                TimerBox(time: hh, day: getTranslated('hour', context), isDetailsPage: isDetailsPage),
                                Padding(
                                  padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                                  child: Text(isFlash ? '' : ':', style: TextStyle(color: AppPalette.brandInk(context))),
                                ),
                                TimerBox(time: mm, day: getTranslated('min', context), isDetailsPage: isDetailsPage),
                                Padding(
                                  padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                                  child: Text(isFlash ? '' : ':', style: TextStyle(color: AppPalette.brandInk(context))),
                                ),
                                TimerBox(time: ss, day: getTranslated('sec', context), isDetailsPage: isDetailsPage),
                                const SizedBox(width: 5),
                              ]),
                            ),
                          ]);
                        },
                      ),
                    ),
            ),

            icon != null ? InkWell(
                onTap: icon as void Function()?,
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 15),
                    child:  SvgPicture.asset(Images.filterImage,
                        height: Dimensions.iconSizeDefault,
                        width: Dimensions.iconSizeDefault,
                        colorFilter: ColorFilter.mode(Theme.of(context).textTheme.bodyMedium!.color!, BlendMode.srcIn))))
                : const SizedBox.shrink(),

            onTap != null && isFlash?
            InkWell(
              onTap: onTap as void Function()?,
              child: const SizedBox(height: 20, width: 20, child: Align(
                alignment: Alignment.centerRight,
                child: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.white),
              )),
            ) : onTap != null && !isFlash ?
            Padding(padding: const EdgeInsets.symmetric(horizontal: 0),
              child: InkWell(onTap: onTap as void Function()?,
                borderRadius: BorderRadius.circular(20),
                child: isDetailsPage == null ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(getTranslated('VIEW_ALL', context)!,
                        style: textMedium.copyWith(color: AppPalette.brandInk(context),
                          fontSize: Dimensions.fontSizeSmall)),
                    const SizedBox(width: 2),
                    Icon(Icons.chevron_right_rounded, size: 16, color: AppPalette.brandInk(context)),
                  ]),
                ) : const SizedBox.shrink(),
              ),
            ):  const SizedBox.shrink(),

          ]),
        ))),
      ]),
    );
  }
}

class TimerBox extends StatelessWidget{
  final int? time;
  final bool isBorder;
  final String? day;
  final bool? isDetailsPage;

  const TimerBox({super.key, required this.time, this.isBorder = false, this.day,  this.isDetailsPage = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
      // width: MediaQuery.of(context).size.width/9.5,height: 55,
      decoration: BoxDecoration(
        border: isBorder ? Border.all(width: 2, color: Theme.of(context).textTheme.bodyMedium!.color!) : null,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 30,height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: (isDetailsPage != null && Provider.of<ThemeController>(context, listen: false).darkTheme) ?
                Theme.of(context).primaryColor.withValues(alpha: .12) : (isDetailsPage != null && !Provider.of<ThemeController>(context, listen: false).darkTheme) ?
                Theme.of(context).primaryColor : Colors.white.withValues(alpha: .92),

                borderRadius: BorderRadius.circular(10),),
              child: Text(time! < 10 ? '0$time' : time.toString(),
                style: textBold.copyWith(
                  color: (isDetailsPage ?? false) ? Colors.white : isBorder ? Theme.of(context).textTheme.bodyMedium?.color : AppPalette.accent,
                  fontSize: Dimensions.fontSizeExtraSmall,
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
              child: Text(day!, style: textBold.copyWith(color: isDetailsPage != null ?
              Theme.of(context).textTheme.bodyLarge?.color : isBorder ?
              Theme.of(context).textTheme.bodyMedium?.color : Colors.white.withValues(alpha:.85),
              fontSize: Dimensions.fontSizeExtraSmall,)
              ),
            ),
          ],
        ),
      ),
    );
  }
}
