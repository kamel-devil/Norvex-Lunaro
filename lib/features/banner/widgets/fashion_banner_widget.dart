import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/controllers/banner_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/widgets/banner_shimmer.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/widgets/banners_widget.dart';
import 'package:provider/provider.dart';

class FashionBannersWidget extends StatelessWidget {
  const FashionBannersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BannerController>(
      builder: (context, bannerProvider, child) {
        final mainBanners = bannerProvider.mainBannerList;

        if (mainBanners == null) {
          return const BannerShimmer();
        }

        if (mainBanners.isEmpty) {
          return const SizedBox.shrink();
        }

        return PharmacyBannerCarousel(
          banners: mainBanners,
          currentIndex: bannerProvider.currentIndex ?? 0,
          onPageChanged: bannerProvider.setCurrentIndex,
        );
      },
    );
  }
}

