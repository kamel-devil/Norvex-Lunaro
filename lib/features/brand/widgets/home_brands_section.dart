import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_image_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/title_row_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/brand/controllers/brand_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/brand/domain/models/brand_model.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';

/// Home "Shop by brand" row. Each tile opens that brand's product list and
/// "View all" opens the full brands screen.
class HomeBrandsSection extends StatelessWidget {
  const HomeBrandsSection({super.key});

  static const int _maxItems = 12;

  @override
  Widget build(BuildContext context) {
    return Consumer<BrandController>(
      builder: (context, brandController, _) {
        final brands = [...?brandController.brandModel?.brands];

        // Still loading, or the store has no brands: render nothing.
        if (brands.isEmpty) return const SizedBox.shrink();

        brands.sort((a, b) =>
            (b.brandProductsCount ?? 0).compareTo(a.brandProductsCount ?? 0));

        final List<BrandModel> shown =
            brands.length > _maxItems ? brands.sublist(0, _maxItems) : brands;
        final double size =
            (MediaQuery.of(context).size.width / 4.6).clamp(64.0, 96.0);

        return Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeExtraExtraSmall),
            child: TitleRowWidget(
              title: getTranslated('brand', context),
              onTap: () =>
                  RouterHelper.getBrandViewRoute(action: RouteAction.push),
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          SizedBox(
            height: size + 40,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              scrollDirection: Axis.horizontal,
              itemCount: shown.length,
              itemBuilder: (context, index) {
                final BrandModel brand = shown[index];
                return Padding(
                  padding: EdgeInsetsDirectional.only(
                      start: index == 0 ? Dimensions.homePagePadding : 12,
                      end: index + 1 == shown.length
                          ? Dimensions.homePagePadding
                          : 0),
                  child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => RouterHelper.getBrandCategoryRoute(
                        action: RouteAction.push,
                        isBrand: true,
                        id: brand.id,
                        name: brand.name,
                        image: brand.imageFullUrl?.path,
                      ),
                      child: SizedBox(
                        width: size,
                        child: Column(children: [
                          Container(
                            height: size,
                            width: size,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: AppPalette.isDark(context)
                                  ? AppPalette.darkTint
                                  : Colors.white,
                              border: Border.all(
                                  color: AppPalette.primary
                                      .withValues(alpha: .14)),
                              boxShadow: [
                                BoxShadow(
                                  color: AppPalette.primary
                                      .withValues(alpha: .10),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                )
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CustomImageWidget(
                                  image: brand.imageFullUrl?.path ?? '',
                                  width: size,
                                  height: size,
                                  fit: BoxFit.contain),
                            ),
                          ),
                          const SizedBox(height: Dimensions.paddingSizeEight),
                          Text(brand.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: textMedium.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color)),
                        ]),
                      ),
                    ),
                );
              },
            ),
          ),
        ]);
      },
    );
  }
}
