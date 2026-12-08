import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_image_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/domain/models/seller_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/helper/shop_helper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:kk_thotix_norvex_lunaro/utill/images.dart';
import 'package:provider/provider.dart';

class SellerCard extends StatelessWidget {
  final Seller? sellerModel;
  final bool isHomePage;
  final int index;
  final int length;
  const SellerCard({
    super.key,
    this.sellerModel,
    this.isHomePage = false,
    required this.index,
    required this.length,
  });

  static String resolveName(Seller? seller, SplashController splash) {
    final String? shopName = seller?.shop?.name?.trim();
    if (shopName != null && shopName.isNotEmpty) return shopName;
    if (seller?.id == 0) {
      final String? cfgName = splash.configModel?.inHouseShop?.name?.trim();
      if (cfgName != null && cfgName.isNotEmpty) return cfgName;
      return AppConstants.appName;
    }
    final String full = '${seller?.fName ?? ''} ${seller?.lName ?? ''}'.trim();
    return full.isNotEmpty ? full : AppConstants.appName;
  }

  static String resolveLogo(Seller? seller, SplashController splash) {
    if (seller?.id == 0) {
      final String? cfgLogo =
          splash.configModel?.inHouseShop?.imageFullUrl?.path?.trim();
      if (cfgLogo != null && cfgLogo.isNotEmpty) return cfgLogo;
    }
    final String? shopLogo = seller?.shop?.imageFullUrl?.path?.trim();
    if (shopLogo != null && shopLogo.isNotEmpty) return shopLogo;
    return seller?.imageFullUrl?.path?.trim() ?? '';
  }

  static String resolveBanner(Seller? seller, SplashController splash) {
    if (seller?.id == 0) {
      final String? cfgBanner =
          splash.configModel?.inHouseShop?.bannerFullUrl?.path?.trim();
      if (cfgBanner != null && cfgBanner.isNotEmpty) return cfgBanner;
    }
    return seller?.shop?.bannerFullUrl?.path?.trim() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final Seller? seller = sellerModel;
    if (seller == null) return const SizedBox.shrink();

    final splashController =
        Provider.of<SplashController>(context, listen: false);
    final bool vacationIsOn = ShopHelper.isVacationActive(
      context,
      startDate: seller.shop?.vacationStartDate,
      endDate: seller.shop?.vacationEndDate,
      vacationDurationType: seller.shop?.vacationDurationType,
      vacationStatus: seller.shop?.vacationStatus,
      isInHouseSeller: seller.id == 0,
    );
    final bool tempClosed = seller.shop?.temporaryClose ?? false;
    final bool isClosed = tempClosed || vacationIsOn;

    final String name = resolveName(seller, splashController);
    final String logo = resolveLogo(seller, splashController);
    final String banner = resolveBanner(seller, splashController);
    final String address = (seller.shop?.address ?? '').trim();

    void openStore() {
      RouterHelper.getTopSellerRoute(
        action: RouteAction.push,
        sellerId: seller.id ?? 0,
        temporaryClose: tempClosed,
        vacationStatus: seller.shop?.vacationStatus ?? false,
        vacationEndDate: seller.shop?.vacationEndDate,
        vacationStartDate: seller.shop?.vacationStartDate,
        vacationDurationType: seller.shop?.vacationDurationType,
        name: name,
        banner: banner,
        image: logo,
        totalProduct: seller.productCount,
        totalReview: seller.ratingCount,
        rating: seller.averageRating?.toString(),
      );
    }

    if (isHomePage) {
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: index == 0 ? Dimensions.homePagePadding : 12,
          end: index + 1 == length ? Dimensions.homePagePadding : 0,
          bottom: 4,
        ),
        child: _HomeSellerCard(
          name: name,
          logo: logo,
          banner: banner,
          address: address,
          productCount: seller.productCount ?? 0,
          averageRating: seller.averageRating ?? 0,
          ratingCount: seller.ratingCount ?? 0,
          closed: isClosed,
          temporaryClose: tempClosed,
          onTap: openStore,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeSmall,
        4,
      ),
      child: _FullSellerCard(
        name: name,
        logo: logo,
        banner: banner,
        address: address,
        productCount: seller.productCount ?? 0,
        averageRating: seller.averageRating ?? 0,
        ratingCount: seller.ratingCount ?? 0,
        closed: isClosed,
        temporaryClose: tempClosed,
        onTap: openStore,
      ),
    );
  }
}

/// Rich store/factory card used in the Home horizontal showcase carousel.
class _HomeSellerCard extends StatelessWidget {
  const _HomeSellerCard({
    required this.name,
    required this.logo,
    required this.banner,
    required this.address,
    required this.productCount,
    required this.averageRating,
    required this.ratingCount,
    required this.closed,
    required this.temporaryClose,
    required this.onTap,
  });

  final String name;
  final String logo;
  final String banner;
  final String address;
  final int productCount;
  final double averageRating;
  final int ratingCount;
  final bool closed;
  final bool temporaryClose;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppPalette.isDark(context);
    final Color? textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark
                  ? AppPalette.glassBorder(context)
                  : AppPalette.primary.withValues(alpha: .14),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: .28)
                    : AppPalette.primaryDeep.withValues(alpha: .08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(21),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Cover banner
                    SizedBox(
                      height: 80,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              gradient: AppPalette.brandGradient,
                            ),
                            child: banner.isNotEmpty
                                ? CustomImageWidget(
                                    image: banner,
                                    fit: BoxFit.cover,
                                    placeholder: Images.placeholder_3x1,
                                  )
                                : Center(
                                    child: Icon(
                                      Icons.storefront_rounded,
                                      size: 32,
                                      color: Colors.white.withValues(alpha: .25),
                                    ),
                                  ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: .10),
                                  Colors.black.withValues(alpha: .38),
                                ],
                              ),
                            ),
                          ),
                          if (ratingCount > 0)
                            PositionedDirectional(
                              top: 8,
                              end: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: .58),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        color: AppPalette.warning, size: 13),
                                    const SizedBox(width: 2),
                                    Text(
                                      averageRating.toStringAsFixed(1),
                                      style: textBold.copyWith(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Details section
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsetsDirectional.only(start: 60),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textBold.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: textColor,
                                      height: 1.2,
                                    ),
                                  ),
                                  if (address.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 12,
                                          color: AppPalette.brandInk(context),
                                        ),
                                        const SizedBox(width: 2),
                                        Expanded(
                                          child: Text(
                                            address,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textRegular.copyWith(
                                              fontSize: 11,
                                              color:
                                                  Theme.of(context).hintColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // Bottom stats + browse button
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 32,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: AppPalette.tint(context),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.inventory_2_outlined,
                                          size: 14,
                                          color: AppPalette.brandInk(context),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          NumberFormat.compact()
                                              .format(productCount),
                                          style: textBold.copyWith(
                                            fontSize: 12,
                                            color: AppPalette.brandInk(context),
                                          ),
                                        ),
                                        const SizedBox(width: 3),
                                        Flexible(
                                          child: Text(
                                            getTranslated(
                                                    'products_count_label', context) ??
                                                getTranslated(
                                                    'products', context) ??
                                                '',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textRegular.copyWith(
                                              fontSize: 11,
                                              color:
                                                  Theme.of(context).hintColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  decoration: BoxDecoration(
                                    gradient: AppPalette.brandGradient,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        getTranslated(
                                                'browse_products', context) ??
                                            getTranslated(
                                                'visit_store', context) ??
                                            '',
                                        style: textBold.copyWith(
                                          fontSize: 11,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 10,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Overlapping Store Logo
                PositionedDirectional(
                  top: 52,
                  start: 12,
                  child: _StoreLogoBadge(
                    logo: logo,
                    size: 52,
                    closed: closed,
                    temporaryClose: temporaryClose,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width card used in the All Factories & Stores directory screen.
class _FullSellerCard extends StatelessWidget {
  const _FullSellerCard({
    required this.name,
    required this.logo,
    required this.banner,
    required this.address,
    required this.productCount,
    required this.averageRating,
    required this.ratingCount,
    required this.closed,
    required this.temporaryClose,
    required this.onTap,
  });

  final String name;
  final String logo;
  final String banner;
  final String address;
  final int productCount;
  final double averageRating;
  final int ratingCount;
  final bool closed;
  final bool temporaryClose;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppPalette.isDark(context);
    final Color? textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: Theme.of(context).cardColor,
            border: Border.all(
              color: isDark
                  ? AppPalette.glassBorder(context)
                  : AppPalette.primary.withValues(alpha: .12),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: .26)
                    : AppPalette.primaryDeep.withValues(alpha: .08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(21),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 92,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              gradient: AppPalette.brandGradient,
                            ),
                            child: banner.isNotEmpty
                                ? CustomImageWidget(
                                    image: banner,
                                    fit: BoxFit.cover,
                                    placeholder: Images.placeholder_3x1,
                                  )
                                : Center(
                                    child: Icon(
                                      Icons.storefront_rounded,
                                      size: 36,
                                      color: Colors.white.withValues(alpha: .25),
                                    ),
                                  ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: .06),
                                  Colors.black.withValues(alpha: .36),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsetsDirectional.only(start: 72),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textBold.copyWith(
                                    height: 1.2,
                                    fontSize: Dimensions.fontSizeLarge,
                                    color: textColor,
                                  ),
                                ),
                                if (address.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 13,
                                        color: AppPalette.brandInk(context),
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        child: Text(
                                          address,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textRegular.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                            color: Theme.of(context).hintColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (ratingCount > 0) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 7, horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: AppPalette.warning
                                        .withValues(alpha: .12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.star_rounded,
                                          color: AppPalette.warning, size: 15),
                                      const SizedBox(width: 3),
                                      Text(
                                        averageRating.toStringAsFixed(1),
                                        style: textBold.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color: textColor,
                                        ),
                                      ),
                                      Text(
                                        ' ($ratingCount)',
                                        style: textRegular.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color: Theme.of(context).hintColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 7, horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: AppPalette.tint(context),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.inventory_2_outlined,
                                        size: 15,
                                        color: AppPalette.brandInk(context),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        NumberFormat.compact()
                                            .format(productCount),
                                        style: textBold.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          color: AppPalette.brandInk(context),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          getTranslated('products_count_label', context) ??
                                              getTranslated('products', context) ??
                                              '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textMedium.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                            color: textColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 7, horizontal: 12),
                                decoration: BoxDecoration(
                                  gradient: AppPalette.brandGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      getTranslated(
                                              'browse_products', context) ??
                                          '',
                                      style: textBold.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                PositionedDirectional(
                  top: 62,
                  start: 12,
                  child: _StoreLogoBadge(
                    logo: logo,
                    size: 62,
                    closed: closed,
                    temporaryClose: temporaryClose,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreLogoBadge extends StatelessWidget {
  const _StoreLogoBadge({
    required this.logo,
    required this.size,
    required this.closed,
    required this.temporaryClose,
  });

  final String logo;
  final double size;
  final bool closed;
  final bool temporaryClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).cardColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .16),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13.5),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: Theme.of(context).cardColor,
              child: CustomImageWidget(
                image: logo,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: Images.pharmacyIcon,
              ),
            ),
            if (closed)
              Container(
                color: Colors.black.withValues(alpha: .62),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(3),
                child: Text(
                  getTranslated(
                        temporaryClose ? 'temporary_closed' : 'close_for_now',
                        context,
                      ) ??
                      '',
                  textAlign: TextAlign.center,
                  style: textRegular.copyWith(
                    color: Colors.white,
                    fontSize: 9,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
