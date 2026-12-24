import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_app_bar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_image_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/controllers/size_finder_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/domain/models/size_finder_models.dart';
import 'package:kk_thotix_norvex_lunaro/helper/price_converter.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';

class MyFitProductsScreen extends StatefulWidget {
  const MyFitProductsScreen({super.key});

  @override
  State<MyFitProductsScreen> createState() => _MyFitProductsScreenState();
}

class _MyFitProductsScreenState extends State<MyFitProductsScreen> {
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _footCtrl = TextEditingController();
  String _gender = 'male';
  String _fitPreference = 'regular';
  String _garmentType = '';

  static const Map<String, String> _garmentChipKeys = {
    '': 'sizing_all_apparel',
    'tops': 'sizing_type_tops',
    'bottoms': 'sizing_type_bottoms',
    'dresses': 'sizing_type_dresses',
    'outerwear': 'sizing_type_outerwear',
    'full_set': 'sizing_type_full_set',
    'footwear': 'sizing_type_footwear',
  };

  String _tr(String key, [Map<String, String>? vars]) {
    var out = getTranslated(key, context) ?? key;
    if (vars != null) {
      vars.forEach((k, v) => out = out.replaceAll('{$k}', v));
    }
    return out;
  }

  String _resolveError(String raw) {
    if (raw.startsWith('sizing_') || raw.startsWith('vton_')) {
      return _tr(raw);
    }
    return raw;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ctrl = Provider.of<SizeFinderController>(context, listen: false);
      final isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
      await ctrl.syncProfileFromServerIfLoggedIn(isLoggedIn);
      if (!mounted) return;
      final p = ctrl.savedProfile;
      if (p != null) {
        setState(() {
          _gender = p.gender;
          _fitPreference = p.fitPreference;
          _heightCtrl.text = p.heightCm != null ? p.heightCm!.round().toString() : '';
          _weightCtrl.text = p.weightKg != null ? p.weightKg!.round().toString() : '';
          _footCtrl.text = p.footLengthMm != null ? p.footLengthMm!.round().toString() : '';
        });
        if (p.hasMeasurements) {
          // Do NOT re-POST profile on auto-load right after fetching it from the server!
          await ctrl.loadMyFitProducts(
            profile: p,
            garmentType: _garmentType,
            isLoggedIn: isLoggedIn,
            syncServer: false,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _footCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(SizeFinderController ctrl, {bool syncServer = true}) async {
    final existing = ctrl.savedProfile;
    // Preserve any previously saved exact tape measurements (chest/waist/hip/shoulder/inseam/bodyShape/id)!
    final profile = (existing ?? const BodyProfileModel()).copyWith(
      gender: _gender,
      heightCm: double.tryParse(_heightCtrl.text.trim()) ?? existing?.heightCm,
      weightKg: double.tryParse(_weightCtrl.text.trim()) ?? existing?.weightKg,
      footLengthMm: double.tryParse(_footCtrl.text.trim()) ?? existing?.footLengthMm,
      fitPreference: _fitPreference,
    );
    if (!profile.hasMeasurements) {
      showCustomSnackBar(_tr('sizing_err_enter_measurements'), context);
      return;
    }
    final isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
    await ctrl.loadMyFitProducts(
      profile: profile,
      garmentType: _garmentType,
      isLoggedIn: isLoggedIn,
      syncServer: syncServer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: CustomAppBar(title: _tr('sizing_my_fit_title')),
      body: Consumer<SizeFinderController>(
        builder: (context, ctrl, _) {
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.straighten_rounded, color: theme.primaryColor, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _tr('sizing_my_fit_card_title'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textBold.copyWith(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ChoiceChip(
                          label: Text(_tr('sizing_men'), style: const TextStyle(fontSize: 12)),
                          selected: _gender == 'male',
                          onSelected: (_) => setState(() => _gender = 'male'),
                        ),
                        ChoiceChip(
                          label: Text(_tr('sizing_women'), style: const TextStyle(fontSize: 12)),
                          selected: _gender == 'female',
                          onSelected: (_) => setState(() => _gender = 'female'),
                        ),
                        ChoiceChip(
                          label: Text(_tr('sizing_kids'), style: const TextStyle(fontSize: 12)),
                          selected: _gender == 'kids',
                          onSelected: (_) => setState(() => _gender = 'kids'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Split into 2 comfortable rows so labels never clip on 360dp phones
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _heightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: '${_tr('sizing_height')} (${_tr('sizing_cm')})',
                              hintText: '176',
                              isDense: true,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _weightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: '${_tr('sizing_weight')} (${_tr('sizing_kg')})',
                              hintText: '76',
                              isDense: true,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _footCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: _tr('sizing_foot_mm'),
                        hintText: '265',
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: ctrl.isFiltering ? null : () => _search(ctrl, syncServer: true),
                        icon: const Icon(Icons.search_rounded, size: 18),
                        label: Text(_tr('sizing_my_fit_apply_btn')),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: _garmentChipKeys.entries.map((e) {
                    final sel = _garmentType == e.key;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterChip(
                        label: Text(_tr(e.value), style: TextStyle(fontSize: 12, color: sel ? Colors.white : null)),
                        selected: sel,
                        selectedColor: theme.primaryColor,
                        onSelected: (_) {
                          setState(() => _garmentType = e.key);
                          if (_heightCtrl.text.isNotEmpty || _weightCtrl.text.isNotEmpty || _footCtrl.text.isNotEmpty) {
                            // Filter chip tap only filters catalog — no need to POST/PUT profile!
                            _search(ctrl, syncServer: false);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: ctrl.isFiltering
                    ? const Center(child: CircularProgressIndicator())
                    : ctrl.myFitProducts.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                ctrl.errorMessage != null ? _resolveError(ctrl.errorMessage!) : _tr('sizing_my_fit_empty'),
                                textAlign: TextAlign.center,
                                style: textRegular.copyWith(color: theme.hintColor),
                              ),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(12),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.68,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: ctrl.myFitProducts.length,
                            itemBuilder: (_, index) {
                              final item = ctrl.myFitProducts[index];
                              final p = item.product;
                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => RouterHelper.getProductDetailsRoute(
                                  action: RouteAction.push,
                                  productId: p.id,
                                  slug: p.slug,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: theme.hintColor.withValues(alpha: 0.18)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          children: [
                                            ClipRRect(
                                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                                              child: CustomImageWidget(
                                                image: p.thumbnailFullUrl?.path ?? '',
                                                width: double.infinity,
                                                height: double.infinity,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            if (item.recommendedSize != null)
                                              PositionedDirectional(
                                                top: 8,
                                                end: 8,
                                                start: 8,
                                                child: Align(
                                                  alignment: AlignmentDirectional.topEnd,
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.green.shade700,
                                                      borderRadius: BorderRadius.circular(20),
                                                    ),
                                                    child: Text(
                                                      _tr('sizing_your_size_badge', {
                                                        'size': item.recommendedSize!,
                                                        'pct': '${item.confidence}',
                                                      }),
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: textBold.copyWith(color: Colors.white, fontSize: 10.5),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.name ?? '',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              PriceConverter.convertPrice(context, p.unitPrice),
                                              style: textBold.copyWith(
                                                color: theme.primaryColor,
                                                fontSize: Dimensions.fontSizeDefault,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}
