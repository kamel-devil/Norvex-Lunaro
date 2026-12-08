import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/restock/domain/services/restock_service_interface.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import '../domain/models/restock_product_model.dart';


class RestockController with ChangeNotifier {
  final RestockServiceInterface restockServiceInterface;
  RestockController({required this.restockServiceInterface});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isBottomSheetOpen = false;
  bool get isBottomSheetOpen => _isBottomSheetOpen;

  final bool _isDeleteLoading = false;
  bool get isDeleteLoading => _isDeleteLoading;

  RestockProductModel? restockProductModel;

  Future<ApiResponseModel> reorder({String? orderId}) async {
    _isLoading =true;
    ApiResponseModel apiResponse = await restockServiceInterface.reorder(orderId!);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      showCustomSnackBar(apiResponse.response?.data['message'], Get.context!, isError: false);
      RouterHelper.getCartScreenRoute(action: RouteAction.push);
    }
    notifyListeners();
    return apiResponse;
  }


  Future<void> getRestockProductList(int offset,{bool getAll = false}) async {
    _isLoading = true;
    ApiResponseModel apiResponse = await restockServiceInterface.getRestockProductList(offset.toString(), getAll);

    if (apiResponse.response != null  && apiResponse.response!.statusCode == 200) {
      final RestockProductModel parsedRestockProductModelResponse = RestockProductModel.fromJson(apiResponse.response?.data);
      _isLoading = false;
      if(offset == 1) {
        restockProductModel = RestockProductModel.fromJson(apiResponse.response?.data);
        if(getAll && restockProductModel!.data!.isNotEmpty) {
          subscribeTopic(restockProductModel?.data ?? []);
        }
      } else {
        restockProductModel!.data!.addAll(parsedRestockProductModelResponse.data!);
        restockProductModel!.offset = parsedRestockProductModelResponse.offset;
        restockProductModel!.totalSize = parsedRestockProductModelResponse.totalSize;
      }
    _isLoading = false;
    notifyListeners();
  }}


  void subscribeTopic (List<Data> data) async {
    for (Data item in data) {
      await  FirebaseMessaging.instance.subscribeToTopic(item.fcmTopic!);
    }
  }


  Future<void> deleteRestockProduct(String? id, String? type, int? index) async {
    _isLoading = true;
    ApiResponseModel apiResponse = await restockServiceInterface.deleteRestockProduct(type, id);

    if (apiResponse.response != null  && apiResponse.response!.statusCode == 200) {
      if(index != null){
        restockProductModel!.data!.removeAt(index);
        restockProductModel!.totalSize = (restockProductModel!.totalSize! - 1);
      } else if (type == 'all'){
        restockProductModel!.data = [];
        restockProductModel!.totalSize = 0;
      }
      _isLoading = false;
      notifyListeners();
    }}


  void emptyReStockData() {
    restockProductModel = null;
    notifyListeners();
  }


  void setBottomSheetOpen(bool value) {
    _isBottomSheetOpen = value;
    notifyListeners();
  }


}
