import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/brand/domain/models/brand_model.dart';
import 'package:kk_thotix_norvex_lunaro/common/enums/data_source_enum.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/domain/models/banner_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/domain/services/banner_service_interface.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/domain/models/product_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/controllers/shop_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/brand/controllers/brand_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/category/controllers/category_controller.dart';
import 'package:kk_thotix_norvex_lunaro/helper/data_sync_helper.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';

class BannerController extends ChangeNotifier {
  final BannerServiceInterface? bannerServiceInterface;
  BannerController({required this.bannerServiceInterface});

  List<BannerModel>? _mainBannerList;
  List<BannerModel>? _footerBannerList;
  BannerModel? mainSectionBanner;
  BannerModel? sideBarBanner;
  Product? _product;
  int? _currentIndex;
  int? _footerBannerIndex;
  List<BannerModel>? get mainBannerList => _mainBannerList;
  List<BannerModel>? get footerBannerList => _footerBannerList;

  Product? get product => _product;
  int? get currentIndex => _currentIndex;
  int? get footerBannerIndex => _footerBannerIndex;

  BannerModel? promoBannerMiddleTop;
  BannerModel? promoBannerRight;
  BannerModel? promoBannerMiddleBottom;
  BannerModel? promoBannerLeft;
  BannerModel? promoBannerBottom;
  BannerModel? sideBarBannerBottom;
  BannerModel? topSideBarBannerBottom;

  Future<void> getBannerList() async {

    DataSyncHelper.fetchAndSyncData(
      fetchFromLocal: ()=> bannerServiceInterface!.getList(source: DataSourceEnum.local),
      fetchFromClient: ()=> bannerServiceInterface!.getList(source: DataSourceEnum.client),
      onResponse: (data, _){
        _mainBannerList = [];
        _footerBannerList = [];
        promoBannerMiddleTop = null;
        promoBannerRight = null;
        promoBannerMiddleBottom = null;
        promoBannerLeft = null;
        promoBannerBottom = null;
        sideBarBanner = null;
        sideBarBannerBottom = null;
        topSideBarBannerBottom = null;
        mainSectionBanner = null;

        data.forEach((bannerModel) {
          if(bannerModel['banner_type'] == 'Main Banner'){
            _mainBannerList!.add(BannerModel.fromJson(bannerModel));
          }
          else if(bannerModel['banner_type'] == 'Promo Banner Middle Top'){
            promoBannerMiddleTop = BannerModel.fromJson(bannerModel);
          }
          else if(bannerModel['banner_type'] == 'Promo Banner Right'){
            promoBannerRight = BannerModel.fromJson(bannerModel);
          }else if(bannerModel['banner_type'] == 'Promo Banner Middle Bottom'){
            promoBannerMiddleBottom = BannerModel.fromJson(bannerModel);
          }
          else if(bannerModel['banner_type'] == 'Promo Banner Bottom'){
            promoBannerBottom = BannerModel.fromJson(bannerModel);
          }
          else if(bannerModel['banner_type'] == 'Promo Banner Left'){
            promoBannerLeft = BannerModel.fromJson(bannerModel);
          }else if(bannerModel['banner_type'] == 'Sidebar Banner'){
            sideBarBanner = BannerModel.fromJson(bannerModel);
          }else if(bannerModel['banner_type'] == 'Top Side Banner'){
            topSideBarBannerBottom = BannerModel.fromJson(bannerModel);
          }else if(bannerModel['banner_type'] == 'Footer Banner'){
            _footerBannerList?.add(BannerModel.fromJson(bannerModel));
          }else if(bannerModel['banner_type'] == 'Main Section Banner'){
            mainSectionBanner = BannerModel.fromJson(bannerModel);
          }
        });

        _currentIndex = 0;

        notifyListeners();
      },
    );
  }

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void onChangeFooterBannerIndex(int index) {
    _footerBannerIndex = index;
    notifyListeners();
  }


  void clickBannerRedirect(BuildContext context, int? id, Product? product,  String? type, {String? url}) {

    if(type == 'custom' && url != null && url.isNotEmpty) {
      final Uri? parsed = Uri.tryParse(url.trim());
      if (parsed == null) return;
      final Uri? baseUri = Uri.tryParse(AppConstants.baseUrl);
      final String normalizedPath = parsed.path.toLowerCase().replaceAll(RegExp(r'/+$'), '');
      final bool isOwnHost = baseUri != null &&
          parsed.host.toLowerCase() == baseUri.host.toLowerCase();
      if (isOwnHost &&
          (normalizedPath == '/vendors' ||
              normalizedPath == '/sellers' ||
              normalizedPath == '/shops')) {
        RouterHelper.getAllTopSellerRoute(
          action: RouteAction.push,
          title: 'all_stores',
        );
        return;
      }
      if (parsed.scheme == 'https' || parsed.scheme == 'http') {
        launchUrl(parsed, mode: LaunchMode.externalApplication);
      }
    } else if(type == 'category') {
      final categories = Provider.of<CategoryController>(context, listen: false).categoryList;
      final cIndex = categories.indexWhere((element) => element.id == id);

      if (cIndex >= 0 && categories[cIndex].name != null) {
        RouterHelper.getBrandCategoryRoute(action: RouteAction.push, isBrand: false, id: id ?? 1, name: '${categories[cIndex].name}');
      }

    } else if(type == 'product') {
      if(product != null  && product.status == 1) {
        RouterHelper.getProductDetailsRoute(action: RouteAction.push, productId: product.id! , slug: product.slug!);
      }
    } else if(type == 'brand') {
      if(id == null) return;
      final brands = Provider.of<BrandController>(context, listen: false).brandList;
      final bIndex = brands.indexWhere((element) => element.id == id);
      // The brand may not be in the already loaded (paginated) list, so never rely on it
      final BrandModel? brand = bIndex >= 0 ? brands[bIndex] : null;
      RouterHelper.getBrandCategoryRoute(
        action: RouteAction.push,
        isBrand: true,
        id: id,
        name: brand?.name ?? '',
        image: brand?.imageFullUrl?.path,
      );

    } else if (type == 'shop') {
      final sellers = Provider.of<ShopController>(context, listen: false).allSellerModel?.sellers;
      if (sellers == null || sellers.isEmpty) return;
      final tIndex = sellers.indexWhere((element) => element.id == id);

      if (tIndex >= 0 && sellers[tIndex].shop?.name != null) {
        final shop = sellers[tIndex].shop;
        RouterHelper.getTopSellerRoute(
          action: RouteAction.push,
          sellerId: id,
          temporaryClose: shop?.temporaryClose,
          vacationStatus: shop?.vacationStatus,
          vacationEndDate: shop?.vacationEndDate,
          vacationStartDate: shop?.vacationStartDate,
          vacationDurationType: shop?.vacationDurationType,
          name: shop?.name,
          banner: shop?.bannerFullUrl?.path,
          image: shop?.imageFullUrl?.path,
        );
      }
    }
  }

}
