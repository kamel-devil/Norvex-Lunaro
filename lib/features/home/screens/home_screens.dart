import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/title_row_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/address/controllers/address_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/controllers/banner_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/widgets/banners_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/widgets/footer_banner_slider_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/widgets/single_banner_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/brand/controllers/brand_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/brand/widgets/brand_list_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/controllers/cart_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/category/controllers/category_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/category/widgets/category_list_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/clearance_sale/widgets/clearance_sale_list_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/controllers/featured_deal_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/controllers/flash_deal_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/widgets/featured_deal_list_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/widgets/flash_deals_list_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/shimmers/flash_deal_shimmer.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/widgets/announcement_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/widgets/aster_theme/find_what_you_need_shimmer.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/widgets/featured_product_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/widgets/product_list_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/widgets/product_type_popup_menu_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/widgets/search_home_page_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/notification/controllers/notification_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/controllers/product_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/widgets/home_category_product_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/widgets/latest_product_list_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/widgets/recommended_product_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/profile/controllers/profile_contrroller.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/controllers/shop_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/widgets/top_seller_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/domain/models/config_model.dart';
import 'package:kk_thotix_norvex_lunaro/helper/responsive_helper.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/theme/controllers/theme_controller.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:kk_thotix_norvex_lunaro/utill/images.dart';
import 'package:provider/provider.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();

  static Future<void> loadData(bool reload) async {
    final flashDealController = Provider.of<FlashDealController>(Get.context!, listen: false);
    final shopController = Provider.of<ShopController>(Get.context!, listen: false);
    final categoryController = Provider.of<CategoryController>(Get.context!, listen: false);
    final bannerController = Provider.of<BannerController>(Get.context!, listen: false);
    final addressController = Provider.of<AddressController>(Get.context!, listen: false);
    final productController = Provider.of<ProductController>(Get.context!, listen: false);
    final brandController = Provider.of<BrandController>(Get.context!, listen: false);
    final featuredDealController = Provider.of<FeaturedDealController>(Get.context!, listen: false);
    final notificationController = Provider.of<NotificationController>(Get.context!, listen: false);
    final cartController = Provider.of<CartController>(Get.context!, listen: false);
    final profileController = Provider.of<ProfileController>(Get.context!, listen: false);
    final splashController = Provider.of<SplashController>(Get.context!, listen: false);

    if(flashDealController.flashDealList.isEmpty || reload) {
      // await flashDealController.getFlashDealList(reload, false);
    }

    // Config is already loaded by the splash screen (the dashboard needs it to pick this screen);
    // only re-fetch it on pull-to-refresh.
    if (reload) {
      splashController.initConfig(Get.context!, null, null);
    }

    categoryController.getCategoryList(reload);

    bannerController.getBannerList();

    shopController.getAllSellerList(offset: 1, isUpdate: reload);
    shopController.getTopSellerList(offset: 1, isUpdate: reload);

    addressController.getAddressList();


    cartController.getCartData(Get.context!);

    productController.getHomeCategoryProductList(reload);

    brandController.getBrandList(offset: 1, isUpdate: reload);

    featuredDealController.getFeaturedDealList();

    // productController.getLProductList('1', reload: reload);

    productController.getLatestProductList(1, isUpdate: reload);
    productController.getSelectedProductModel(1, isUpdate: reload);

    productController.getFeaturedProductModel(1, isUpdate: reload);

    productController.getRecommendedProduct();


    productController.getClearanceAllProductList(1, isUpdate: reload);



      if(notificationController.notificationModel == null ||
          (notificationController.notificationModel != null
              && notificationController.notificationModel!.notification!.isEmpty)
          || reload) {
        notificationController.getNotificationList(1);
      }

      if(Provider.of<AuthController>(Get.context!, listen: false).isLoggedIn() && profileController.userInfoModel == null){
        await profileController.getUserInfo(Get.context!);
      }
    }
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();


  void passData(int index, String title) {
    index = index;
    title = title;
  }

  bool singleVendor = false;
  @override
  void initState() {
    super.initState();

    singleVendor = Provider.of<SplashController>(context, listen: false).configModel!.businessMode == "single";
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashController>(context, listen: false).configModel;


    return Scaffold(resizeToAvoidBottomInset: false,
      body: SafeArea(child: RefreshIndicator(
        onRefresh: () async {
          await HomePage.loadData(true);
        },
        child: CustomScrollView(
          controller: _scrollController,
          cacheExtent: 600,
          slivers: [
            SliverAppBar(
              floating: true,
              elevation: 0,
              centerTitle: false,
              automaticallyImplyLeading: false,
              backgroundColor: Theme.of(context).highlightColor,
              title: Image.asset(Images.logoWithNameImage, height: 35),
            ),

            SliverToBoxAdapter(child: Provider.of<SplashController>(context, listen: false).configModel!.announcement!.status == '1'?
            Consumer<SplashController>(
                builder: (context, announcement, _){
                  return (announcement.configModel!.announcement!.announcement != null && announcement.onOff)?
                  AnnouncementWidget(announcement: announcement.configModel!.announcement):const SizedBox();
                }): const SizedBox()),

            SliverPersistentHeader(pinned: true, delegate: SliverSearchDelegate(
              child: InkWell(
                onTap: ()=> RouterHelper.getSearchRoute(action: RouteAction.push),
                child: const Hero(tag: 'search', child: Material(child: SearchHomePageWidget())),
              ),
            )),


            SliverToBoxAdapter(
              child: BannersWidget(),
            ),
            SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeDefault)),


            SliverToBoxAdapter(
              child: CategoryListWidget(isHomePage: true),
            ),
            SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeDefault)),

            SliverToBoxAdapter(
              child: Column(
                children: [
                  Consumer<FlashDealController>(builder: (context, megaDeal, child) {
                    return  megaDeal.flashDeal == null ? const FlashDealShimmer()
                        : megaDeal.flashDealList.isNotEmpty ? Column(children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                        child: TitleRowWidget(
                          title: getTranslated('flash_deal', context)?.toUpperCase(),
                          eventDuration: megaDeal.flashDeal != null ? megaDeal.duration : null,
                          onTap: () {
                            RouterHelper.getFlashDealScreenViewRoute();
                          },
                          isFlash: true,
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                        child: Text(getTranslated('hurry_up_the_offer_is_limited_grab_while_it_lasts', context)??'',
                          style: textRegular.copyWith(color: Provider.of<ThemeController>(context, listen: false).darkTheme?
                          Theme.of(context).hintColor : Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeDefault),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      const FlashDealsListWidget()

                    ]) : const SizedBox.shrink();
                  }),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                ],
              ),
            ),


            SliverToBoxAdapter(
              child: Consumer<FeaturedDealController>(
                  builder: (context, featuredDealProvider, child) {
                    return  featuredDealProvider.featuredDealProductList != null? featuredDealProvider.featuredDealProductList!.isNotEmpty ?
                    Column(
                      children: [
                        Stack(children: [
                          Container(
                            width: MediaQuery.of(context).size.width,
                            height: 150,
                            color: Provider.of<ThemeController>(context, listen: false).darkTheme ?
                            Theme.of(context).highlightColor
                                : Theme.of(context).colorScheme.onTertiary,
                          ),

                          Column(children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                              child: TitleRowWidget(
                                title: '${getTranslated('featured_deals', context)}',
                                onTap: () {
                                  RouterHelper.getFeaturedDealScreenViewRoute();
                                },
                              ),
                            ),

                            const FeaturedDealsListWidget(),
                          ]),
                        ]),

                        const SizedBox(height: Dimensions.paddingSizeDefault),
                      ],
                    ) : const SizedBox.shrink() : const FindWhatYouNeedShimmer();}
              ),
            ),


            SliverToBoxAdapter(
              child: const ClearanceListWidget(),
            ),
            SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeDefault)),


            SliverToBoxAdapter(
              child: Consumer<BannerController>(builder: (context, footerBannerProvider, child){
                return footerBannerProvider.footerBannerList != null && footerBannerProvider.footerBannerList!.isNotEmpty?
                Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                    child: SingleBannersWidget( bannerModel : footerBannerProvider.footerBannerList?[0])):
                const SizedBox();
              }),
            ),
            SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeDefault)),


            SliverToBoxAdapter(
              child: const FeaturedProductWidget(),
            ),
            SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeDefault)),

            if(!singleVendor)
            SliverToBoxAdapter(
              child: Consumer<ShopController>(
                builder: (context, shopProvider, child) {
                  final bool isLoading = shopProvider.allSellerModel == null &&
                      shopProvider.topSellerModel == null;
                  if (!isLoading && shopProvider.homeSellers.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                    color: Theme.of(context).cardColor,
                    child: Column(
                      children: [
                        TitleRowWidget(
                          title: getTranslated('factories_and_stores', context),
                          onTap: () => RouterHelper.getAllTopSellerRoute(
                            action: RouteAction.push,
                            title: 'all_stores',
                          ),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Padding(
                          padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                          child: SizedBox(
                            height: ResponsiveHelper.isTab(context) ? 210 : 196,
                            child: const TopSellerWidget(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            if(!singleVendor)
            SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeDefault)),

            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                child: RecommendedProductWidget()
              ),
            ),


            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                child: LatestProductListWidget()
              ),
            ),


            if(configModel!.brandSetting == "1")
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const BrandListWidget(isHomePage: true),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                ],
              )
            ),

            const HomeCategoryProductWidget(isHomePage: true),

            SliverToBoxAdapter(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if((Provider.of<BannerController>(context, listen: false).footerBannerList?.length ?? 0) > 1)
                const SizedBox(height: Dimensions.paddingSizeDefault),

                const FooterBannerSliderWidget(),
              ]),
            ),



            SliverPersistentHeader(pinned: true, delegate: SliverDelegate(
              height: 50,
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(color: Theme.of(context).canvasColor, child: const ProductPopupFilterWidget()),
              ),
            )),

            HomeProductListWidget(scrollController: _scrollController),


          ],
        ),
        ),
      ),
      // ),
    );
  }
}

class SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  double height;
  SliverDelegate({required this.child, this.height = 50});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(SliverDelegate oldDelegate) {
    return oldDelegate.maxExtent != height || oldDelegate.minExtent != height || child != oldDelegate.child;
  }
}


class SliverSearchDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  double height;
  SliverSearchDelegate({required this.child, this.height = 70});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant SliverSearchDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}