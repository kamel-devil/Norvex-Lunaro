import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/controllers/shop_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/domain/models/seller_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/widgets/seller_card.dart';
import 'package:kk_thotix_norvex_lunaro/helper/responsive_helper.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class TopSellerWidget extends StatelessWidget {
  const TopSellerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShopController>(
      builder: (context, shopController, child) {
        final List<Seller> sellers = shopController.homeSellers;
        final double cardWidth = ResponsiveHelper.isTab(context) ? 280 : 254;

        if (sellers.isEmpty &&
            shopController.allSellerModel == null &&
            shopController.topSellerModel == null) {
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.homePagePadding),
            itemCount: 3,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsetsDirectional.only(end: index < 2 ? 12 : 0),
              child: Shimmer.fromColors(
                baseColor: Theme.of(context).cardColor,
                highlightColor: Theme.of(context).highlightColor,
                child: Container(
                  width: cardWidth,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ),
          );
        }

        if (sellers.isEmpty) {
          return const SizedBox.shrink();
        }

        return ListView.builder(
          itemCount: sellers.length,
          padding: EdgeInsets.zero,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemBuilder: (BuildContext context, int index) => SizedBox(
            width: cardWidth,
            child: SellerCard(
              sellerModel: sellers[index],
              isHomePage: true,
              index: index,
              length: sellers.length,
            ),
          ),
        );
      },
    );
  }
}
