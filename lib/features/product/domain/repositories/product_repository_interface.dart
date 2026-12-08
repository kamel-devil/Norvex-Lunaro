import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/enums/data_source_enum.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/enums/product_type.dart';
import 'package:kk_thotix_norvex_lunaro/interface/repo_interface.dart';

abstract class ProductRepositoryInterface extends RepositoryInterface {

  Future<dynamic> getFilteredProductList(BuildContext context, String offset, ProductType productType);

  Future<ApiResponseModel<T>> getProductModelByType<T>({required int offset, required ProductType productType, required DataSourceEnum source});

  Future<dynamic> getBrandOrCategoryProductList({required bool isBrand, required int id, int? parentCategoryId, String searchProduct = '', required int offset, int limit = 10});

  Future<dynamic> getRelatedProductList(String id);

  Future<dynamic> getLatestProductList(String offset);

  Future<ApiResponseModel<T>> getRecommendedProduct<T>({required DataSourceEnum source});

  Future<ApiResponseModel<T>> getMostDemandedProduct<T>({required DataSourceEnum source});

  Future<ApiResponseModel<T>> getFindWhatYouNeed<T>({required DataSourceEnum source});

  Future<dynamic> getJustForYouProductList({required int offset, int? limit});

  Future<ApiResponseModel<T>> getMostSearchingProductList<T>({required int offset, required DataSourceEnum source});

  Future<ApiResponseModel<T>> getHomeCategoryProductList<T>({required DataSourceEnum source});

  Future<ApiResponseModel<T>> getClearanceAllProductList<T>({required int offset, required DataSourceEnum source});

  Future<dynamic> getClearanceSearchProducts(String query, String? categoryIds, String? brandIds, String? authorIds, String? publishingIds, String? sort, String? priceMin, String? priceMax, int offset, String? productType, String? offerType);

}