import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:provider/provider.dart';

class PriceConverter {
  static String convertPrice(BuildContext context, double? price, {double? discount, String? discountType}) {
    if(discount != null && discountType != null){
      if(discountType == 'amount' || discountType == 'flat') {
        price = price! - discount;
      }else if(discountType == 'percent' || discountType == 'percentage') {
        price = price! - ((discount / 100) * price);
      }
    }
    bool singleCurrency = Provider.of<SplashController>(context, listen: false).configModel!.currencyModel == 'single_currency';
    bool inRight = Provider.of<SplashController>(context, listen: false).configModel!.currencySymbolPosition == 'right';

    // return '${inRight ? '' : Provider.of<SplashController>(context, listen: false).myCurrency!.symbol}'
    //     '${(singleCurrency? price : price! * Provider.of<SplashController>(context, listen: false).myCurrency!.exchangeRate!
    //     * (1/Provider.of<SplashController>(context, listen: false).usdCurrency!.exchangeRate!))!.toStringAsFixed(Provider.of<SplashController>(context,listen: false).configModel!.decimalPointSettings??1).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}'
    //     '${inRight ? Provider.of<SplashController>(context, listen: false).myCurrency!.symbol : ''}';

    try{
      final double amount = (singleCurrency? price : price! * Provider.of<SplashController>(context, listen: false).myCurrency!.exchangeRate!
          * (1/Provider.of<SplashController>(context, listen: false).usdCurrency!.exchangeRate!))!;
      return _withSymbol(context, _formatNumber(context, amount), inRight);
    }catch(e) {
      return price.toString();
      // print(e.toString());
    }

  }

  static double? convertWithDiscount(BuildContext context, double? price, double? discount, String? discountType) {
    if(discountType == 'amount' || discountType == 'flat') {
      price = price! - discount!;
    }else if(discountType == 'percent' || discountType == 'percentage') {
      price = price! - ((discount! / 100) * price);
    }
    return price;
  }

  static double calculation(double amount, double discount, String type, int quantity) {
    double calculatedAmount = 0;
    if(type == 'amount' || type == 'flat') {
      calculatedAmount = discount * quantity;
    }else if(type == 'percent' || type == 'percentage') {
      calculatedAmount = (discount / 100) * (amount * quantity);
    }
    return calculatedAmount;
  }

  static String percentageCalculation(BuildContext context, double? price, double? discount, String? discountType) {
    return '-${(discountType == 'percent' || discountType == 'percentage') ? '${discount?.toStringAsFixed(Provider.of<SplashController>(context,listen: false).configModel!.decimalPointSettings??1)} %'
      : convertPrice(context, discount)}';
  }

  static String getUnitCurrency (BuildContext context, double? price) {
    bool singleCurrency = Provider.of<SplashController>(context, listen: false).configModel!.currencyModel == 'single_currency';
    bool inRight = Provider.of<SplashController>(context, listen: false).configModel!.currencySymbolPosition == 'right';

    return _withSymbol(context, _formatNumber(context, (singleCurrency? price : price!)!), inRight);
  }

  static String _formatNumber(BuildContext context, double amount) {
    return amount
        .toStringAsFixed(Provider.of<SplashController>(context, listen: false).configModel!.decimalPointSettings ?? 1)
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }

  /// The currency symbol alone, localized the same way as prices.
  static String currencySymbol(BuildContext context) {
    final currency = Provider.of<SplashController>(context, listen: false).myCurrency;
    if (currency?.code?.toUpperCase() == 'EGP' || currency?.symbol == 'LE') {
      return Localizations.maybeLocaleOf(context)?.languageCode == 'ar' ? 'ج.م' : 'LE';
    }
    return currency?.symbol ?? '';
  }

  /// Egyptian pound shows as "LE 100" in English and "100 ج.م" in Arabic;
  /// every other currency uses the symbol and side configured on the server.
  static String _withSymbol(BuildContext context, String number, bool inRight) {
    final currency = Provider.of<SplashController>(context, listen: false).myCurrency;
    final bool isEgp = currency?.code?.toUpperCase() == 'EGP' || currency?.symbol == 'LE';
    if (isEgp) {
      final bool arabic = Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
      return arabic ? '$number ج.م' : 'LE $number';
    }
    final String symbol = currency?.symbol ?? '';
    return inRight ? '$number$symbol' : '$symbol$number';
  }

  static String convertPriceWithoutSymbol(BuildContext context, double? price, {double? discount, String? discountType}) {
    if(discount != null && discountType != null){
      if(discountType == 'amount' || discountType == 'flat') {
        price = price! - discount;
      }else if(discountType == 'percent' || discountType == 'percentage') {
        price = price! - ((discount / 100) * price);
      }
    }
    final splashProvider = Provider.of<SplashController>(context, listen: false);
    bool singleCurrency = splashProvider.configModel!.currencyModel == 'single_currency';

    return (singleCurrency? price : price!
        * splashProvider.myCurrency!.exchangeRate!
        * (1 / splashProvider.usdCurrency!.exchangeRate!))!.toStringAsFixed(splashProvider.configModel!.decimalPointSettings!);
  }

  static String longToShortPrice(double amount, {bool withDecimalPoint = true}){
    int decimalPoint = withDecimalPoint ? 2 : 0;

    if (amount.abs() >= 1e12) {
      return '${(amount / 1e12).toStringAsFixed(decimalPoint)}T';
    } else if (amount.abs() >= 1e9) {
      return '${(amount / 1e9).toStringAsFixed(decimalPoint)}B';
    } else if (amount.abs() >= 1e6) {
      return '${(amount / 1e6).toStringAsFixed(decimalPoint)}M';
    }  else if (amount.abs() >= 1e3) {
      return '${(amount / 1e3).toStringAsFixed(decimalPoint)}K';
    } else {
      return amount.toStringAsFixed(decimalPoint);
    }
  }


}