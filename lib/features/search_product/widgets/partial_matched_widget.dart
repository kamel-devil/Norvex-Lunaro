import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_image_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/pharmacy_product_parts.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/domain/models/product_model.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/glass/glass_widgets.dart';
import 'package:kk_thotix_norvex_lunaro/features/search_product/controllers/search_product_controller.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:kk_thotix_norvex_lunaro/utill/images.dart';
import 'package:provider/provider.dart';
import 'package:substring_highlight/substring_highlight.dart';

/// Search field with a live product list under it, like the web store.
///
/// The server (Elasticsearch) decides what matches, including misspellings and
/// the other language, so its results are shown as they are and never filtered
/// again against the typed text.
class SearchSuggestion extends StatefulWidget {
  final bool fromCompare;
  final int? id;

  const SearchSuggestion({super.key, this.fromCompare = false, this.id});
  @override
  State<SearchSuggestion> createState() => _SearchSuggestionState();
}

class _SearchSuggestionState extends State<SearchSuggestion>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    Future.delayed((const Duration(milliseconds: 500))).then((_) {
      if (mounted) {
        Provider.of<SearchProductController>(context, listen: false)
            .searchFocusNode
            .requestFocus();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      // Clear search state when app resumes to clean up after navigation
      Provider.of<SearchProductController>(context, listen: false)
          .cleanSearchProduct(notify: true);
    }
  }

  void _submit(SearchProductController searchProvider) {
    final String query = searchProvider.searchController.text.trim();
    if (query.isEmpty) {
      showCustomSnackBar(getTranslated('enter_somethings', context), context);
      return;
    }
    searchProvider.searchFocusNode.unfocus();
    searchProvider.saveSearchAddress(query);
    searchProvider.searchProduct(query: query, offset: 1);
  }

  void _openProduct(
      SearchProductController searchProvider, SuggestionOptionData option) {
    searchProvider.searchFocusNode.unfocus();
    searchProvider
        .saveSearchAddress(searchProvider.searchController.text.trim());
    RouterHelper.getProductDetailsRoute(
      action: RouteAction.push,
      productId: option.id,
      slug: option.slug,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
      child: Consumer<SearchProductController>(
          builder: (context, searchProvider, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _searchField(searchProvider),
            if (searchProvider.suggestionOptions.isNotEmpty) ...[
              const SizedBox(height: Dimensions.paddingSizeSmall),
              // The compare picker is a fixed sheet, so the list scrolls there.
              if (widget.fromCompare)
                ConstrainedBox(
                  constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * .45),
                  child: SingleChildScrollView(
                      child: _suggestionList(searchProvider)),
                )
              else
                _suggestionList(searchProvider),
            ],
          ],
        );
      }),
    );
  }

  Widget _searchField(SearchProductController searchProvider) {
    final TextEditingController controller = searchProvider.searchController;
    final OutlineInputBorder border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
        borderSide: BorderSide(color: Colors.grey[300]!));

    return SizedBox(
      height: 48,
      child: Hero(
        tag: 'search',
        child: Material(
          child: TextFormField(
            controller: controller,
            focusNode: searchProvider.searchFocusNode,
            textInputAction: TextInputAction.search,
            onChanged: searchProvider.onSuggestionQueryChanged,
            onFieldSubmitted: (_) => _submit(searchProvider),
            style: textMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeSmall),
              border: border,
              focusedBorder: border,
              enabledBorder: border,
              hintText: getTranslated('search_product', context),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (value.text.isNotEmpty)
                      InkWell(
                          onTap: () =>
                              searchProvider.cleanSearchProduct(notify: true),
                          child: const Icon(Icons.clear, size: 20)),
                    InkWell(
                      onTap: () => _submit(searchProvider),
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Container(
                          width: 40,
                          height: 40,
                          padding:
                              const EdgeInsets.all(Dimensions.paddingSizeSmall),
                          decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: BorderRadius.circular(
                                  Dimensions.paddingSizeSmall)),
                          child:
                              Image.asset(Images.search, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _suggestionList(SearchProductController searchProvider) {
    final List<SuggestionOptionData> options = searchProvider.suggestionOptions;
    final Color? textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return GlassContainer(
      blur: false,
      radius: 18,
      padding: const EdgeInsets.all(10),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
              child: Row(children: [
                Icon(Icons.search_rounded,
                    size: 18, color: Theme.of(context).hintColor),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(getTranslated('products', context) ?? '',
                        style: textMedium.copyWith(
                            color: Theme.of(context).hintColor))),
                Container(
                  constraints: const BoxConstraints(minWidth: 28),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: AppPalette.tint(context),
                      borderRadius: BorderRadius.circular(14)),
                  child: Text('${options.first.total}',
                      textAlign: TextAlign.center,
                      style: textBold.copyWith(
                          color: textColor,
                          fontSize: Dimensions.fontSizeSmall)),
                ),
              ]),
            ),
            for (int index = 0; index < options.length; index++) ...[
              if (index > 0)
                Divider(height: 1, color: AppPalette.glassBorder(context)),
              _suggestionRow(searchProvider, options[index]),
            ],
            const SizedBox(height: 8),
            // The compare picker has no results list to show them in.
            if (!widget.fromCompare)
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _submit(searchProvider),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 46),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    gradient: AppPalette.brandGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            '${getTranslated('view_all_results_for', context) ?? ''} “${searchProvider.searchController.text.trim()}”',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textBold.copyWith(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 18, color: Colors.white),
                      ]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _suggestionRow(
      SearchProductController searchProvider, SuggestionOptionData option) {
    final Product product = option.product;
    final Color? textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return InkWell(
      onTap: () => _openProduct(searchProvider, option),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: CustomImageWidget(
                image: '${product.thumbnailFullUrl?.path}',
                fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SubstringHighlight(
                  text: option.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  term: searchProvider.searchController.text.trim(),
                  textStyle: textMedium.copyWith(
                      color: textColor, fontSize: Dimensions.fontSizeDefault),
                  textStyleHighlight: textBold.copyWith(
                      color: AppPalette.brandInk(context),
                      fontSize: Dimensions.fontSizeDefault),
                ),
                const SizedBox(height: 4),
                Wrap(spacing: 8, children: [
                  Text(ProductPricing.finalPrice(context, product),
                      style: textBold.copyWith(
                          color: AppPalette.brandInk(context),
                          fontSize: Dimensions.fontSizeDefault)),
                  if (ProductPricing.hasDiscount(product))
                    Text(ProductPricing.originalPrice(context, product),
                        style: textRegular.copyWith(
                            color: Theme.of(context).hintColor,
                            decoration: TextDecoration.lineThrough,
                            fontSize: Dimensions.fontSizeSmall)),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
