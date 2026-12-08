import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/controllers/cart_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/screens/cart_screen.dart';
import 'package:kk_thotix_norvex_lunaro/features/dashboard/models/navigation_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/dashboard/widgets/dashboard_menu_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/controllers/flash_deal_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/restock/controllers/restock_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/search_product/controllers/search_product_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/wishlist/controllers/wishlist_controller.dart';
import 'package:kk_thotix_norvex_lunaro/helper/network_info.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/features/dashboard/widgets/app_exit_card_widget.dart';
import 'package:kk_thotix_norvex_lunaro/utill/images.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/screens/aster_theme_home_screen.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/screens/fashion_theme_home_screen.dart';
import 'package:kk_thotix_norvex_lunaro/features/home/screens/home_screens.dart';
import 'package:kk_thotix_norvex_lunaro/features/more/screens/more_screen_view.dart';
import 'package:kk_thotix_norvex_lunaro/features/order/screens/order_screen.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/screens/all_shop_screen.dart';
import 'package:kk_thotix_norvex_lunaro/common/glass/glass_widgets.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:provider/provider.dart';

import '../../category/screens/category_screen.dart';

class DashBoardScreen extends StatefulWidget {
  final int? pageIndex;
  const DashBoardScreen({super.key, required this.pageIndex});
  @override
  DashBoardScreenState createState() => DashBoardScreenState();
}

class DashBoardScreenState extends State<DashBoardScreen> {
  int _pageIndex = 0;
  late List<NavigationModel> _screens ;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  final PageStorageBucket bucket = PageStorageBucket();

  bool singleVendor = false;


  @override
  void initState() {
    super.initState();

    final SplashController splashController = Provider.of<SplashController>(context, listen: false);
    final AuthController authController = Provider.of<AuthController>(context, listen: false);
    final CartController cartController = Provider.of<CartController>(context, listen: false);

    Provider.of<FlashDealController>(context, listen: false).getFlashDealList(true, true);

    if (authController.isLoggedIn()) {
      cartController.mergeGuestCart().then((_) {
        if (mounted) cartController.getCartData(context, reload: false);
      });
      Provider.of<WishListController>(context, listen: false).getWishList();
      Provider.of<RestockController>(context, listen: false).getRestockProductList(1, getAll: true);
    } else {
      cartController.getCartData(context, reload: false);
    }

    singleVendor = splashController.configModel?.businessMode == "single";

    // Only fetch digital product author/publisher lists if digital products are enabled.
    if (splashController.configModel?.digitalProductSetting == '1') {
      Provider.of<SearchProductController>(context, listen: false).getAuthorList(null);
      Provider.of<SearchProductController>(context, listen: false).getPublishingHouseList(null);
    }

    // Defer non-critical footer/legal pages so Home APIs get full bandwidth first.
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      splashController.getBusinessPagesList('default');
      splashController.getBusinessPagesList('pages');
    });

    if (widget.pageIndex != null) {
      _pageIndex = widget.pageIndex!;
    }

    if (splashController.configModel!.activeTheme == "default") {
      HomePage.loadData(false);
    } else if (splashController.configModel!.activeTheme == "theme_aster") {
      AsterThemeHomeScreen.loadData(false);
    } else {
      FashionThemeHomePage.loadData(false);
    }

    _screens = [
      NavigationModel(
        name: 'home',
        icon: Images.homeImage,
        screen: (splashController.configModel!.activeTheme == "default")
            ? const HomePage()
            : (splashController.configModel!.activeTheme == "theme_aster")
                ? const AsterThemeHomeScreen()
                : const FashionThemeHomePage(),
      ),
      if (!singleVendor)
        NavigationModel(
          name: 'stores',
          icon: Images.storeIcon,
          screen: const AllTopSellerScreen(
            title: 'all_stores',
            showBackButton: false,
          ),
        ),
      NavigationModel(name: 'CATEGORY', icon: Images.category, screen: const CategoryScreen(showBackButton: false)),
      NavigationModel(name: 'cart', icon: Images.cartArrowDownImage, screen: const CartScreen(showBackButton: false, fromDashboard: true), showCartIcon: true),
      if (singleVendor)
        NavigationModel(name: 'orders', icon: Images.shoppingImage, screen: const OrderScreen(isBacButtonExist: false, fromDashboard: true)),
      NavigationModel(name: 'more', icon: Images.moreImage, screen: const MoreScreen()),
    ];
    if (_pageIndex < 0 || _pageIndex >= _screens.length) {
      debugPrint('Invalid pageIndex: $_pageIndex, screens length: ${_screens.length}');
      _pageIndex = 0;
    }

    NetworkInfo.checkConnectivity(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if(_pageIndex != 0) {
          _setPage(0);
          return;
        }else {
          await Future.delayed(const Duration(milliseconds: 150));
          if(context.mounted){
            if (!Navigator.of(context).canPop()) {
              showModalBottomSheet(backgroundColor: Colors.transparent,
                  context: Get.context!, builder: (_)=> const AppExitCard());
            }
          }
        }
        return;
      },
        child: Scaffold(
        key: _scaffoldKey,
        extendBody: true,

          body: PageStorage(
            bucket: bucket,
            child: IndexedStack(
              index: (_pageIndex >= 0 && _pageIndex < _screens.length) ? _pageIndex : 0,
              children: [
                for (int i = 0; i < _screens.length; i++)
                  TickerMode(
                    enabled: _pageIndex == i,
                    child: _screens[i].screen,
                  ),
              ],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: GlassContainer(
              height: 74,
              radius: 28,
              blur: false,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              color: AppPalette.isDark(context)
                  ? const Color(0xFA0E2328)
                  : Colors.white.withValues(alpha: .98),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _getBottomWidget(singleVendor),
              ),
            ),
          )));
  }


  void _setPage(int pageIndex) {
    setState(() {
      _pageIndex = pageIndex;
    });
  }

  List<Widget> _getBottomWidget(bool isSingleVendor) {
    List<Widget> list = [];
    for(int index = 0; index < _screens.length; index++) {
      list.add(Expanded(child: CustomMenuWidget(
        isSelected: _pageIndex == index,
        name: _screens[index].name,
        icon: _screens[index].icon,
        showCartCount: _screens[index].showCartIcon ?? false,
        onTap: () => _setPage(index))));
    }
    return list;
  }

}
