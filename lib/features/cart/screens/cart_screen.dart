import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_app_bar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_asset_image_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_loader_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/no_internet_screen_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/not_logged_in_bottom_sheet_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/whatsapp_support_button_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/glass/glass_widgets.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/controllers/cart_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/domain/models/cart_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/widgets/cart_page_shimmer_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/widgets/cart_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/shipping/controllers/shipping_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/shipping/widgets/shipping_method_bottom_sheet_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/helper/cart_healper.dart';
import 'package:kk_thotix_norvex_lunaro/helper/price_converter.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/helper/shop_helper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/theme/controllers/theme_controller.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:provider/provider.dart';

import '../../../utill/images.dart';

class CartScreen extends StatefulWidget {
  final bool fromCheckout;
  final int sellerId;
  final bool showBackButton;
  final bool fromDashboard;

  const CartScreen(
      {super.key, this.fromCheckout = false, this.sellerId = 1, this.showBackButton = true, this.fromDashboard = false});

  @override
  CartScreenState createState() => CartScreenState();
}

class CartScreenState extends State<CartScreen> {
  final List<GlobalKey> sellerKeys = [];

  Future<void> _loadData() async {
    await Provider.of<CartController>(Get.context!, listen: false).getCartData(
        Get.context!);
    Provider.of<CartController>(Get.context!, listen: false).setCartData();
    if (Provider
        .of<SplashController>(Get.context!, listen: false)
        .configModel!
        .shippingMethod != 'sellerwise_shipping') {
      Provider
          .of<ShippingController>(Get.context!, listen: false)
          .getAdminShippingMethodList(Get.context!);
    }
  }

  Color _currentColor = Theme
      .of(Get.context!)
      .cardColor; // Initial color
  final Duration duration = const Duration(milliseconds: 500);

  void changeColor() {
    setState(() {
      _currentColor = (_currentColor == Theme
          .of(Get.context!)
          .cardColor) ? Colors.grey.withValues(alpha: .15) : Theme
          .of(Get.context!)
          .cardColor;
      Future.delayed(const Duration(milliseconds: 500)).then((value) {
        reBackColor();
      });
    });
  }

  void _scrollToSeller(int? index) {
    if (index != null) {
      final context = sellerKeys[index].currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.1, // optional: how much from top
        );
      }
    }
  }

  void reBackColor() {
    if (!mounted) return;
    setState(() {
      _currentColor = (_currentColor == Theme
          .of(Get.context!)
          .cardColor) ? Colors.grey.withValues(alpha: .15) : Theme
          .of(Get.context!)
          .cardColor;
    });
  }


  @override
  void initState() {
    _loadData();
    super.initState();
  }

  final tooltipController = JustTheController();
  final Map<String, GlobalKey> _sellerKeyMap = <String, GlobalKey>{};
  String? _lastShippingCartSignature;

  @override
  void dispose() {
    tooltipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SplashController>(
        builder: (context, configProvider, _) {
          return Consumer<ShippingController>(
              builder: (context, shippingController, _) {
                return Consumer<CartController>(
                    builder: (context, cart, child) {
                      double amount = 0.0;
                      double shippingAmount = 0.0;
                      double discount = 0.0;
                      double tax = 0.0;
                      int totalQuantity = 0;
                      int totalPhysical = 0;
                      bool onlyDigital = true;
                      List<CartModel> cartList = [];
                      cartList.addAll(cart.cartList);
                      bool isItemChecked = false;

                      for (CartModel cart in cartList) {
                        if (cart.productType == "physical" && cart.isChecked!) {
                          onlyDigital = false;
                        }
                      }

                      List<String?> orderTypeShipping = [];
                      List<String?> sellerList = [];
                      List<List<String>> productType = [];
                      List<CartModel> sellerGroupList = [];
                      List<List<CartModel>> cartProductList = [];
                      List<List<int>> cartProductIndexList = [];

                      for (CartModel cart in cartList) {
                        if (cart.isChecked! && !isItemChecked) {
                          isItemChecked = true;
                        }
                        if (!sellerList.contains(cart.cartGroupId)) {
                          sellerList.add(cart.cartGroupId);
                          cart.isGroupChecked = false;
                          sellerGroupList.add(cart);
                        }
                      }

                      for (CartModel? seller in sellerGroupList) {
                        List<CartModel> cartLists = [];
                        List<int> indexList = [];
                        List<String> productTypeList = [];
                        bool isSellerChecked = true;
                        for (CartModel cart in cartList) {
                          if (seller?.cartGroupId == cart.cartGroupId) {
                            cartLists.add(cart);
                            indexList.add(cartList.indexOf(cart));
                            productTypeList.add(cart.productType!);
                            if (!cart.isChecked!) {
                              isSellerChecked = false;
                            } else if (cart.isChecked!) {
                              seller?.isGroupItemChecked = true;
                            }
                          }
                        }

                        cartProductList.add(cartLists);
                        productType.add(productTypeList);
                        cartProductIndexList.add(indexList);
                        if (isSellerChecked) {
                          seller?.isGroupChecked = true;
                        }
                      }

                      double freeDeliveryAmountDiscount = 0;
                      for (var seller in sellerGroupList) {
                        if (seller.freeDeliveryOrderAmount?.status == 1 &&
                            seller.isGroupItemChecked!) {
                          freeDeliveryAmountDiscount +=
                          seller.freeDeliveryOrderAmount!.shippingCostSaved!;
                        }
                        if (seller.shippingType == 'order_wise') {
                          orderTypeShipping.add(seller.shippingType);
                        }
                      }

                      if (cart.getData &&
                          configProvider.configModel!.shippingMethod ==
                              'sellerwise_shipping') {
                        final String sig = sellerList.join('|');
                        if (_lastShippingCartSignature != sig) {
                          _lastShippingCartSignature = sig;
                          final snapshot = List<List<CartModel>>.from(cartProductList);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              shippingController.getShippingMethod(context, snapshot);
                            }
                          });
                        }
                      }

                      bool hasAnyChecked = false;
                      for (int i = 0; i < cart.cartList.length; i++) {
                        if (cart.cartList[i].isChecked!) {
                          hasAnyChecked = true;
                          totalQuantity += cart.cartList[i].quantity!;
                          amount += (cart.cartList[i].price! -
                              cart.cartList[i].discount!) *
                              cart.cartList[i].quantity!;
                          discount += cart.cartList[i].discount! *
                              cart.cartList[i].quantity!;
                        }
                      }
                      if (hasAnyChecked &&
                          Provider.of<SplashController>(Get.context!, listen: false)
                                  .configModel
                                  ?.systemTaxIncludeStatus !=
                              1) {
                        tax = CartHelper().calculateVatTax(cartList);
                      }
                      for (int i = 0; i <
                          shippingController.chosenShippingList.length; i++) {
                        if (shippingController.chosenShippingList[i]
                            .isCheckItemExist == 1 && !onlyDigital) {
                          shippingAmount +=
                          shippingController.chosenShippingList[i]
                              .shippingCost!;
                        }
                      }

                      for (int j = 0; j < cartList.length; j++) {
                        if (cartList[j].isChecked!) {
                          shippingAmount += cart.cartList[j].shippingCost ?? 0;
                        }
                      }

                      sellerKeys.clear();
                      for (int i = 0; i < sellerList.length; i++) {
                        final String keyId = sellerList[i] ?? 'seller_$i';
                        sellerKeys.add(_sellerKeyMap.putIfAbsent(keyId, () => GlobalKey()));
                      }

                      final requiredMinOrderQtyCart = _getRequiredMinOrderQtyCartModel(
                          sellerGroupList, cartProductList);
                      final requiredMinOrderAmountCart = _getRequiredMinOrderAmountCartModel(
                          sellerGroupList, cartProductList);


                      return Scaffold(
                        backgroundColor: Colors.transparent,
                        bottomNavigationBar: (!cart.cartLoading &&
                            cartList.isNotEmpty) ?
                        Consumer<SplashController>(
                            builder: (context, configProvider, _) {
                              return SafeArea(
                                  top: false,
                                  child: Padding(
                                  padding: EdgeInsets.fromLTRB(16, 0, 16, widget.fromDashboard ? 10 : 12),
                                  child: GlassContainer(
                                  radius: 28,
                                  sigma: 22,
                                  color: AppPalette.isDark(context) ? const Color(0xE60E2328) : Colors.white.withValues(alpha: .85),
                                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                                  child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                      maxHeight: cartList.isNotEmpty ? 300 : 0,
                                  ),
                                  child: cartList.isNotEmpty ?
                                  SingleChildScrollView(
                                      child: Column(children: [

                                    Padding(padding: const EdgeInsets.only(
                                        bottom: Dimensions.paddingSizeSmall),
                                      child: Row(
                                          mainAxisAlignment: MainAxisAlignment
                                              .spaceBetween, children: [

                                        Expanded(child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                          Text('${getTranslated('total_price', context)}',
                                              maxLines: 1, overflow: TextOverflow.ellipsis,
                                              style: textBold.copyWith(
                                                  fontSize: Dimensions.fontSizeLarge,
                                                  color: Theme.of(context).textTheme.bodyLarge?.color)),
                                          if (Provider.of<SplashController>(Get.context!, listen: false)
                                              .configModel?.systemTaxIncludeStatus == 1)
                                            Text('${getTranslated('inc_vat_tax', context)}',
                                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                                style: textRegular.copyWith(
                                                    fontSize: Dimensions.fontSizeSmall,
                                                    color: Theme.of(context).hintColor)),
                                        ])),
                                        const SizedBox(width: 12),

                                        Text(PriceConverter.convertPrice(
                                            context,
                                            amount + tax + shippingAmount -
                                                freeDeliveryAmountDiscount),
                                            style: robotoBold.copyWith(
                                                color: Theme
                                                    .of(context)
                                                    .primaryColor,
                                                fontSize: Dimensions
                                                    .fontSizeExtraLarge + 2)
                                        ),
                                      ]),
                                    ),



                                    if ((configProvider.configModel?.orderInstructions ?? '').isNotEmpty)
                                      Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: Dimensions.paddingSizeDefault,
                                          vertical: Dimensions.paddingSizeSmall,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.3)),
                                        ),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Icon(Icons.info_outline, size: 18, color: AppPalette.brandInk(context)),
                                            const SizedBox(width: Dimensions.paddingSizeSmall),
                                            Expanded(
                                              child: Text(
                                                configProvider.configModel!.orderInstructions!,
                                                style: textRegular.copyWith(
                                                  fontSize: Dimensions.fontSizeSmall,
                                                  color: AppPalette.brandInk(context),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    
                                    Row(children: [
                                    if ((configProvider.configModel?.companyPhone ?? '').isNotEmpty) ...[
                                      WhatsAppSupportButton(
                                        compact: true,
                                        phoneNumber: configProvider.configModel?.companyPhone,
                                        orderDetails: 'السلام عليكم\n\n📦 تفاصيل السلة:\n━━━━━━━━━━━━━━━━\n📌 عدد المنتجات: ${cartList.length}\n💰 الإجمالي: ${PriceConverter.convertPrice(context, amount)}\n\nأحتاج إلى المساعدة في إتمام الطلب',
                                      ),
                                      const SizedBox(width: 10),
                                    ],
                                    Expanded(child: InkWell(
                                      borderRadius: BorderRadius.circular(18),
                                      onTap: () {
                                      bool hasNull = false;
                                      bool minimum = false;
                                      bool stockOutProduct = false;
                                      bool closeShop = false;
                                      double total = 0;

                                      if (configProvider.configModel!
                                          .shippingMethod ==
                                          'sellerwise_shipping') {
                                        for (int index = 0; index <
                                            sellerGroupList.length; index++) {
                                          bool hasPhysical = false;
                                          for (CartModel cart in cartProductList[index]) {
                                            if (cart.productType ==
                                                'physical') {
                                              hasPhysical = true;
                                              break;
                                            }
                                          }

                                          if (hasPhysical &&
                                              sellerGroupList[index]
                                                  .isGroupItemChecked! &&
                                              sellerGroupList[index]
                                                  .shippingType ==
                                                  'order_wise' &&
                                              Provider
                                                  .of<ShippingController>(
                                                  context, listen: false)
                                                  .shippingList![index]
                                                  .shippingIndex == -1 &&
                                              sellerGroupList[index]
                                                  .isGroupItemChecked!) {
                                            hasNull = true;
                                            break;
                                          }
                                        }
                                      }

                                      for (int index = 0; index <
                                          sellerGroupList.length; index++) {
                                        total = 0;
                                        for (CartModel cart in cartProductList[index]) {
                                          if (cart.isChecked ?? false) {
                                            total +=
                                                (cart.price! - cart.discount!) *
                                                    cart.quantity!;
                                          }
                                        }
                                        log(
                                            "===Here===>$total======${sellerGroupList[index]
                                                .minimumOrderAmountInfo!}>");
                                        if (total < sellerGroupList[index]
                                            .minimumOrderAmountInfo!) {
                                          minimum = true;
                                        }
                                      }

                                      for (int index = 0; index <
                                          sellerGroupList.length; index++) {
                                        for (CartModel cart in cartProductList[index]) {
                                          if (cart.isChecked == true &&
                                              cart.quantity! > cart.productInfo!
                                                  .totalCurrentStock! &&
                                              cart.productType == "physical") {
                                            stockOutProduct = true;
                                            break;
                                          }
                                        }
                                      }


                                      for (int index = 0; index <
                                          sellerGroupList.length; index++) {
                                        if (sellerGroupList[index].shop
                                            ?.vacationEndDate != null) {
                                          bool vacationIsOn = ShopHelper
                                              .isVacationActive(
                                            context,
                                            startDate: sellerGroupList[index]
                                                .shop?.vacationStartDate,
                                            endDate: sellerGroupList[index].shop
                                                ?.vacationEndDate,
                                            vacationDurationType: sellerGroupList[index]
                                                .shop?.vacationDurationType,
                                            vacationStatus: sellerGroupList[index]
                                                .shop?.vacationStatus,
                                            isInHouseSeller: sellerGroupList[index]
                                                .shop?.id == 0,
                                          );

                                          if ((vacationIsOn ||
                                              (sellerGroupList[index].shop
                                                  ?.temporaryClose ?? false)) &&
                                              (sellerGroupList[index]
                                                  .isGroupItemChecked ??
                                                  false)) {
                                            closeShop = true;
                                            break;
                                          }
                                        }
                                      }


                                      if (configProvider.configModel
                                          ?.guestCheckOut == 0 &&
                                          !Provider
                                              .of<AuthController>(
                                              context, listen: false)
                                              .isLoggedIn()) {
                                        showModalBottomSheet(
                                            backgroundColor: Colors.transparent,
                                            context: context,
                                            builder: (_) =>
                                                NotLoggedInBottomSheetWidget(
                                                    fromPage: widget
                                                        .fromDashboard
                                                        ? '${RouterHelper
                                                        .dashboardScreen}?page=cart'
                                                        : RouterHelper
                                                        .cartScreen,
                                                    onLoginSuccess: () {
                                                      RouterHelper
                                                          .getDashboardRoute(
                                                          action: RouteAction
                                                              .pushReplacement,
                                                          page: 'cart');
                                                      Provider
                                                          .of<
                                                          CartController>(
                                                          context,
                                                          listen: false)
                                                          .mergeGuestCart();
                                                    }
                                                ));
                                      }
                                      else if (cart.cartList.isEmpty) {
                                        showCustomSnackBar(getTranslated(
                                            'select_at_least_one_product',
                                            context), context);
                                      } else if (stockOutProduct) {
                                        showCustomSnackBar(getTranslated(
                                            'stock_out_product_in_your_cart',
                                            context), context);
                                      }
                                      else if (closeShop) {
                                        showCustomSnackBar(getTranslated(
                                            'unavailable_shop_product_in_your_cart',
                                            context), context);
                                      }
                                      else if (hasNull &&
                                          configProvider.configModel!
                                              .shippingMethod ==
                                              'sellerwise_shipping' &&
                                          !onlyDigital) {
                                        changeColor();
                                        showCustomSnackBar(getTranslated(
                                            'select_all_shipping_method',
                                            context), context);
                                      }

                                      else
                                      if (shippingController.chosenShippingList
                                          .isEmpty &&
                                          configProvider.configModel!
                                              .shippingMethod !=
                                              'sellerwise_shipping' &&
                                          configProvider.configModel!
                                              .inhouseSelectedShippingType ==
                                              'order_wise' && !onlyDigital) {
                                        showCustomSnackBar(getTranslated(
                                            'select_all_shipping_method',
                                            context), context);
                                      } else if (minimum) {
                                        _scrollToSeller(
                                            requiredMinOrderAmountCart
                                                ?.sellerIndex);
                                        changeColor();
                                        showCustomSnackBar('${getTranslated(
                                            'minimum_order_amount',
                                            context)} ${PriceConverter
                                            .convertPrice(context,
                                            requiredMinOrderAmountCart
                                                ?.sellerCart
                                                .minimumOrderAmountInfo)} ${getTranslated(
                                            'for',
                                            context)} ${requiredMinOrderAmountCart
                                            ?.sellerCart.shop?.name}', context);
                                      } else if (!isItemChecked) {
                                        showCustomSnackBar(getTranslated(
                                            'please_select_items', context),
                                            context);
                                      } else
                                      if (requiredMinOrderQtyCart != null) {
                                        _scrollToSeller(requiredMinOrderQtyCart
                                            .sellerIndex);
                                        changeColor();
                                        showCustomSnackBar('${getTranslated(
                                            'to_order',
                                            context)} ${requiredMinOrderQtyCart
                                            .productCart.name} ${getTranslated(
                                            'min_order_quantity_is',
                                            context)} ${requiredMinOrderQtyCart
                                            .productCart.productInfo
                                            ?.minimumOrderQty}', context);
                                      } else {
                                        int sellerGroupLenght = 0;

                                        for (CartModel seller in sellerGroupList) {
                                          if (seller.isGroupItemChecked!) {
                                            sellerGroupLenght += 1;
                                          }
                                        }

                                        RouterHelper.getCheckoutScreenRoute(
                                          action: RouteAction.push,
                                          cartList: cartList,
                                          fromProductDetails: false,
                                          totalOrderAmount: amount,
                                          shippingFee: shippingAmount -
                                              freeDeliveryAmountDiscount,
                                          discount: discount,
                                          tax: tax,
                                          sellerId: null,
                                          onlyDigital: sellerGroupLenght !=
                                              totalPhysical,
                                          hasPhysical: totalPhysical > 0,
                                          quantity: totalQuantity,
                                        );
                                      }
                                    },
                                      child: Container(
                                        height: 54,
                                        decoration: BoxDecoration(
                                            gradient: AppPalette.brandGradient,
                                            borderRadius: BorderRadius.circular(18),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppPalette.primary.withValues(alpha: .35),
                                                blurRadius: 16,
                                                offset: const Offset(0, 6),
                                              ),
                                            ]),

                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(getTranslated(
                                                'checkout', context)!,
                                                style: textBold.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeLarge,
                                                    color: Colors.white)),
                                            const SizedBox(width: 8),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Colors.white, size: 20),
                                          ],
                                        ),
                                      ),
                                    )),
                                    ]),
                                  ]),
                                  ) : const SizedBox()))));
                            }
                        ) : null,


                        appBar: CustomAppBar(
                            title: getTranslated('my_cart', context),
                            isBackButtonExist: widget.showBackButton),
                        body: Column(children: [
                          cart.cartLoading ? const Expanded(
                              child: CartPageShimmerWidget()) : sellerList
                              .isNotEmpty ?
                          Expanded(child: Column(children: [
                            Expanded(child: RefreshIndicator(
                              onRefresh: () async {
                                await Provider.of<CartController>(
                                    context, listen: false).getCartData(
                                    context);
                              },
                              child: RepaintBoundary(
                                child: ListView.separated(
                                  padding: const EdgeInsets.only(
                                      top: 12,
                                      bottom: 16),
                                  itemCount: sellerList.length,
                                  separatorBuilder: (context, index) {
                                    return const SizedBox(height: 12);
                                  },
                                  itemBuilder: (context, index) {
                                    bool hasPhysical = false;
                                    double totalCost = 0;
                                    bool shopClose = false;
                                    for (CartModel cart in cartProductList[index]) {
                                      if (cart.isChecked ?? false) {
                                        totalCost +=
                                            (cart.price! - cart.discount!) *
                                                cart.quantity!;
                                      }
                                    }

                                    for (CartModel cart in cartProductList[index]) {
                                      if (cart.productType == 'physical' &&
                                          cart.isChecked!) {
                                        hasPhysical = true;
                                        totalPhysical += 1;
                                        break;
                                      }
                                    }


                                    if (sellerGroupList[index].shop
                                        ?.vacationEndDate != null) {
                                      bool vacationIsOn = ShopHelper
                                          .isVacationActive(
                                        context,
                                        startDate: sellerGroupList[index].shop
                                            ?.vacationStartDate,
                                        endDate: sellerGroupList[index].shop
                                            ?.vacationEndDate,
                                        vacationDurationType: sellerGroupList[index]
                                            .shop?.vacationDurationType,
                                        vacationStatus: sellerGroupList[index]
                                            .shop?.vacationStatus,
                                        isInHouseSeller: sellerGroupList[index]
                                            .shop?.id == 0,
                                      );

                                      if (vacationIsOn ||
                                          (sellerGroupList[index].shop
                                              ?.temporaryClose ?? false)) {
                                        shopClose = true;
                                      }
                                    }

                                    return AnimatedContainer(
                                      key: sellerKeys[index],
                                      duration: duration,
                                      margin: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(26),
                                          border: Border.all(color: AppPalette.glassBorder(context), width: 1.2),
                                          color: ((sellerGroupList[index]
                                              .minimumOrderAmountInfo! >
                                              totalCost) ||
                                              (configProvider.configModel!
                                                  .shippingMethod ==
                                                  'sellerwise_shipping' &&
                                                  sellerGroupList[index]
                                                      .shippingType ==
                                                      'order_wise' &&
                                                  Provider
                                                      .of<ShippingController>(
                                                      context, listen: false)
                                                      .shippingList != null &&
                                                  Provider
                                                      .of<ShippingController>(
                                                      context, listen: false)
                                                      .shippingList!
                                                      .isNotEmpty &&
                                                  Provider
                                                      .of<ShippingController>(
                                                      context, listen: false)
                                                      .shippingList
                                                      ?.length == index + 1 &&
                                                  Provider
                                                      .of<ShippingController>(
                                                      context, listen: false)
                                                      .shippingList?[index]
                                                      .shippingIndex == -1 &&
                                                  sellerGroupList[index]
                                                      .isGroupItemChecked ==
                                                      true)) ? _currentColor :
                                          Theme
                                              .of(context)
                                              .cardColor,

                                          boxShadow: AppPalette.softShadow(context)
                                      ),

                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: Dimensions
                                                .paddingSizeSmall),
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start, children: [
                                          sellerGroupList[index].shopInfo!
                                              .isNotEmpty ?

                                          ColoredBox(
                                            color: Colors.transparent,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  top: Dimensions
                                                      .paddingSizeSmall),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment
                                                    .spaceBetween, children: [
                                                Expanded(
                                                    child: Padding(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left: Dimensions
                                                                .paddingSizeSmall),
                                                        child: Column(
                                                          children: [
                                                            Row(children: [
                                                              SizedBox(
                                                                height: 24,
                                                                width: 30,
                                                                child: Checkbox(
                                                                  visualDensity: VisualDensity
                                                                      .compact,
                                                                  side: WidgetStateBorderSide
                                                                      .resolveWith(
                                                                          (
                                                                          states) =>
                                                                          BorderSide(
                                                                              width: 2,
                                                                              color: Theme
                                                                                  .of(
                                                                                  context)
                                                                                  .hintColor
                                                                                  .withValues(
                                                                                  alpha: 0.50))),
                                                                  checkColor: Colors
                                                                      .white,
                                                                  value: sellerGroupList[index]
                                                                      .isGroupChecked,
                                                                  onChanged: (
                                                                      bool? value) async {
                                                                    List<
                                                                        int> ids = [
                                                                    ];
                                                                    for (CartModel cart in cartProductList[index]) {
                                                                      ids.add(
                                                                          cart
                                                                              .id!);
                                                                    }
                                                                    showDialog(
                                                                        context: context,
                                                                        builder: (
                                                                            ctx) => const CustomLoaderWidget());
                                                                    await cart
                                                                        .addRemoveCartSelectedItem(
                                                                        ids,
                                                                        sellerGroupList[index]
                                                                            .isGroupChecked!
                                                                            ? false
                                                                            : true);
                                                                    Navigator
                                                                        .of(Get
                                                                        .context!)
                                                                        .pop();
                                                                  },
                                                                ),
                                                              ),

                                                              Flexible(
                                                                child: InkWell(
                                                                  onTap: () =>
                                                                      _storeScreenRouteCall(
                                                                          sellerGroupList[index]),
                                                                  child: Text(
                                                                      sellerGroupList[index]
                                                                          .shopInfo!,
                                                                      maxLines: 1,
                                                                      overflow: TextOverflow
                                                                          .ellipsis,
                                                                      textAlign: TextAlign
                                                                          .start,
                                                                      style: textBold
                                                                          .copyWith(
                                                                          fontWeight: FontWeight
                                                                              .w500,
                                                                          fontSize: Dimensions
                                                                              .fontSizeLarge,
                                                                          color: Provider
                                                                              .of<
                                                                              ThemeController>(
                                                                              context,
                                                                              listen: false)
                                                                              .darkTheme
                                                                              ?
                                                                          Theme
                                                                              .of(
                                                                              context)
                                                                              .hintColor
                                                                              : Theme
                                                                              .of(
                                                                              context)
                                                                              .textTheme
                                                                              .bodyLarge
                                                                              ?.color)
                                                                  ),
                                                                ),
                                                              ),


                                                              Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal: Dimensions
                                                                          .paddingSizeExtraSmall),
                                                                  child: Text(
                                                                      '(${cartProductList[index]
                                                                          .length})',
                                                                      style: textBold
                                                                          .copyWith(
                                                                          color: Provider
                                                                              .of<
                                                                              ThemeController>(
                                                                              context,
                                                                              listen: false)
                                                                              .darkTheme
                                                                              ?
                                                                          Theme
                                                                              .of(
                                                                              context)
                                                                              .hintColor
                                                                              : Theme
                                                                              .of(
                                                                              context)
                                                                              .primaryColor,
                                                                          fontSize: Dimensions
                                                                              .fontSizeLarge))
                                                              ),

                                                              if(shopClose)
                                                                JustTheTooltip(
                                                                  backgroundColor: Colors
                                                                      .black87,
                                                                  controller: tooltipController,
                                                                  preferredDirection: AxisDirection
                                                                      .down,
                                                                  tailLength: 10,
                                                                  tailBaseWidth: 20,
                                                                  content: Container(
                                                                      width: 150,
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          Dimensions
                                                                              .paddingSizeSmall),
                                                                      child: Text(
                                                                          getTranslated(
                                                                              'store_is_closed',
                                                                              context)!,
                                                                          style: textRegular
                                                                              .copyWith(
                                                                              color: Colors
                                                                                  .white,
                                                                              fontSize: Dimensions
                                                                                  .fontSizeDefault))),
                                                                  child: InkWell(
                                                                    onTap: () =>
                                                                        tooltipController
                                                                            .showTooltip(),
                                                                    child: Padding(
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal: Dimensions
                                                                              .paddingSizeExtraSmall),
                                                                      child: SizedBox(
                                                                          width: 30,
                                                                          child: Image
                                                                              .asset(
                                                                            Images
                                                                                .warning,
                                                                            color: Theme
                                                                                .of(
                                                                                context)
                                                                                .colorScheme
                                                                                .error,)),
                                                                    ),
                                                                  ),
                                                                )
                                                            ]),
                                                          ],
                                                        )
                                                    )
                                                ),

                                                configProvider.configModel!
                                                    .shippingMethod ==
                                                    'sellerwise_shipping' &&
                                                    sellerGroupList[index]
                                                        .shippingType ==
                                                        'order_wise' &&
                                                    hasPhysical ?
                                                SizedBox(width: 180,
                                                  child: configProvider
                                                      .configModel!
                                                      .shippingMethod ==
                                                      'sellerwise_shipping' &&
                                                      sellerGroupList[index]
                                                          .shippingType ==
                                                          'order_wise' &&
                                                      hasPhysical ?
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: Dimensions
                                                            .paddingSizeSmall),
                                                    child: InkWell(onTap: () {
                                                      showModalBottomSheet(
                                                        context: context,
                                                        isScrollControlled: true,
                                                        backgroundColor: Colors
                                                            .transparent,
                                                        builder: (context) =>
                                                            ShippingMethodBottomSheetWidget(
                                                                groupId: sellerGroupList[index]
                                                                    .cartGroupId,
                                                                sellerIndex: index,
                                                                sellerId: sellerGroupList[index]
                                                                    .id),
                                                      );
                                                    },
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                            border: Border.all(
                                                                width: 1.5,
                                                                color: Theme
                                                                    .of(context)
                                                                    .primaryColor
                                                                    .withValues(
                                                                    alpha: 0.15)),
                                                            borderRadius: const BorderRadius
                                                                .all(
                                                                Radius.circular(
                                                                    Dimensions
                                                                        .radiusSmall))),
                                                        child: Padding(
                                                          padding: const EdgeInsets
                                                              .all(Dimensions
                                                              .paddingSizeExtraSmall),
                                                          child: Row(
                                                              mainAxisAlignment: MainAxisAlignment
                                                                  .spaceBetween,
                                                              children: [
                                                                if(shippingController
                                                                    .shippingList ==
                                                                    null ||
                                                                    shippingController
                                                                        .shippingList!
                                                                        .isEmpty ||
                                                                    shippingController
                                                                        .shippingList?[index]
                                                                        .shippingMethodList ==
                                                                        null ||
                                                                    shippingController
                                                                        .chosenShippingList
                                                                        .isEmpty ||
                                                                    shippingController
                                                                        .shippingList![index]
                                                                        .shippingIndex ==
                                                                        -1)

                                                                  Row(children: [
                                                                    SizedBox(
                                                                        width: 15,
                                                                        height: 15,
                                                                        child: Image
                                                                            .asset(
                                                                            Images
                                                                                .delivery,
                                                                            color: Theme
                                                                                .of(
                                                                                context)
                                                                                .textTheme
                                                                                .bodyLarge
                                                                                ?.color)),
                                                                    const SizedBox(
                                                                        width: Dimensions
                                                                            .paddingSizeExtraSmall),
                                                                    Text(
                                                                      getTranslated(
                                                                          'choose_shipping',
                                                                          context)!,
                                                                      style: textRegular
                                                                          .copyWith(
                                                                          color: Theme
                                                                              .of(
                                                                              context)
                                                                              .textTheme
                                                                              .bodySmall
                                                                              ?.color),
                                                                      overflow: TextOverflow
                                                                          .ellipsis,
                                                                      maxLines: 1,),
                                                                  ]
                                                                  ),

                                                                Flexible(
                                                                    child: Text(
                                                                        ((shippingController
                                                                            .shippingList !=
                                                                            null &&
                                                                            shippingController
                                                                                .shippingList!
                                                                                .isNotEmpty &&
                                                                            shippingController
                                                                                .shippingList?[index]
                                                                                .shippingMethodList !=
                                                                                null) &&
                                                                            (shippingController
                                                                                .chosenShippingList
                                                                                .isNotEmpty &&
                                                                                shippingController
                                                                                    .shippingList![index]
                                                                                    .shippingIndex !=
                                                                                    -1))
                                                                            ?

                                                                        shippingController
                                                                            .shippingList![index]
                                                                            .shippingMethodList![shippingController
                                                                            .shippingList![index]
                                                                            .shippingIndex!]
                                                                            .title
                                                                            .toString()
                                                                            : '',

                                                                        style: titilliumSemiBold
                                                                            .copyWith(
                                                                            color: Theme
                                                                                .of(
                                                                                context)
                                                                                .hintColor),
                                                                        maxLines: 1,
                                                                        overflow: TextOverflow
                                                                            .ellipsis,
                                                                        textAlign: TextAlign
                                                                            .end)),

                                                                SizedBox(
                                                                    width: 15,
                                                                    child: Icon(
                                                                        Icons
                                                                            .keyboard_arrow_down,
                                                                        color: Theme
                                                                            .of(
                                                                            context)
                                                                            .textTheme
                                                                            .bodyLarge
                                                                            ?.color)),
                                                                SizedBox(
                                                                    width: Dimensions
                                                                        .paddingSizeExtraSmall)
                                                              ]),
                                                        ),
                                                      ),
                                                    ),
                                                  ) : const SizedBox(),
                                                ) : const SizedBox(),
                                              ],
                                              ),
                                            ),
                                          ) : const SizedBox(),


                                          if((sellerGroupList[index]
                                              .minimumOrderAmountInfo! >
                                              totalCost) ||
                                              (configProvider.configModel!
                                                  .shippingMethod ==
                                                  'sellerwise_shipping' &&
                                                  sellerGroupList[index]
                                                      .shippingType ==
                                                      'order_wise' &&
                                                  hasPhysical))
                                            Padding(
                                              padding: EdgeInsets.only(
                                                  left: Dimensions
                                                      .paddingSizeDefault,
                                                  right: Dimensions
                                                      .paddingSizeDefault,
                                                  top: Dimensions
                                                      .paddingSizeSmall
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment
                                                    .spaceBetween,
                                                crossAxisAlignment: CrossAxisAlignment
                                                    .start,
                                                children: [
                                                  if(configProvider.configModel!
                                                      .shippingMethod ==
                                                      'sellerwise_shipping' &&
                                                      sellerGroupList[index]
                                                          .shippingType ==
                                                          'order_wise' &&
                                                      hasPhysical)
                                                    Container(
                                                      child: ((shippingController
                                                          .shippingList !=
                                                          null &&
                                                          shippingController
                                                              .shippingList!
                                                              .isNotEmpty &&
                                                          shippingController
                                                              .shippingList![index]
                                                              .shippingMethodList !=
                                                              null
                                                          && shippingController
                                                              .shippingList![index]
                                                              .shippingIndex !=
                                                              -1) &&
                                                          shippingController
                                                              .chosenShippingList
                                                              .isNotEmpty) ?
                                                      Column(
                                                          crossAxisAlignment: CrossAxisAlignment
                                                              .start,
                                                          children: [
                                                            Row(children: [
                                                              Text(
                                                                (shippingController
                                                                    .shippingList ==
                                                                    null ||
                                                                    shippingController
                                                                        .shippingList![index]
                                                                        .shippingMethodList ==
                                                                        null ||
                                                                    shippingController
                                                                        .chosenShippingList
                                                                        .isEmpty ||
                                                                    shippingController
                                                                        .shippingList![index]
                                                                        .shippingIndex ==
                                                                        -1)
                                                                    ? ''
                                                                    :
                                                                '${getTranslated(
                                                                    'shipping_cost',
                                                                    context) ??
                                                                    ''} : ',
                                                                style: textRegular
                                                                    .copyWith(
                                                                    color: Theme
                                                                        .of(
                                                                        context)
                                                                        .textTheme
                                                                        .bodyLarge
                                                                        ?.color,
                                                                    fontSize: Dimensions
                                                                        .fontSizeSmall),),

                                                              Text(
                                                                  (shippingController
                                                                      .shippingList ==
                                                                      null ||
                                                                      shippingController
                                                                          .shippingList![index]
                                                                          .shippingMethodList ==
                                                                          null ||
                                                                      shippingController
                                                                          .chosenShippingList
                                                                          .isEmpty ||
                                                                      shippingController
                                                                          .shippingList![index]
                                                                          .shippingIndex ==
                                                                          -1)
                                                                      ? ''
                                                                      : PriceConverter
                                                                      .convertPrice(
                                                                      context,
                                                                      shippingController
                                                                          .shippingList![index]
                                                                          .shippingMethodList![shippingController
                                                                          .shippingList![index]
                                                                          .shippingIndex!]
                                                                          .cost),
                                                                  style: textRegular
                                                                      .copyWith(
                                                                      color: Theme
                                                                          .of(
                                                                          context)
                                                                          .textTheme
                                                                          .bodyLarge
                                                                          ?.color,
                                                                      fontSize: Dimensions
                                                                          .fontSizeSmall),
                                                                  maxLines: 1,
                                                                  overflow: TextOverflow
                                                                      .ellipsis,
                                                                  textAlign: TextAlign
                                                                      .end),
                                                            ],
                                                            ),
                                                            const SizedBox(
                                                                height: Dimensions
                                                                    .paddingSizeExtraSmall),
                                                            Row(children: [
                                                              Text(
                                                                  (shippingController
                                                                      .shippingList ==
                                                                      null ||
                                                                      shippingController
                                                                          .shippingList![index]
                                                                          .shippingMethodList ==
                                                                          null ||
                                                                      shippingController
                                                                          .chosenShippingList
                                                                          .isEmpty ||
                                                                      shippingController
                                                                          .shippingList![index]
                                                                          .shippingIndex ==
                                                                          -1)
                                                                      ? ''
                                                                      :
                                                                  '${getTranslated(
                                                                      'shipping_time',
                                                                      context) ??
                                                                      ''} : ',
                                                                  style: textRegular
                                                                      .copyWith(
                                                                      color: Theme
                                                                          .of(
                                                                          context)
                                                                          .textTheme
                                                                          .bodyLarge
                                                                          ?.color,
                                                                      fontSize: Dimensions
                                                                          .fontSizeSmall)),
                                                              Text(
                                                                  (shippingController
                                                                      .shippingList ==
                                                                      null ||
                                                                      shippingController
                                                                          .shippingList![index]
                                                                          .shippingMethodList ==
                                                                          null ||
                                                                      shippingController
                                                                          .chosenShippingList
                                                                          .isEmpty ||
                                                                      shippingController
                                                                          .shippingList![index]
                                                                          .shippingIndex ==
                                                                          -1)
                                                                      ? ''
                                                                      : '${shippingController
                                                                      .shippingList![index]
                                                                      .shippingMethodList![shippingController
                                                                      .shippingList![index]
                                                                      .shippingIndex!]
                                                                      .duration
                                                                      .toString()} '
                                                                      '',
                                                                  style: textRegular
                                                                      .copyWith(
                                                                      color: Theme
                                                                          .of(
                                                                          context)
                                                                          .textTheme
                                                                          .bodyLarge
                                                                          ?.color,
                                                                      fontSize: Dimensions
                                                                          .fontSizeSmall),
                                                                  maxLines: 1,
                                                                  overflow: TextOverflow
                                                                      .ellipsis,
                                                                  textAlign: TextAlign
                                                                      .end)
                                                            ],
                                                            ),
                                                          ]) : const SizedBox(),
                                                    ),

                                                  if(sellerGroupList[index]
                                                      .minimumOrderAmountInfo! >
                                                      totalCost)
                                                    Padding(
                                                        padding: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 0,
                                                            vertical: 0),
                                                        child: Text(
                                                            '${getTranslated(
                                                                'minimum_order_amount_is',
                                                                context)} '
                                                                '${PriceConverter
                                                                .convertPrice(
                                                                context,
                                                                sellerGroupList[index]
                                                                    .minimumOrderAmountInfo)}',
                                                            style: textRegular
                                                                .copyWith(
                                                                color: Theme
                                                                    .of(context)
                                                                    .colorScheme
                                                                    .error,
                                                                fontSize: 12))),
                                                ],
                                              ),
                                            ),


                                          Container(
                                              padding: const EdgeInsets.only(
                                                  bottom: Dimensions
                                                      .paddingSizeDefault),
                                              decoration: BoxDecoration(
                                                  color: Theme
                                                      .of(context)
                                                      .cardColor),
                                              child: Column(children: [
                                                ListView.builder(
                                                  physics: const NeverScrollableScrollPhysics(),
                                                  shrinkWrap: true,
                                                  padding: const EdgeInsets.all(
                                                      0),
                                                  itemCount: cartProductList[index]
                                                      .length,
                                                  itemBuilder: (context, i) {
                                                    return CartWidget(
                                                      highLightColor: _currentColor,
                                                      cartModel: cartProductList[index][i],
                                                      index: cartProductIndexList[index][i],
                                                      fromCheckout: widget
                                                          .fromCheckout,
                                                    );
                                                  },
                                                ),
                                              ],
                                              )
                                          ),


                                          if(sellerGroupList[index]
                                              .freeDeliveryOrderAmount
                                              ?.status == 1 && hasPhysical &&
                                              sellerGroupList[index]
                                                  .isGroupItemChecked!)
                                            Container(
                                              color: Theme
                                                  .of(context)
                                                  .cardColor,
                                              padding: const EdgeInsets
                                                  .fromLTRB(
                                                Dimensions.paddingSizeDefault,
                                                0,
                                                Dimensions.paddingSizeDefault,
                                                0,
                                              ),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Theme
                                                      .of(context)
                                                      .primaryColor
                                                      .withValues(alpha: 0.03),
                                                  borderRadius: BorderRadius
                                                      .circular(Dimensions
                                                      .paddingSizeExtraSmall),
                                                ),
                                                child: Column(
                                                  children: [
                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom: Dimensions
                                                              .paddingSizeSmall,
                                                          left: Dimensions
                                                              .paddingSizeDefault,
                                                          right: Dimensions
                                                              .paddingSizeDefault,
                                                          top: Dimensions
                                                              .paddingSizeSmall
                                                      ),
                                                      child: Row(children: [
                                                        Container(
                                                            padding: EdgeInsets
                                                                .all(Dimensions
                                                                .paddingSizeExtraSmall),
                                                            decoration: BoxDecoration(
                                                              color: (sellerGroupList[index]
                                                                  .freeDeliveryOrderAmount!
                                                                  .percentage! <
                                                                  100)
                                                                  ?
                                                              Theme
                                                                  .of(context)
                                                                  .colorScheme
                                                                  .onSecondary
                                                                  : Theme
                                                                  .of(context)
                                                                  .colorScheme
                                                                  .onTertiaryContainer,
                                                              borderRadius: BorderRadius
                                                                  .circular(
                                                                  Dimensions
                                                                      .radiusSmall),
                                                            ),
                                                            child: CustomAssetImageWidget(
                                                                Images
                                                                    .freeDeliveryIcon)
                                                        ),

                                                        if(sellerGroupList[index]
                                                            .freeDeliveryOrderAmount!
                                                            .amountNeed! > 0)
                                                          Padding(
                                                            padding: const EdgeInsets
                                                                .symmetric(
                                                                horizontal: Dimensions
                                                                    .paddingSizeExtraSmall),
                                                            child: Text(
                                                                PriceConverter
                                                                    .convertPrice(
                                                                    context,
                                                                    sellerGroupList[index]
                                                                        .freeDeliveryOrderAmount!
                                                                        .amountNeed!),
                                                                style: textMedium
                                                                    .copyWith(
                                                                    color: Theme
                                                                        .of(
                                                                        context)
                                                                        .primaryColor)),),
                                                        sellerGroupList[index]
                                                            .freeDeliveryOrderAmount!
                                                            .percentage! < 100 ?
                                                        Text('${getTranslated(
                                                            'add_more_for_free_delivery',
                                                            context)}',
                                                            style: textMedium
                                                                .copyWith(
                                                                color: Theme
                                                                    .of(context)
                                                                    .textTheme
                                                                    .titleMedium
                                                                    ?.color)) :
                                                        Padding(
                                                          padding: const EdgeInsets
                                                              .symmetric(
                                                              horizontal: Dimensions
                                                                  .paddingSizeExtraSmall),
                                                          child: Text(
                                                              '${getTranslated(
                                                                  'you_got_free_delivery',
                                                                  context)}',
                                                              style: textMedium
                                                                  .copyWith(
                                                                  color: Theme
                                                                      .of(
                                                                      context)
                                                                      .textTheme
                                                                      .titleMedium
                                                                      ?.color)),
                                                        )
                                                      ],),
                                                    ),

                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .fromLTRB(Dimensions
                                                          .paddingSizeDefault,
                                                          0, Dimensions
                                                              .paddingSizeDefault,
                                                          Dimensions
                                                              .paddingSizeDefault),
                                                      child: LinearPercentIndicator(
                                                        padding: EdgeInsets
                                                            .zero,
                                                        barRadius: const Radius
                                                            .circular(Dimensions
                                                            .paddingSizeDefault),
                                                        width: MediaQuery
                                                            .of(context)
                                                            .size
                                                            .width - 60,
                                                        lineHeight: 4.0,
                                                        percent: sellerGroupList[index]
                                                            .freeDeliveryOrderAmount!
                                                            .percentage! / 100,
                                                        backgroundColor: Provider
                                                            .of<
                                                            ThemeController>(
                                                            context,
                                                            listen: false)
                                                            .darkTheme ?
                                                        Theme
                                                            .of(context)
                                                            .primaryColor
                                                            .withValues(
                                                            alpha: .5) : Theme
                                                            .of(context)
                                                            .primaryColor
                                                            .withValues(
                                                            alpha: .2),
                                                        progressColor: (sellerGroupList[index]
                                                            .freeDeliveryOrderAmount!
                                                            .percentage! <
                                                            100 &&
                                                            !Provider
                                                                .of<
                                                                ThemeController>(
                                                                context,
                                                                listen: false)
                                                                .darkTheme) ?
                                                        Theme
                                                            .of(context)
                                                            .colorScheme
                                                            .onSecondary : Theme
                                                            .of(context)
                                                            .colorScheme
                                                            .onTertiaryContainer,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                        ]),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            ),

                            (!onlyDigital &&
                                configProvider.configModel!.shippingMethod !=
                                    'sellerwise_shipping' &&
                                configProvider.configModel!
                                    .inhouseSelectedShippingType ==
                                    'order_wise') ?
                            InkWell(onTap: () {
                              showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) =>
                                  const ShippingMethodBottomSheetWidget(
                                      groupId: 'all_cart_group',
                                      sellerIndex: 0,
                                      sellerId: 1));
                            },
                              borderRadius: BorderRadius.circular(18),
                              child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                                child: Container(decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    border: Border.all(
                                        width: 1.2, color: AppPalette.glassBorder(context)),
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(18))),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14.0),
                                    child: Row(
                                        mainAxisAlignment: MainAxisAlignment
                                            .spaceBetween, children: [

                                      Row(children: [
                                        SizedBox(width: 15,
                                            height: 15,
                                            child: Image.asset(
                                                Images.delivery, color: Theme
                                                .of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.color)),
                                        const SizedBox(width: Dimensions
                                            .paddingSizeExtraSmall),
                                        Text(getTranslated(
                                            'choose_shipping', context)!,
                                          style: textRegular,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,),
                                      ]),

                                      Row(mainAxisAlignment: MainAxisAlignment
                                          .end, children: [
                                        Text((shippingController.shippingList ==
                                            null || shippingController
                                            .chosenShippingList.isEmpty ||
                                            shippingController.shippingList!
                                                .isEmpty ||
                                            shippingController.shippingList![0]
                                                .shippingMethodList == null ||
                                            shippingController.shippingList![0]
                                                .shippingIndex == -1) ? ''
                                            : shippingController
                                            .shippingList![0]
                                            .shippingMethodList![shippingController
                                            .shippingList![0].shippingIndex!]
                                            .title.toString(),
                                          style: titilliumSemiBold.copyWith(
                                              color: Theme
                                                  .of(context)
                                                  .hintColor),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,),
                                        const SizedBox(width: Dimensions
                                            .paddingSizeExtraSmall),
                                        Icon(Icons.keyboard_arrow_down,
                                            color: Theme
                                                .of(context)
                                                .primaryColor),
                                      ]),
                                    ]),
                                  ),
                                ),
                              ),
                            ) : const SizedBox(),


                          ]),
                          ) :
                          const Expanded(child: NoInternetOrDataScreenWidget(
                            icon: Images.emptyCart, icCart: true,
                            isNoInternet: false, message: 'no_product_in_cart',
                          )),
                        ]),
                      );
                    });
              }
          );
        }
    );
  }


  ({CartModel productCart, CartModel sellerCart, int? sellerIndex})? _getRequiredMinOrderQtyCartModel(
      List<CartModel> sellerGroupList,
      List<List<CartModel>> cartProductList,) {
    for (int index = 0; index < sellerGroupList.length; index++) {
      for (CartModel cart in cartProductList[index]) {
        if (cart.isChecked == true &&
            cart.quantity! < (cart.productInfo?.minimumOrderQty ?? 1)) {
          return (
          productCart: cart,
          sellerCart: sellerGroupList[index],
          sellerIndex: index
          );
        }
      }
    }
    return null;
  }


  ({CartModel productCart, CartModel sellerCart, int sellerIndex})? _getRequiredMinOrderAmountCartModel(
      List<CartModel> sellerGroupList,
      List<List<CartModel>> cartProductList,) {
    double total;
    bool minimum = false;
    for (int index = 0; index < sellerGroupList.length; index++) {
      total = 0;
      for (CartModel cart in cartProductList[index]) {
        if (cart.isChecked ?? false) {
          total += (cart.price! - cart.discount!) * cart.quantity!;
        }
      }
      log("===Here===>$total======${sellerGroupList[index]
          .minimumOrderAmountInfo!}>");
      if (total < sellerGroupList[index].minimumOrderAmountInfo!) {
        minimum = true;
        return (
        productCart: cartProductList[0][0],
        sellerCart: sellerGroupList[index],
        sellerIndex: index
        );
      }
    }
    return null;
  }


  void _storeScreenRouteCall(CartModel sellerList) {
    if (sellerList.sellerIs == 'admin') {
      RouterHelper.getTopSellerRoute(
          action: RouteAction.push,
          sellerId: 0,
          fromMore: false,
          temporaryClose: Provider
              .of<SplashController>(context, listen: false)
              .configModel
              ?.inhouseTemporaryClose
              ?.status ?? false,
          vacationStatus: Provider
              .of<SplashController>(context, listen: false)
              .configModel
              ?.inhouseVacationAdd
              ?.status,
          vacationEndDate: Provider
              .of<SplashController>(context, listen: false)
              .configModel
              ?.inhouseVacationAdd
              ?.vacationEndDate,
          vacationStartDate: Provider
              .of<SplashController>(context, listen: false)
              .configModel
              ?.inhouseVacationAdd
              ?.vacationStartDate,
          vacationDurationType: Provider
              .of<SplashController>(context, listen: false)
              .configModel
              ?.inhouseVacationAdd
              ?.vacationDurationType,
          name: Provider
              .of<SplashController>(context, listen: false)
              .configModel
              ?.inHouseShop
              ?.name,
          banner: Provider
              .of<SplashController>(context, listen: false)
              .configModel
              ?.inHouseShop
              ?.bannerFullUrl
              ?.path,
          image: Provider
              .of<SplashController>(context, listen: false)
              .configModel
              ?.inHouseShop
              ?.imageFullUrl
              ?.path
      );
    } else {
      RouterHelper.getTopSellerRoute(
          action: RouteAction.push,
          sellerId: sellerList.shop?.sellerId,
          temporaryClose: sellerList.shop?.temporaryClose,
          vacationStatus: sellerList.shop?.vacationStatus,
          vacationEndDate: sellerList.shop?.vacationEndDate,
          vacationStartDate: sellerList.shop?.vacationStartDate,
          vacationDurationType: sellerList.shop?.vacationDurationType,
          name: sellerList.shop?.name,
          banner: sellerList.shop?.bannerFullUrl?.path,
          image: sellerList.shop?.imageFullUrl?.path
      );
    }
  }

}
