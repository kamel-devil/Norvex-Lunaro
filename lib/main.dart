import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kk_thotix_norvex_lunaro/data/local/cache_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/google_login_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/banner/controllers/banner_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/checkout/controllers/checkout_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/compare/controllers/compare_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/contact_us/controllers/contact_us_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/controllers/featured_deal_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/controllers/flash_deal_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/location/controllers/location_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/loyaltyPoint/controllers/loyalty_point_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/notification/controllers/notification_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/onboarding/controllers/onboarding_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/order/controllers/order_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/order_details/controllers/order_details_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/controllers/product_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/controllers/seller_product_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/product_details/controllers/product_details_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/profile/controllers/profile_contrroller.dart';
import 'package:kk_thotix_norvex_lunaro/features/refund/controllers/refund_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/reorder/controllers/re_order_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/restock/controllers/restock_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/prescription/controllers/prescription_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/controllers/size_finder_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/virtual_try_on/controllers/vton_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/review/controllers/review_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/shipping/controllers/shipping_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/support/controllers/support_ticket_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/wallet/controllers/wallet_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/wishlist/controllers/wishlist_controller.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/controllers/localization_controller.dart';
import 'package:kk_thotix_norvex_lunaro/push_notification/models/notification_body.dart';
import 'package:kk_thotix_norvex_lunaro/features/address/controllers/address_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/brand/controllers/brand_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/controllers/cart_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/category/controllers/category_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/chat/controllers/chat_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/coupon/controllers/coupon_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/search_product/controllers/search_product_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/controllers/shop_controller.dart';
import 'package:kk_thotix_norvex_lunaro/push_notification/notification_helper.dart';
import 'package:kk_thotix_norvex_lunaro/theme/controllers/theme_controller.dart';
import 'package:kk_thotix_norvex_lunaro/theme/dark_theme.dart';
import 'package:kk_thotix_norvex_lunaro/theme/light_theme.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:provider/provider.dart';
import 'di_container.dart' as di;
import 'firebase_options.dart';
import 'helper/custom_delegate.dart';
import 'localization/app_localization.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final database = AppDatabase();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Cap decoded image cache to avoid GC pauses and OOM on mid-range devices.
  PaintingBinding.instance.imageCache.maximumSize = 150;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 60 << 20;

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    if (kDebugMode) debugPrint('Firebase init error: $e');
  }

  try {
    await di.init();
  } catch (e) {
    if (kDebugMode) debugPrint('DI init error: $e');
  }

  NotificationBody? body;
  // Defer heavy background-engine / plugin setup until after the first frame
  // renders so cold start doesn't stall the UI thread or spawn a second
  // FlutterEngine during splash.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Future<void>.delayed(const Duration(milliseconds: 1200), () async {
      try {
        await FlutterDownloader.initialize(debug: kDebugMode, ignoreSsl: false);
      } catch (e) {
        if (kDebugMode) debugPrint('FlutterDownloader init error: $e');
      }
      try {
        await flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
        final RemoteMessage? remoteMessage =
            await FirebaseMessaging.instance.getInitialMessage();
        if (remoteMessage != null) {
          body = NotificationHelper.convertNotification(remoteMessage.data);
        }
        await NotificationHelper.initialize(flutterLocalNotificationsPlugin);
        FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);

        final FirebaseMessaging messaging = FirebaseMessaging.instance;
        await messaging.requestPermission(alert: true, badge: true, sound: true);
        final String? token = await messaging.getToken();
        if (kDebugMode && token != null) {
          debugPrint('FCM Token initialized (${token.length} chars)');
        }
      } catch (e) {
        if (kDebugMode) debugPrint('FCM / Notification init error: $e');
      }
    });
  });

  runApp(MultiProvider(providers: [
      ChangeNotifierProvider(create: (context) => di.sl<CategoryController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ShopController>()),
      ChangeNotifierProvider(create: (context) => di.sl<FlashDealController>()),
      ChangeNotifierProvider(create: (context) => di.sl<FeaturedDealController>()),
      ChangeNotifierProvider(create: (context) => di.sl<BrandController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ProductController>()),
      ChangeNotifierProvider(create: (context) => di.sl<BannerController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ProductDetailsController>()),
      ChangeNotifierProvider(create: (context) => di.sl<OnBoardingController>()),
      ChangeNotifierProvider(create: (context) => di.sl<AuthController>()),
      ChangeNotifierProvider(create: (context) => di.sl<SearchProductController>()),
      ChangeNotifierProvider(create: (context) => di.sl<CouponController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ChatController>()),
      ChangeNotifierProvider(create: (context) => di.sl<OrderController>()),
      ChangeNotifierProvider(create: (context) => di.sl<NotificationController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ProfileController>()),
      ChangeNotifierProvider(create: (context) => di.sl<WishListController>()),
      ChangeNotifierProvider(create: (context) => di.sl<SplashController>()),
      ChangeNotifierProvider(create: (context) => di.sl<CartController>()),
      ChangeNotifierProvider(create: (context) => di.sl<SupportTicketController>()),
      ChangeNotifierProvider(create: (context) => di.sl<LocalizationController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ThemeController>()),
      ChangeNotifierProvider(create: (context) => di.sl<GoogleSignInController>()),
      ChangeNotifierProvider(create: (context) => di.sl<AddressController>()),
      ChangeNotifierProvider(create: (context) => di.sl<WalletController>()),
      ChangeNotifierProvider(create: (context) => di.sl<CompareController>()),
      ChangeNotifierProvider(create: (context) => di.sl<CheckoutController>()),
      ChangeNotifierProvider(create: (context) => di.sl<LoyaltyPointController>()),
      ChangeNotifierProvider(create: (context) => di.sl<LocationController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ContactUsController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ShippingController>()),
      ChangeNotifierProvider(create: (context) => di.sl<OrderDetailsController>()),
      ChangeNotifierProvider(create: (context) => di.sl<RefundController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ReOrderController>()),
      ChangeNotifierProvider(create: (context) => di.sl<ReviewController>()),
      ChangeNotifierProvider(create: (context) => di.sl<SellerProductController>()),
      ChangeNotifierProvider(create: (context) => di.sl<RestockController>()),
      ChangeNotifierProvider(create: (context) => di.sl<PrescriptionController>()),
      ChangeNotifierProvider(create: (context) => di.sl<SizeFinderController>()),
      ChangeNotifierProvider(create: (context) => di.sl<VtonController>()),
    ],
    child: MyApp(body: body),
  ));
}

class MyApp extends StatelessWidget {
  final NotificationBody? body;
  const MyApp({super.key, required this.body});


  @override
  Widget build(BuildContext context) {
    List<Locale> locals = [];
    for (var language in AppConstants.languages) {
      locals.add(Locale(language.languageCode!, language.countryCode));
    }
    return Consumer<ThemeController>(
      builder: (context, themeController, _) {
        return MaterialApp.router(
          routerConfig: RouterHelper.goRoutes,
          title: AppConstants.appName,
        //   navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: themeController.darkTheme ? dark : light(
            primaryColor: themeController.selectedPrimaryColor,
            secondaryColor: themeController.selectedPrimaryColor,
          ),
          locale: Provider.of<LocalizationController>(context).locale,
          localizationsDelegates: [
            AppLocalization.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            FallbackLocalizationDelegate()
          ],
          builder:(context,child) {
            final bool isDark = themeController.darkTheme;
            final SystemUiOverlayStyle overlayStyle = isDark
                ? SystemUiOverlayStyle.light.copyWith(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.light,
                    statusBarBrightness: Brightness.dark,
                  )
                : SystemUiOverlayStyle.dark.copyWith(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.dark,
                    statusBarBrightness: Brightness.light,
                  );
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlayStyle,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
                child: SafeArea(top: false, child: child!),
              ),
            );
          },
          supportedLocales: locals,
          // home: SplashScreen(body: body,),
        );
      }
    );
  }
}

class Get {
  static BuildContext? get context => navigatorKey.currentContext;
  static NavigatorState? get navigator => navigatorKey.currentState;
}