import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/bouncy_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/no_internet_screen_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/glass/glass_widgets.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/domain/models/config_model.dart';
import 'package:kk_thotix_norvex_lunaro/helper/network_info.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/push_notification/models/notification_body.dart';
import 'package:kk_thotix_norvex_lunaro/theme/controllers/theme_controller.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';

import '../../../localization/controllers/localization_controller.dart';
import '../../../utill/images.dart';

class SplashScreen extends StatefulWidget {
  final NotificationBody? body;
  const SplashScreen({super.key, this.body});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  final GlobalKey<ScaffoldMessengerState> _globalKey = GlobalKey();
  // late StreamSubscription<ConnectivityResult> _onConnectivityChanged;

  @override
  void initState() {
    super.initState();

    // bool firstTime = true;
    // _onConnectivityChanged = Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
    //   if(!firstTime) {
    //     bool isNotConnected = result != ConnectivityResult.wifi && result != ConnectivityResult.mobile;
    //     isNotConnected ? const SizedBox() : ScaffoldMessenger.of(context).hideCurrentSnackBar();
    //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    //       backgroundColor: isNotConnected ? Colors.red : Colors.green,
    //       duration: Duration(seconds: isNotConnected ? 6000 : 3),
    //       content: Text(isNotConnected ? getTranslated('no_connection', context)! : getTranslated('connected', context)!,
    //         textAlign: TextAlign.center)));
    //     if(!isNotConnected) {
    //       _route();
    //     }
    //   }
    //   firstTime = false;
    // });

    _initializeAsync();
  }

  Future<void> _initializeAsync() async {
    _route();
  }

  @override
  void dispose() {
    super.dispose();
    // _onConnectivityChanged.cancel();
  }

  void _route() {
    NetworkInfo.checkConnectivity(context);
    Provider.of<SplashController>(context, listen: false).initConfig(context,
        (ConfigModel? configModel) {
      String? minimumVersion = "0";
      UserAppVersionControl? appVersion =
          Provider.of<SplashController>(Get.context!, listen: false)
              .configModel
              ?.userAppVersionControl;
      if (Platform.isAndroid) {
        minimumVersion = appVersion?.forAndroid?.version ?? '0';
      } else if (Platform.isIOS) {
        minimumVersion = appVersion?.forIos?.version ?? '0';
      }
      Provider.of<SplashController>(Get.context!, listen: false)
          .initSharedPrefData();
      // Timer(const Duration(seconds: 2), () {
      final config = Provider.of<SplashController>(Get.context!, listen: false)
          .configModel;

      Future.delayed(const Duration(milliseconds: 0)).then((_) async {
        if (compareVersions(minimumVersion!, AppConstants.appVersion) == 1) {
          RouterHelper.getUpdateRoute(action: RouteAction.pushReplacement);
        } else if (config?.maintenanceModeData?.maintenanceStatus == 1 &&
            config?.maintenanceModeData?.selectedMaintenanceSystem
                    ?.customerApp ==
                1 &&
            !Provider.of<SplashController>(Get.context!, listen: false)
                .isConfigCall) {
          RouterHelper.getMaintenanceRoute(action: RouteAction.pushReplacement);
        } else if (!Provider.of<LocalizationController>(Get.context!,
                listen: false)
            .isLanguageSelected()) {
          RouterHelper.getLanguageRoute(action: RouteAction.pushReplacement);
        } else if (Provider.of<AuthController>(Get.context!, listen: false)
            .isLoggedIn()) {
          Provider.of<AuthController>(Get.context!, listen: false)
              .updateToken(Get.context!);
          if (widget.body != null) {
            if (widget.body!.type == 'order') {
              RouterHelper.getOrderDetailsScreenRoute(
                action: RouteAction.pushReplacement,
                orderId: widget.body!.orderId!,
              );
            } else if (widget.body!.type == 'notification') {
              RouterHelper.getNotificationRoute(
                  action: RouteAction.pushReplacement);
            } else if (widget.body!.type == 'wallet') {
              RouterHelper.getWalletRoute(
                  action: RouteAction.pushReplacement, isBackButtonExist: true);
            } else if (widget.body!.type == 'chatting') {
              RouterHelper.getInboxScreenRoute(
                action: RouteAction.pushReplacement,
                isBackButtonExist: true,
                fromNotification: true,
                initIndex:
                    widget.body!.messageKey == 'message_from_delivery_man'
                        ? 0
                        : 1,
              );
            } else if (widget.body!.type == 'product_restock_update') {
              RouterHelper.getProductDetailsRoute(
                  action: RouteAction.pushReplacement,
                  productId: int.parse(widget.body!.productId!),
                  slug: widget.body!.slug,
                  isNotification: true);
            } else {
              RouterHelper.getNotificationRoute(
                  action: RouteAction.pushReplacement, fromNotification: true);
            }
          } else {
            // Navigator.of(Get.context!).pushReplacement(
            //   PageRouteBuilder(
            //     pageBuilder: (context, animation, secondaryAnimation) => const DashBoardScreen(),
            //     transitionDuration: Duration.zero, // Removes transition duration
            //     reverseTransitionDuration: Duration.zero, // Removes reverse transition
            //     transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
            //   ),
            // );

            RouterHelper.getDashboardRoute(action: RouteAction.pushReplacement);
          }
        } else if (Provider.of<SplashController>(Get.context!, listen: false)
            .showIntro()!) {
          RouterHelper.getOnboardingRoute(
            action: RouteAction.pushReplacement,
            indicatorColor:
                Provider.of<ThemeController>(Get.context!, listen: false)
                        .darkTheme
                    ? Theme.of(Get.context!).colorScheme.onTertiary
                    : Theme.of(Get.context!).hintColor,
            selectedIndicatorColor: Theme.of(Get.context!).primaryColor,
          );
        } else {
          if (Provider.of<AuthController>(Get.context!, listen: false)
                      .getGuestToken() !=
                  null &&
              Provider.of<AuthController>(Get.context!, listen: false)
                      .getGuestToken() !=
                  '1') {
            // Navigator.of(Get.context!).pushReplacement(
            //   PageRouteBuilder(
            //     pageBuilder: (context, animation, secondaryAnimation) => const DashBoardScreen(),
            //     transitionDuration: Duration.zero, // Removes transition duration
            //     reverseTransitionDuration: Duration.zero, // Removes reverse transition
            //     transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
            //   ),
            // );

            RouterHelper.getDashboardRoute(action: RouteAction.pushReplacement);
          } else {
            await Provider.of<AuthController>(Get.context!, listen: false)
                .getGuestIdUrl();
            RouterHelper.getDashboardRoute(action: RouteAction.pushReplacement);

            // Navigator.of(Get.context!).pushReplacement(
            //   PageRouteBuilder(
            //     pageBuilder: (context, animation, secondaryAnimation) => const DashBoardScreen(),
            //     transitionDuration: Duration.zero, // Removes transition duration
            //     reverseTransitionDuration: Duration.zero, // Removes reverse transition
            //     transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
            //   ),
            // );
          }
        }
      });
      //  });
    }, (ConfigModel? configModel) {
      String? minimumVersion = "0";
      UserAppVersionControl? appVersion =
          Provider.of<SplashController>(Get.context!, listen: false)
              .configModel
              ?.userAppVersionControl;
      if (Platform.isAndroid) {
        minimumVersion = appVersion?.forAndroid?.version ?? '0';
      } else if (Platform.isIOS) {
        minimumVersion = appVersion?.forIos?.version ?? '0';
      }
      Provider.of<SplashController>(Get.context!, listen: false)
          .initSharedPrefData();
      // Timer(const Duration(seconds: 1), () {
      final config = Provider.of<SplashController>(Get.context!, listen: false)
          .configModel;
      if (compareVersions(minimumVersion, AppConstants.appVersion) == 1) {
        RouterHelper.getUpdateRoute(action: RouteAction.pushReplacement);
      } else if (config?.maintenanceModeData?.maintenanceStatus == 1 &&
          config?.maintenanceModeData?.selectedMaintenanceSystem?.customerApp ==
              1 &&
          !config!.localMaintenanceMode!) {
        RouterHelper.getMaintenanceRoute(action: RouteAction.pushReplacement);
      } else if (!Provider.of<LocalizationController>(Get.context!,
              listen: false)
          .isLanguageSelected()) {
        RouterHelper.getLanguageRoute(action: RouteAction.pushReplacement);
      } else if (Provider.of<AuthController>(Get.context!, listen: false)
              .isLoggedIn() &&
          !configModel!.hasLocaldb!) {
        Provider.of<AuthController>(Get.context!, listen: false)
            .updateToken(Get.context!);
        if (widget.body != null) {
          if (widget.body!.type == 'order') {
            RouterHelper.getOrderDetailsScreenRoute(
              action: RouteAction.pushReplacement,
              orderId: widget.body!.orderId!,
            );
          } else if (widget.body!.type == 'notification') {
            RouterHelper.getNotificationRoute(
                action: RouteAction.pushReplacement);
          } else if (widget.body!.type == 'wallet') {
            RouterHelper.getWalletRoute(
                action: RouteAction.pushReplacement, isBackButtonExist: true);
          } else if (widget.body!.type == 'chatting') {
            RouterHelper.getInboxScreenRoute(
              action: RouteAction.push,
              isBackButtonExist: true,
              fromNotification: true,
              initIndex: widget.body!.messageKey == 'message_from_delivery_man'
                  ? 0
                  : 1,
            );
          } else if (widget.body!.type == 'product_restock_update') {
            RouterHelper.getProductDetailsRoute(
                action: RouteAction.push,
                productId: int.parse(widget.body!.productId!),
                slug: widget.body!.slug,
                isNotification: true);
          } else {
            RouterHelper.getNotificationRoute(
                action: RouteAction.pushReplacement, fromNotification: true);
          }
        } else {
          RouterHelper.getDashboardRoute(action: RouteAction.pushReplacement);
        }
      } else if (Provider.of<SplashController>(Get.context!, listen: false)
              .showIntro()! &&
          !configModel!.hasLocaldb!) {
        RouterHelper.getOnboardingRoute(
          action: RouteAction.pushReplacement,
          indicatorColor:
              Provider.of<ThemeController>(Get.context!, listen: false)
                      .darkTheme
                  ? Theme.of(Get.context!).colorScheme.onTertiary
                  : Theme.of(Get.context!).hintColor,
          selectedIndicatorColor: Theme.of(Get.context!).primaryColor,
        );
      } else if (!configModel!.hasLocaldb! ||
          (configModel.hasLocaldb! &&
              configModel.localMaintenanceMode! &&
              !(config?.maintenanceModeData?.maintenanceStatus == 1 &&
                  config?.maintenanceModeData?.selectedMaintenanceSystem
                          ?.customerApp ==
                      1))) {
        if (Provider.of<AuthController>(Get.context!, listen: false)
                    .getGuestToken() !=
                null &&
            Provider.of<AuthController>(Get.context!, listen: false)
                    .getGuestToken() !=
                '1') {
          RouterHelper.getDashboardRoute(action: RouteAction.pushReplacement);
        } else {
          Provider.of<AuthController>(Get.context!, listen: false)
              .getGuestIdUrl()
              .then((_) {
            RouterHelper.getDashboardRoute(
                action: RouteAction.pushNamedAndRemoveUntil);
          });
        }
      }
      // });
    }).then((bool isSuccess) {
      if (isSuccess) {}
    });
  }

  int compareVersions(String version1, String version2) {
    List<String> v1Components = version1.split('.');
    List<String> v2Components = version2.split('.');

    int maxLength = v1Components.length > v2Components.length
        ? v1Components.length
        : v2Components.length;

    for (int i = 0; i < maxLength; i++) {
      int v1Part =
          i < v1Components.length ? int.tryParse(v1Components[i]) ?? 0 : 0;
      int v2Part =
          i < v2Components.length ? int.tryParse(v2Components[i]) ?? 0 : 0;

      if (v1Part > v2Part) return 1;
      if (v1Part < v2Part) return -1;
    }

    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final Color ink = Theme.of(context).textTheme.bodyLarge!.color!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      key: _globalKey,
      body: Provider.of<SplashController>(context).hasConnection
          ? PharmacyBackground(
              animate: true,
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutBack,
                    builder: (context, v, child) => Opacity(
                      opacity: v.clamp(0, 1),
                      child: Transform.scale(scale: .6 + .4 * v, child: child),
                    ),
                    child: BouncyWidget(
                      duration: const Duration(milliseconds: 2400),
                      lift: 14,
                      ratio: 0.5,
                      pause: 0.25,
                      child: PulseGlow(
                        radius: 40,
                        child: GlassContainer(
                          width: 148,
                          height: 148,
                          radius: 40,
                          padding: const EdgeInsets.all(22),
                          child: Image.asset(Images.icon),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                  FadeSlideIn(
                    index: 3,
                    child: Text(AppConstants.appName,
                        style: textBold.copyWith(
                            fontSize: Dimensions.fontSizeOverLarge + 4,
                            color: ink,
                            letterSpacing: .3)),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  FadeSlideIn(
                    index: 5,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.storefront_rounded,
                          size: 16, color: AppPalette.brandInk(context)),
                      const SizedBox(width: 6),
                      Text(AppConstants.slogan,
                          style: textMedium.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: Theme.of(context).hintColor)),
                    ]),
                  ),
                  const SizedBox(height: 36),
                  FadeSlideIn(
                    index: 7,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: const SizedBox(
                        width: 120,
                        height: 5,
                        child: LinearProgressIndicator(
                          backgroundColor: Color(0x33176B52),
                          valueColor:
                              AlwaysStoppedAnimation(AppPalette.primary),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            )
          : const NoInternetOrDataScreenWidget(
              isNoInternet: true, child: SplashScreen()),
    );
  }
}
