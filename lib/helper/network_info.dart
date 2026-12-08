import 'dart:async';


import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:provider/provider.dart';

class NetworkInfo {
  final Connectivity connectivity;
  NetworkInfo(this.connectivity);


  Future<bool> get isConnected async {
    List<ConnectivityResult> result = await connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.wifi)  || result.contains(ConnectivityResult.mobile);
  }


  static StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  static void checkConnectivity(BuildContext context) {
    if (_connectivitySub != null) return;
    _connectivitySub = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      final ctx = Get.context;
      if (ctx == null) return;
      final splash = Provider.of<SplashController>(ctx, listen: false);
      if (splash.firstTimeConnectionCheck) {
        splash.setFirstTimeConnectionCheck(false);
      } else {
        final bool isConnected = result.contains(ConnectivityResult.wifi) ||
            result.contains(ConnectivityResult.mobile) ||
            result.contains(ConnectivityResult.ethernet);
        showConnectionToast(
          connected: isConnected,
          onRetry: () async {
            final List<ConnectivityResult> now = await Connectivity().checkConnectivity();
            final bool back = now.contains(ConnectivityResult.wifi) ||
                now.contains(ConnectivityResult.mobile) ||
                now.contains(ConnectivityResult.ethernet);
            if (back) showConnectionToast(connected: true);
          },
        );
      }
    });
  }
}
