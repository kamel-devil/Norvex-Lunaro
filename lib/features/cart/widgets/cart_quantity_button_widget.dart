

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/controllers/cart_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/cart/domain/models/cart_model.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:provider/provider.dart';

class CartQuantityButton extends StatelessWidget {
  final CartModel? cartModel;
  final bool isIncrement;
  final int? quantity;
  final int index;
  final int? maxQty;
  final int? minimumOrderQuantity;
  final bool? digitalProduct;
  const CartQuantityButton({super.key, required this.isIncrement, required this.quantity, required this.index,
    required this.maxQty,required this.cartModel, this.minimumOrderQuantity, this.digitalProduct});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartController>(
        builder: (context, cartProvider,_) {
          return InkWell(
            onTap: () {
              if (!isIncrement && quantity! > minimumOrderQuantity!) {
                cartProvider.updateCartProductQuantity(cartModel!.id, cartModel!.quantity!-1, context, false, index);
              } else if ((isIncrement && quantity! < maxQty!) || (isIncrement && digitalProduct!)) {
                cartProvider.updateCartProductQuantity(cartModel!.id, cartModel!.quantity!+1, context, true, index);
              }else if(isIncrement && quantity! == maxQty!){
                showCustomSnackBar(getTranslated('out_of_stock', context), context);
              }else{
                cartProvider.removeFromCartAPI(cartModel!.id, index);
              }
            },
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isIncrement ? null : Theme.of(context).cardColor,
                gradient: isIncrement ? AppPalette.brandGradient : null,
                borderRadius: BorderRadius.circular(11),
              ),
              child: (!isIncrement && quantity! == minimumOrderQuantity!) ?
              const Icon(CupertinoIcons.delete, color: AppPalette.error, size: 16) :
              Icon(
                isIncrement ? CupertinoIcons.add : CupertinoIcons.minus,
                color: isIncrement ? Colors.white : Theme.of(context).primaryColor, size: 16, fontWeight: FontWeight.w900
              ),
            ),

          );
        }
    );
  }
}