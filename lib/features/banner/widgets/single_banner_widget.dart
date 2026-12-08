import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/glass/glass_widgets.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/controllers/banner_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/domain/models/banner_model.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_image_widget.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:provider/provider.dart';

/// Single promotional banner rendered cleanly without expensive GPU blur passes.
class SingleBannersWidget extends StatelessWidget {
  final BannerModel? bannerModel;
  final double? height;
  final bool noRadius;
  const SingleBannersWidget({super.key, this.bannerModel, this.height, this.noRadius = false});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double effectiveHeight = math.min(height ?? width / 2.2, width * .62);
    final double radius = noRadius ? 0 : 24;
    final String image = bannerModel?.photoFullUrl?.path ?? '';
    final bool dark = AppPalette.isDark(context);

    return RepaintBoundary(
      child: PressableScale(
        scale: .98,
        haptic: false,
        onTap: () => Provider.of<BannerController>(context, listen: false).clickBannerRedirect(
          context,
          bannerModel?.resourceId,
          bannerModel?.resourceType == 'product' ? bannerModel?.product : null,
          bannerModel?.resourceType,
        ),
        child: Container(
          height: effectiveHeight,
          width: width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [AppPalette.darkTint, AppPalette.primaryDeep]
                  : [AppPalette.lightTint, Colors.white],
            ),
            border: noRadius
                ? null
                : Border.all(color: AppPalette.glassBorder(context), width: 1.2),
            boxShadow: noRadius ? null : AppPalette.softShadow(context),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: CustomImageWidget(
              image: image,
              width: width,
              height: effectiveHeight,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
