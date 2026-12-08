import 'dart:async';
import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/order/domain/models/order_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/order/domain/services/order_service_interface.dart';
import 'package:kk_thotix_norvex_lunaro/helper/api_checker.dart';



class OrderController with ChangeNotifier {
  final OrderServiceInterface orderServiceInterface;
  OrderController({required this.orderServiceInterface});

  bool _isLoading = false;
  bool get isLoading => _isLoading;


  OrderModel? orderModel;
  OrderModel? deliveredOrderModel;
  Future<void> getOrderList(int offset, String status, {String? type}) async {
    if(offset == 1){
      orderModel = null;
    }
    ApiResponseModel apiResponse = await orderServiceInterface.getOrderList(offset, status, type: type);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      final OrderModel parsedOrderModelResponse = OrderModel.fromJson(apiResponse.response?.data);
      if(offset == 1){
        orderModel = parsedOrderModelResponse;
        if(type == 'reorder'){
          // A separate instance: orderModel is mutated by pagination below.
          deliveredOrderModel = OrderModel.fromJson(apiResponse.response?.data);
        }
      }else {
        orderModel!.orders!.addAll(parsedOrderModelResponse.orders!);
        orderModel!.offset = parsedOrderModelResponse.offset;
        orderModel!.totalSize = parsedOrderModelResponse.totalSize;
      }
    }else{
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  int _orderTypeIndex = 0;
  int get orderTypeIndex => _orderTypeIndex;

  String selectedType = 'ongoing';
  void setIndex(int index, {bool notify = true}) {
    _orderTypeIndex = index;
    if(notify) {
      notifyListeners();
    }
    if(_orderTypeIndex == 0){
      selectedType = 'ongoing';
      getOrderList(1, 'ongoing');
    }else if(_orderTypeIndex == 1){
      selectedType = 'delivered';
      getOrderList(1, 'delivered');
    }else if(_orderTypeIndex == 2){
      selectedType = 'canceled';
      getOrderList(1, 'canceled');
    }
    if(notify) {
      notifyListeners();
    }
  }


  Orders? trackingModel;
  Future<void> initTrackingInfo(String orderID) async {
      ApiResponseModel apiResponse = await orderServiceInterface.getTrackingInfo(orderID);
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        trackingModel = Orders.fromJson(apiResponse.response!.data);
      }
      notifyListeners();
  }


  Future<ApiResponseModel> cancelOrder(BuildContext context, int? orderId) async {
    _isLoading = true;
    ApiResponseModel apiResponse = await orderServiceInterface.cancelOrder(orderId);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _isLoading = false;

    } else {
      _isLoading = false;
      ApiChecker.checkApi( apiResponse);
    }
    notifyListeners();
    return apiResponse;
  }





  void resetOrderList({bool isUpdate = true}) {
    orderModel = null;
    deliveredOrderModel = null;;

    if(isUpdate){
      notifyListeners();
    }
  }

}
