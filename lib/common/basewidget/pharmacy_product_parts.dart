import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_image_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/glass/glass_widgets.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/controllers/cart_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/domain/models/cart_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/domain/models/product_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/product_details/widgets/favourite_button_widget.dart';
import 'package:kk_thotix_norvex_lunaro/helper/api_checker.dart';
import 'package:kk_thotix_norvex_lunaro/helper/price_converter.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';

/// Price / discount helpers shared by every product card.
class ProductPricing {
  ProductPricing._();

  static bool _clearance(Product p) => (p.clearanceSale?.discountAmount ?? 0) > 0;

  static bool hasDiscount(Product p) =>
      (p.discount != null && p.discount! > 0) || _clearance(p);

  static bool inStock(Product p) =>
      (p.currentStock ?? 0) > 0 || p.productType != 'physical';

  static double rating(Product p) => (p.rating?.isNotEmpty ?? false)
      ? double.tryParse('${p.rating![0].average}') ?? 0
      : 0;

  static String finalPrice(BuildContext context, Product p) =>
      PriceConverter.convertPrice(
        context,
        p.unitPrice,
        discountType: _clearance(p) ? p.clearanceSale?.discountType : p.discountType,
        discount: _clearance(p) ? p.clearanceSale?.discountAmount : p.discount,
      );

  static String originalPrice(BuildContext context, Product p) =>
      PriceConverter.convertPrice(context, p.unitPrice);

  static String discountLabel(BuildContext context, Product p) => _clearance(p)
      ? PriceConverter.percentageCalculation(context, p.unitPrice,
          p.clearanceSale?.discountAmount, p.clearanceSale?.discountType)
      : PriceConverter.percentageCalculation(
          context, p.unitPrice, p.discount, p.discountType);

  static void openDetails(Product p) => RouterHelper.getProductDetailsRoute(
      action: RouteAction.push, productId: p.id, slug: p.slug);
}

/// Coral pill showing the discount ("-10%").
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.label, this.small = false});

  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 7 : 9, vertical: small ? 3 : 4),
      decoration: BoxDecoration(
        gradient: AppPalette.offerGradient,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: AppPalette.accent.withValues(alpha: .30),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(label,
            style: textBold.copyWith(
                color: Colors.white,
                fontSize: small ? Dimensions.fontSizeExtraSmall : Dimensions.fontSizeSmall)),
      ),
    );
  }
}

/// Final price with the struck-through original underneath when discounted.
class ProductPriceText extends StatelessWidget {
  const ProductPriceText({super.key, required this.product, this.large = false});

  final Product product;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final bool discounted = ProductPricing.hasDiscount(product);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            ProductPricing.finalPrice(context, product),
            maxLines: 1,
            style: robotoBold.copyWith(
              color: Theme.of(context).primaryColor,
              fontSize: large ? Dimensions.fontSizeExtraLarge : Dimensions.fontSizeLarge,
            ),
          ),
        ),
        if (discounted)
          Text(
            ProductPricing.originalPrice(context, product),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textRegular.copyWith(
              color: Theme.of(context).hintColor,
              decoration: TextDecoration.lineThrough,
              decorationColor: Theme.of(context).hintColor,
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
      ],
    );
  }
}

/// Parabolic fly-to-cart animation when adding an item to cart.
class CartFlyAnimation {
  static void run({
    required BuildContext context,
    required Offset startOffset,
    String? imageUrl,
    VoidCallback? onComplete,
  }) {
    final overlay = Overlay.of(context);
    final size = MediaQuery.of(context).size;
    // Target center bottom (Cart tab in bottom navigation bar)
    final endOffset = Offset(size.width * 0.5, size.height - 50);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _FlyItem(
        start: startOffset,
        end: endOffset,
        imageUrl: imageUrl,
        onEnd: () {
          entry.remove();
          if (onComplete != null) onComplete();
        },
      ),
    );

    overlay.insert(entry);
  }
}

class _FlyItem extends StatefulWidget {
  final Offset start;
  final Offset end;
  final String? imageUrl;
  final VoidCallback onEnd;

  const _FlyItem({
    required this.start,
    required this.end,
    required this.imageUrl,
    required this.onEnd,
  });

  @override
  State<_FlyItem> createState() => _FlyItemState();
}

class _FlyItemState extends State<_FlyItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onEnd();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final double t = _animation.value;
        final double currentX = widget.start.dx + (widget.end.dx - widget.start.dx) * t;
        final double arcHeight = -100 * (4 * t * (1 - t));
        final double currentY = widget.start.dy + (widget.end.dy - widget.start.dy) * t + arcHeight;
        final double scale = (1.0 - (0.65 * t)).clamp(0.2, 1.0);
        final double opacity = (1.0 - (t * 0.2)).clamp(0.0, 1.0);

        return Positioned(
          left: currentX,
          top: currentY,
          child: IgnorePointer(
            child: Opacity(
              opacity: opacity,
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppPalette.brandGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppPalette.primary.withValues(alpha: .45),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: (widget.imageUrl != null && widget.imageUrl!.isNotEmpty)
                        ? CustomImageWidget(image: widget.imageUrl!, fit: BoxFit.cover)
                        : const Icon(Icons.shopping_basket_rounded, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Gradient "+" that adds one unit to the cart, displays item quantity counter,
/// and triggers a fly-to-cart animation.
class QuickAddCartButton extends StatefulWidget {
  const QuickAddCartButton({super.key, required this.product, this.size = 38});

  final Product product;
  final double size;

  @override
  State<QuickAddCartButton> createState() => _QuickAddCartButtonState();
}

class _QuickAddCartButtonState extends State<QuickAddCartButton> {
  bool _busy = false;

  Future<void> _add() async {
    final Product p = widget.product;
    final bool hasOptions = (p.choiceOptions?.isNotEmpty ?? false) ||
        (p.colors?.isNotEmpty ?? false) ||
        (p.variation?.isNotEmpty ?? false) ||
        (p.digitalVariation?.isNotEmpty ?? false);

    if (hasOptions) {
      ProductPricing.openDetails(p);
      return;
    }
    if (!ProductPricing.inStock(p)) {
      showCustomSnackBar(getTranslated('out_of_stock', context), context);
      return;
    }
    if (_busy) return;

    // Trigger fly-to-cart animation from button position
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final startOffset = renderBox.localToGlobal(Offset.zero);
      CartFlyAnimation.run(
        context: context,
        startOffset: startOffset,
        imageUrl: p.thumbnailFullUrl?.path,
      );
    }

    setState(() => _busy = true);

    final cartController = Provider.of<CartController>(context, listen: false);
    final apiResponse = await cartController.cartServiceInterface!.addToCartListData(
      CartModelBody(productId: p.id, variant: '', color: '', quantity: 1),
      p.choiceOptions ?? [],
      const [],
      0,
      null,
      null,
    );

    if (!mounted) return;
    setState(() => _busy = false);

    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      final bool ok = apiResponse.response!.data['status'] != 0;
      showCustomSnackBar(apiResponse.response!.data['message'], context,
          isError: !ok, isToaster: true);
      await cartController.getCartData(context);
    } else {
      ApiChecker.checkApi(apiResponse);
    }
  }

  Future<void> _updateQuantity(CartController cartController, CartModel cartItem, int cartIndex, bool increment) async {
    if (_busy) return;

    if (increment) {
      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final startOffset = renderBox.localToGlobal(Offset.zero);
        CartFlyAnimation.run(
          context: context,
          startOffset: startOffset,
          imageUrl: widget.product.thumbnailFullUrl?.path,
        );
      }

      setState(() => _busy = true);
      await cartController.updateCartProductQuantity(
        cartItem.id,
        (cartItem.quantity ?? 1) + 1,
        context,
        true,
        cartIndex,
      );
      if (mounted) setState(() => _busy = false);
    } else {
      setState(() => _busy = true);
      if ((cartItem.quantity ?? 1) > 1) {
        await cartController.updateCartProductQuantity(
          cartItem.id,
          (cartItem.quantity ?? 1) - 1,
          context,
          false,
          cartIndex,
        );
      } else {
        await cartController.removeFromCartAPI(cartItem.id, cartIndex);
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double s = widget.size;
    final int? pId = widget.product.id;

    return Selector<CartController, ({int qty, int matchedIndex, int? cartItemId})>(
      selector: (_, cartController) {
        if (pId == null) return (qty: 0, matchedIndex: -1, cartItemId: null);
        int matchedIndex = -1;
        int? cartItemId;
        int qty = 0;
        final list = cartController.cartList;
        for (int i = 0; i < list.length; i++) {
          final item = list[i];
          final int? itemPId = item.productId ?? item.id;
          if (itemPId == pId) {
            matchedIndex = i;
            cartItemId = item.id;
            qty += item.quantity ?? 1;
          }
        }
        return (qty: qty, matchedIndex: matchedIndex, cartItemId: cartItemId);
      },
      builder: (context, cartState, child) {
        final int qty = cartState.qty;
        final int matchedIndex = cartState.matchedIndex;
        final cartController = Provider.of<CartController>(context, listen: false);
        final CartModel? matchedItem =
            (matchedIndex >= 0 && matchedIndex < cartController.cartList.length)
                ? cartController.cartList[matchedIndex]
                : null;

        if (qty > 0 && matchedItem != null && matchedIndex != -1) {
          // Expanded Counter Widget: [-]  qty  [+]
          return AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            height: s,
            padding: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              gradient: AppPalette.brandGradient,
              borderRadius: BorderRadius.circular(s * .42),
              boxShadow: [
                BoxShadow(
                  color: AppPalette.primary.withValues(alpha: .30),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decrease Button [-]
                PressableScale(
                  onTap: () => _updateQuantity(cartController, matchedItem, matchedIndex, false),
                  scale: .80,
                  child: Container(
                    width: s * .72,
                    height: s * .72,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .22),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      qty == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
                      color: Colors.white,
                      size: s * .45,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _busy
                      ? SizedBox(
                          width: 12,
                          height: 12,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          '$qty',
                          style: textBold.copyWith(
                            color: Colors.white,
                            fontSize: Dimensions.fontSizeSmall + 1,
                          ),
                        ),
                ),
                // Increase Button [+]
                PressableScale(
                  onTap: () => _updateQuantity(cartController, matchedItem, matchedIndex, true),
                  scale: .80,
                  child: Container(
                    width: s * .72,
                    height: s * .72,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: Theme.of(context).primaryColor,
                      size: s * .45,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Single Add Button (+)
        return PressableScale(
          onTap: _add,
          scale: .85,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: s,
            height: s,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(s * .38),
              gradient: AppPalette.brandGradient,
              boxShadow: [
                BoxShadow(
                  color: AppPalette.primary.withValues(alpha: .35),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _busy
                  ? SizedBox(
                      key: const ValueKey('busy'),
                      width: s * .42,
                      height: s * .42,
                      child: const CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(
                      Icons.add_rounded,
                      key: const ValueKey('add'),
                      color: Colors.white,
                      size: s * .52,
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// Soft tinted square that frames a product packshot.
class ProductImageTile extends StatelessWidget {
  const ProductImageTile({
    super.key,
    required this.product,
    required this.size,
    this.radius = 18,
  });

  final Product product;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bool inStock = ProductPricing.inStock(product);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: AppPalette.isDark(context)
            ? AppPalette.darkTint
            : Colors.white,
        border: Border.all(color: AppPalette.tint(context), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: Stack(fit: StackFit.expand, children: [
          Padding(
            padding: EdgeInsets.all(size * .05),
            child: CustomImageWidget(
              image: product.thumbnailFullUrl?.path ?? '',
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
          if (!inStock)
            Container(
              color: Colors.white.withValues(alpha: .55),
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppPalette.error,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(getTranslated('out_of_stock', context) ?? '',
                    style: textBold.copyWith(
                        color: Colors.white, fontSize: Dimensions.fontSizeExtraSmall)),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Compact horizontal product card for carousels and lists.
class ProductRowTile extends StatelessWidget {
  const ProductRowTile({super.key, required this.product, this.imageSize = 84});

  final Product product;
  final double imageSize;

  @override
  Widget build(BuildContext context) {
    final double rating = ProductPricing.rating(product);
    return PressableScale(
      scale: .98,
      haptic: false,
      onTap: () => ProductPricing.openDetails(product),
      child: GlassContainer(
        blur: false,
        radius: 22,
        padding: const EdgeInsets.all(8),
        child: Row(children: [
          Stack(clipBehavior: Clip.none, children: [
            ProductImageTile(product: product, size: imageSize, radius: 16),
            if (ProductPricing.hasDiscount(product))
              PositionedDirectional(
                top: -4,
                start: -4,
                child: DiscountBadge(
                    label: ProductPricing.discountLabel(context, product), small: true),
              ),
          ]),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          product.name ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            height: 1.2,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ),
                      if (rating > 0) ...[
                        const SizedBox(height: 2),
                        RatingPill(rating: rating),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(child: ProductPriceText(product: product)),
                  QuickAddCartButton(product: product, size: 30),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.rating, this.count});

  final double rating;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.star_rounded, color: AppPalette.warning, size: 15),
      const SizedBox(width: 2),
      Text(rating.toStringAsFixed(1),
          style: textMedium.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).textTheme.bodyLarge?.color)),
      if (count != null)
        Text(' ($count)',
            style: textRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
    ]);
  }
}

/// Small frosted heart button.
class GlassFavouriteButton extends StatelessWidget {
  const GlassFavouriteButton({super.key, required this.productId});

  final int? productId;

  @override
  Widget build(BuildContext context) {
    return FavouriteButtonWidget(
      backgroundColor: Theme.of(context).cardColor,
      productId: productId,
    );
  }
}
