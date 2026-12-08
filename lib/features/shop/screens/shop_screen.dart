import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/controllers/seller_product_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/search_product/controllers/search_product_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/domain/enums/vacation_duration_type.dart';
import 'package:kk_thotix_norvex_lunaro/helper/shop_helper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/controllers/localization_controller.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/features/brand/controllers/brand_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/category/controllers/category_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/coupon/controllers/coupon_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/controllers/shop_controller.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/product_filter_dialog_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/search_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/screens/home_screens.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/screens/overview_screen.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/widgets/shop_info_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/widgets/shop_product_view_list.dart';
import 'package:provider/provider.dart';

class TopSellerProductScreen extends StatefulWidget {
  final int? sellerId;
  final bool? temporaryClose;
  final bool? vacationStatus;
  final DateTime? vacationEndDate;
  final DateTime? vacationStartDate;
  final VacationDurationType? vacationDurationType;
  final String? name;
  final String? banner;
  final String? image;
  final bool fromMore;
  final int? totalReview;
  final int? totalProduct;
  final String? rating;
  const TopSellerProductScreen({
    super.key,
    this.sellerId,
    this.temporaryClose,
    this.vacationStatus,
    required this.vacationEndDate,
    required this.vacationStartDate,
    required this.vacationDurationType,
    this.name, this.banner,
    this.image,
    this.fromMore = false, this.totalReview, this.totalProduct, this.rating,
  });

  @override
  State<TopSellerProductScreen> createState() => _TopSellerProductScreenState();
}

class _TopSellerProductScreenState extends State<TopSellerProductScreen> with TickerProviderStateMixin{
  final ScrollController _scrollController = ScrollController();
  TextEditingController searchController = TextEditingController();
  bool vacationIsOn = false;
  TabController? _tabController;
  int selectedIndex = 0;

  int get _sellerId => widget.sellerId ?? 0;
  bool get _temporaryClose => widget.temporaryClose ?? false;

  Future<void> _load() async {
    final ctx = Get.context!;
    final String sellerIdStr = _sellerId.toString();
    final int sellerId = _sellerId;
    await Future.wait<void>([
      Provider.of<ShopController>(ctx, listen: false).getClearanceShopProductList('clearance_sale', '1', sellerIdStr),
      Provider.of<SellerProductController>(ctx, listen: false).getSellerProductList(sellerIdStr, 1, ""),
      Provider.of<ShopController>(ctx, listen: false).getSellerInfo(sellerIdStr),
      Provider.of<SellerProductController>(ctx, listen: false).getSellerWiseBestSellingProductList(sellerIdStr, 1),
      Provider.of<SellerProductController>(ctx, listen: false).getSellerWiseFeaturedProductList(sellerIdStr, 1),
      Provider.of<SellerProductController>(ctx, listen: false).getSellerWiseRecommendedProductList(sellerIdStr, 1),
      Provider.of<CouponController>(ctx, listen: false).getSellerWiseCouponList(sellerId, 1),
      Provider.of<CategoryController>(ctx, listen: false).getSellerWiseCategoryList(sellerId),
      Provider.of<BrandController>(ctx, listen: false).getSellerWiseBrandList(sellerId),
    ]);
  }

  @override
  void initState() {
    super.initState();
    vacationIsOn = ShopHelper.isVacationActive(
      context, startDate: widget.vacationStartDate,
      endDate: widget.vacationEndDate,
      vacationDurationType: widget.vacationDurationType,
      vacationStatus: widget.vacationStatus,
      isInHouseSeller: _sellerId == 0,
    );

    // Clear any previously visited store's products & coupons so switching stores
    // never flashes stale items from another factory/store.
    Provider.of<SellerProductController>(context, listen: false).clearSellerProducts();
    Provider.of<CouponController>(context, listen: false).clearSellerCoupons();

    // Default to Tab 0 ("All Products") so every factory/store immediately displays
    // all of its products with search & filters, matching the web storefront.
    Provider.of<ShopController>(context, listen: false).setMenuItemIndex(0, notify: false);

    searchController.clear();
    _load();
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    Provider.of<SearchProductController>(context, listen: false).clearSellerAuthorHouse();
    Provider.of<SearchProductController>(context, listen: false).getAuthorList(_sellerId);
    Provider.of<SearchProductController>(context, listen: false).getPublishingHouseList(_sellerId);
    Provider.of<SearchProductController>(context, listen: false).setProductTypeIndex(0, false);
    Provider.of<ShopController>(context, listen: false).setShopName(widget.name, notify: false);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    searchController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        Provider.of<SellerProductController>(context, listen: false).clearSellerProducts();
        Provider.of<CouponController>(Get.context!, listen: false).clearSellerCoupons();
        Provider.of<CategoryController>(Get.context!, listen: false).onUpdateFilteredCategoryList(isSeller: false);
        Provider.of<BrandController>(Get.context!, listen: false).onUpdateFiltererBrandList(isSeller: false);
        Provider.of<ShopController>(Get.context!, listen: false).nullShopInfoModel();
        Provider.of<CategoryController>(Get.context!, listen: false).uncheckSellerCategoryList();
        Provider.of<BrandController>(Get.context!, listen: false).uncheckSellerBrandList();
      },
      child: Scaffold(
          resizeToAvoidBottomInset: false,
          // appBar: CustomAppBar(title: widget.name),
          body: Consumer<ShopController>(
              builder: (context, sellerProvider, _) {
                final bool isAllProductsTab = sellerProvider.shopMenuIndex == 0;
                return RefreshIndicator(
                  onRefresh: _load,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                  SliverToBoxAdapter(
                    child: ShopInfoWidget(
                      vacationIsOn: vacationIsOn,
                      sellerName: widget.name ?? "",
                      sellerId: _sellerId,
                      banner: widget.banner ?? '',
                      shopImage: widget.image ?? '',
                      temporaryClose: _temporaryClose,
                      totalReview: widget.totalReview,
                      totalProduct: widget.totalProduct,
                      rating: widget.rating,
                      fromMore: widget.fromMore,
                      vacationDurationType: widget.vacationDurationType,
                      vacationEndDate: widget.vacationEndDate,
                      vacationStartDate: widget.vacationStartDate,
                    )
                  ),

                  SliverPersistentHeader(pinned: true,
                    delegate: SliverDelegate(
                      height: (isAllProductsTab ? 140 : 64) + MediaQuery.paddingOf(context).top * 0.65,
                      child: Container(
                        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top * 0.65),
                        color: Theme.of(context).canvasColor,
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                            Expanded(child: Container(height: 48,
                              margin: const EdgeInsetsDirectional.only(start: 16, end: 8),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor.withValues(alpha: .9),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppPalette.glassBorder(context)),
                              ),
                              child: Padding(
                                padding: EdgeInsets.zero,
                                child: TabBar(physics: const NeverScrollableScrollPhysics(),
                                  isScrollable: false,
                                  dividerColor: Colors.transparent,
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  indicator: BoxDecoration(gradient: AppPalette.brandGradient, borderRadius: BorderRadius.circular(14)),
                                  splashBorderRadius: BorderRadius.circular(14),
                                  padding: const EdgeInsets.all(0),
                                  controller: _tabController,
                                  labelColor: Colors.white,
                                  unselectedLabelColor: Theme.of(context).hintColor,
                                  onTap: (value){
                                    sellerProvider.setMenuItemIndex(value);
                                    searchController.clear();},
                                  unselectedLabelStyle: textMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                                  labelStyle: textBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                                  tabs: [
                                    Tab(text: getTranslated("all_products", context)),
                                    Tab(text: getTranslated("offers_and_featured", context) ?? getTranslated("overview", context)),
                                  ],
                                ),
                              ),
                            ),
                            ),



                            if(isAllProductsTab)
                              Stack(
                                children: [
                                  Padding(padding:  EdgeInsets.only(right: Provider.of<LocalizationController>(context, listen: false).isLtr ?Dimensions.paddingSizeDefault: 0,
                                    left: Provider.of<LocalizationController>(context, listen: false).isLtr ? 0 : Dimensions.paddingSizeDefault),
                                    child: InkWell(onTap: () => showModalBottomSheet(context: context,
                                      isScrollControlled: true, backgroundColor: Colors.transparent,
                                      builder: (c) =>  ProductFilterDialog(sellerId: _sellerId)),

                                      child: Container(decoration: BoxDecoration(
                                        color: Theme.of(context).cardColor,
                                        border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha:.35)),
                                        borderRadius: BorderRadius.circular(14)),
                                        width: 48,height: 48,
                                        child: Icon(Icons.tune_rounded, size: 20, color: AppPalette.brandInk(context))))
                                  ),

                                  Consumer<SellerProductController>(
                                    builder: (context, sellerProductController, _) {
                                      return sellerProductController.isFilterApply ?
                                        CircleAvatar(radius: 5, backgroundColor: Theme.of(context).primaryColor) :
                                        const SizedBox();
                                    }
                                  )
                                ],
                              ),
                          ]),


                          if(isAllProductsTab)
                            Container(
                              color: Theme.of(context).canvasColor,
                              child: SearchWidget(hintText: '${getTranslated('search_hint', context)}', sellerId: _sellerId)
                            )]
                        )
                      )
                    )
                  ),

                  SliverToBoxAdapter(
                    child: isAllProductsTab
                        ? Padding(
                            padding: const EdgeInsets.fromLTRB(
                              Dimensions.paddingSizeSmall,
                              Dimensions.paddingSizeSmall,
                              Dimensions.paddingSizeSmall,
                              24,
                            ),
                            child: ShopProductViewList(
                              scrollController: _scrollController,
                              sellerId: _sellerId,
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: ShopOverviewScreen(
                              sellerId: _sellerId,
                              scrollController: _scrollController,
                            ),
                          ),
                  ),

                ]),
                );
              }
          )
      ),
    );
  }
}
