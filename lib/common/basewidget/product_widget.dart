import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/pharmacy_product_parts.dart';
import 'package:kk_thotix_norvex_lunaro/common/glass/glass_widgets.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/domain/models/product_model.dart';
import 'package:kk_thotix_norvex_lunaro/helper/responsive_helper.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';

/// Grid product card: framed packshot, discount + favourite on the image,
/// two-line name, rating, price and an animated quick-add button.
class ProductWidget extends StatelessWidget {
  final Product productModel;
  final int productNameLine;
  final double? margin;
  const ProductWidget(
      {super.key,
      required this.productModel,
      this.productNameLine = 2,
      this.margin});

  @override
  Widget build(BuildContext context) {
    final Product p = productModel;
    final double rating = ProductPricing.rating(p);
    final TextStyle nameStyle = textMedium.copyWith(
      fontSize: Dimensions.fontSizeDefault,
      height: 1.4,
      color: Theme.of(context).textTheme.bodyLarge?.color,
    );

    return Padding(
      padding: EdgeInsets.all(margin ?? Dimensions.paddingSizeExtraSmall),
      child: PressableScale(
        scale: .97,
        haptic: false,
        onTap: () => ProductPricing.openDetails(p),
        child: GlassContainer(
          blur: false,
          radius: 24,
          padding: const EdgeInsets.all(8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double nameHeight =
                  (nameStyle.fontSize! * nameStyle.height!) * productNameLine + 4;
              final bool discounted = ProductPricing.hasDiscount(p);
              final double priceHeight = discounted
                  ? (ResponsiveHelper.isTab(context) ? 48.0 : 44.0)
                  : 24.0;
              final double rowHeight = priceHeight > 38.0 ? priceHeight : 38.0;
              final double bottomContentHeight =
                  12 + nameHeight + 4 + 18 + 6 + rowHeight;

              final bool isFinite = constraints.maxHeight.isFinite;
              final double availableForImage = isFinite
                  ? (constraints.maxHeight - bottomContentHeight)
                  : constraints.maxWidth;
              final double imageSize = isFinite
                  ? availableForImage.clamp(60.0, constraints.maxWidth)
                  : constraints.maxWidth;

              final Widget imageWidget = Center(
                child: Stack(children: [
                  ProductImageTile(
                      product: p, size: imageSize, radius: 18),
                  if (discounted)
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: DiscountBadge(
                          label: ProductPricing.discountLabel(context, p),
                          small: true),
                    ),
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: GlassFavouriteButton(productId: p.id),
                  ),
                ]),
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isFinite) Expanded(child: imageWidget) else imageWidget,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 10, 4, 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Fixed height keeps prices aligned across the grid.
                        SizedBox(
                          height: nameHeight,
                          child: Text(
                            p.name ?? '',
                            maxLines: productNameLine,
                            overflow: TextOverflow.ellipsis,
                            style: nameStyle,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 18,
                          child: rating > 0
                              ? RatingPill(rating: rating, count: p.reviewCount)
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: ProductPriceText(product: p)),
                            const SizedBox(width: 6),
                            QuickAddCartButton(product: p),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
