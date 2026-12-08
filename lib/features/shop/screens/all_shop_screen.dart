import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_app_bar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/paginated_list_view_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/controllers/shop_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/domain/models/seller_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/widgets/seller_card.dart';
import 'package:kk_thotix_norvex_lunaro/features/shop/widgets/seller_shimmer.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';

class AllTopSellerScreen extends StatefulWidget {
  final String title;
  final bool showBackButton;
  const AllTopSellerScreen({
    super.key,
    required this.title,
    this.showBackButton = true,
  });

  @override
  State<AllTopSellerScreen> createState() => _AllTopSellerScreenState();
}

class _AllTopSellerScreenState extends State<AllTopSellerScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final shopController = Provider.of<ShopController>(context, listen: false);
    final String initialType = widget.title == 'top_seller'
        ? 'top'
        : (widget.title == 'new_seller' ? 'new' : 'all');
    shopController.setSellerType(initialType, notify: false);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Seller> _prepareSellers(List<Seller> raw, String sellerType) {
    final List<Seller> ordered;
    if (sellerType == 'all') {
      final withProducts = <Seller>[];
      final withoutProducts = <Seller>[];
      for (final s in raw) {
        if ((s.productCount ?? 0) > 0) {
          withProducts.add(s);
        } else {
          withoutProducts.add(s);
        }
      }
      ordered = <Seller>[...withProducts, ...withoutProducts];
    } else {
      ordered = raw;
    }

    final String q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return ordered;

    return ordered.where((Seller s) {
      final String shopName = (s.shop?.name ?? '').toLowerCase();
      final String fName = (s.fName ?? '').toLowerCase();
      final String lName = (s.lName ?? '').toLowerCase();
      final String address = (s.shop?.address ?? '').toLowerCase();
      return shopName.contains(q) ||
          fName.contains(q) ||
          lName.contains(q) ||
          address.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ShopController>(
      builder: (context, shopController, _) {
        final String currentType = shopController.sellerType;
        final List<Seller>? rawSellers = shopController.filteredSellerModel?.sellers;
        final List<Seller> visibleSellers =
            rawSellers != null ? _prepareSellers(rawSellers, currentType) : const <Seller>[];

        return Scaffold(
          backgroundColor: Theme.of(context).canvasColor,
          appBar: CustomAppBar(
            title: getTranslated(shopController.sellerTypeTitle, context) ??
                getTranslated('factories_and_stores', context),
            isBackButtonExist: widget.showBackButton,
          ),
          body: Column(
            children: [
              // Search input
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeSmall,
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeExtraSmall,
                ),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppPalette.glassBorder(context),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    textInputAction: TextInputAction.search,
                    style: textRegular.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      hintText: getTranslated('search_stores', context) ??
                          'Search factories or stores...',
                      hintStyle: textRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: Theme.of(context).hintColor,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppPalette.brandInk(context),
                        size: 20,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Theme.of(context).hintColor,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),

              // Filter chips (All / Newest / Top) + count pill
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.paddingSizeDefault,
                  6,
                  Dimensions.paddingSizeDefault,
                  8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: getTranslated('all_seller', context) ??
                                  'All Stores',
                              selected: currentType == 'all',
                              onTap: () => shopController.setSellerType('all',
                                  notify: true),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: getTranslated('new_seller', context) ??
                                  'Newest Stores',
                              selected: currentType == 'new',
                              onTap: () => shopController.setSellerType('new',
                                  notify: true),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: getTranslated('top_seller', context) ??
                                  'Top Store',
                              selected: currentType == 'top',
                              onTap: () => shopController.setSellerType('top',
                                  notify: true),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (rawSellers != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppPalette.tint(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${visibleSellers.length}',
                          style: textBold.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: AppPalette.brandInk(context),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Stores list
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await shopController.getFilteredSellerList(
                      offset: 1,
                      type: shopController.sellerType,
                      isUpdate: true,
                    );
                  },
                  child: rawSellers == null
                      ? const Padding(
                          padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                          child: SellerShimmer(),
                        )
                      : visibleSellers.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.sizeOf(context).height * 0.45,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 72,
                                        height: 72,
                                        decoration: BoxDecoration(
                                          color: AppPalette.tint(context),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.storefront_outlined,
                                          size: 36,
                                          color: AppPalette.brandInk(context),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        getTranslated(
                                                'no_stores_found', context) ??
                                            'No stores found',
                                        style: textMedium.copyWith(
                                          fontSize: Dimensions.fontSizeLarge,
                                          color: Theme.of(context).hintColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : PaginatedListView(
                              scrollController: _scrollController,
                              onPaginate: (int? offset) async {
                                await shopController.getFilteredSellerList(
                                  offset: offset ?? 1,
                                  type: shopController.sellerType,
                                );
                              },
                              totalSize:
                                  shopController.filteredSellerModel?.totalSize,
                              offset:
                                  shopController.filteredSellerModel?.offset,
                              itemView: Expanded(
                                child: ListView.builder(
                                  controller: _scrollController,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.only(
                                    left: Dimensions.paddingSizeExtraSmall,
                                    right: Dimensions.paddingSizeExtraSmall,
                                    bottom: widget.showBackButton ? 24 : 112,
                                  ),
                                  itemCount: visibleSellers.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    return SellerCard(
                                      sellerModel: visibleSellers[index],
                                      isHomePage: false,
                                      index: index,
                                      length: visibleSellers.length,
                                    );
                                  },
                                ),
                              ),
                            ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppPalette.brandGradient : null,
          color: selected ? null : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : AppPalette.primary.withValues(alpha: .18),
          ),
        ),
        child: Text(
          label,
          style: (selected ? textBold : textMedium).copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: selected
                ? Colors.white
                : Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ),
    );
  }
}
