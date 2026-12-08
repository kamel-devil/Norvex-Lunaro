import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/title_row_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/category/controllers/category_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/category/widgets/category_widget.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';

import 'category_shimmer_widget.dart';

class CategoryListWidget extends StatelessWidget {
  final bool isHomePage;
  const CategoryListWidget({super.key, required this.isHomePage});

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryController>(
      builder: (context, categoryProvider, child) {
        return Column(children: [

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraExtraSmall),
            child: TitleRowWidget(
              title: getTranslated('CATEGORY', context),
              onTap: () {
                if(categoryProvider.categoryList.isNotEmpty) {
                  RouterHelper.getCategoryScreenRoute(action: RouteAction.push);
                }
              },
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          categoryProvider.categoryList.isNotEmpty ?
          SizedBox( height: categoryTileSize(context) + 48,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              scrollDirection: Axis.horizontal,
              itemCount: categoryProvider.categoryList.length > 10 ? 10 : categoryProvider.categoryList.length,

              // shrinkWrap: true,

              itemBuilder: (BuildContext context, int index) {
                final category = categoryProvider.categoryList[index];
                return CategoryWidget(
                  category: category,
                  index: index,
                  length: categoryProvider.categoryList.length,
                  onTap: () {
                    RouterHelper.getBrandCategoryRoute(
                      action: RouteAction.push,
                      isBrand: false,
                      id: category.id,
                      name: category.name,
                      categoryModel: category,
                    );
                  },
                );
              },
            ),
          ) : const CategoryShimmerWidget(),
        ]);

      },
    );
  }
}
