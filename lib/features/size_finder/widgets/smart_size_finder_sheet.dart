import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/controllers/size_finder_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/domain/models/size_finder_models.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:provider/provider.dart';

class SmartSizeFinderSheet extends StatefulWidget {
  final int productId;
  final void Function(String sizeLabel)? onSelectSize;

  const SmartSizeFinderSheet({
    super.key,
    required this.productId,
    this.onSelectSize,
  });

  static Future<void> show(
    BuildContext context, {
    required int productId,
    void Function(String sizeLabel)? onSelectSize,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SmartSizeFinderSheet(
        productId: productId,
        onSelectSize: onSelectSize,
      ),
    );
  }

  @override
  State<SmartSizeFinderSheet> createState() => _SmartSizeFinderSheetState();
}

class _SmartSizeFinderSheetState extends State<SmartSizeFinderSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _chestCtrl = TextEditingController();
  final _waistCtrl = TextEditingController();
  final _hipCtrl = TextEditingController();
  final _shoulderCtrl = TextEditingController();
  final _inseamCtrl = TextEditingController();
  final _footCtrl = TextEditingController();

  String _gender = 'male';
  String _bodyShape = 'average';
  String _fitPreference = 'regular';
  bool _showExactFields = false;
  bool _saveProfile = true;
  bool _isVoting = false;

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
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ctrl = Provider.of<SizeFinderController>(context, listen: false);
      final isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
      await ctrl.syncProfileFromServerIfLoggedIn(isLoggedIn);
      if (!mounted) return;
      _prefillFromSaved(ctrl);
      await ctrl.fetchProductSizeGuide(widget.productId);
      if (!mounted) return;
      if (ctrl.currentGuide != null && ctrl.savedProfile == null) {
        final g = ctrl.currentGuide!.gender;
        setState(() {
          _gender = g == 'women' ? 'female' : (g == 'kids' ? 'kids' : 'male');
        });
      }
    });
  }

  void _prefillFromSaved(SizeFinderController ctrl) {
    if (!mounted) return;
    final p = ctrl.savedProfile;
    if (p == null) return;
    final imp = ctrl.useInches;
    setState(() {
      _gender = p.gender;
      _bodyShape = p.bodyShape;
      _fitPreference = p.fitPreference;
      _heightCtrl.text = p.heightCm != null ? (imp ? SizingUnitConverter.cmToInch(p.heightCm!) : p.heightCm!).toString() : '';
      _weightCtrl.text = p.weightKg != null ? (imp ? SizingUnitConverter.kgToLbs(p.weightKg!) : p.weightKg!).toString() : '';
      _chestCtrl.text = p.chestCm != null ? (imp ? SizingUnitConverter.cmToInch(p.chestCm!) : p.chestCm!).toString() : '';
      _waistCtrl.text = p.waistCm != null ? (imp ? SizingUnitConverter.cmToInch(p.waistCm!) : p.waistCm!).toString() : '';
      _hipCtrl.text = p.hipCm != null ? (imp ? SizingUnitConverter.cmToInch(p.hipCm!) : p.hipCm!).toString() : '';
      _shoulderCtrl.text = p.shoulderCm != null ? (imp ? SizingUnitConverter.cmToInch(p.shoulderCm!) : p.shoulderCm!).toString() : '';
      _inseamCtrl.text = p.inseamCm != null ? (imp ? SizingUnitConverter.cmToInch(p.inseamCm!) : p.inseamCm!).toString() : '';
      _footCtrl.text = p.footLengthMm != null ? p.footLengthMm!.round().toString() : '';
    });
  }

  /// Seamlessly converts all active text-field numeric values when toggling cm ↔ in
  /// so inputs never send invalid out-of-range measurements (prevents 422 & profile corruption).
  void _toggleUnits(SizeFinderController ctrl, bool targetInches) {
    if (ctrl.useInches == targetInches) return;

    void convertLength(TextEditingController c) {
      final v = double.tryParse(c.text.trim());
      if (v == null) return;
      final converted = targetInches ? SizingUnitConverter.cmToInch(v) : SizingUnitConverter.inchToCm(v);
      c.text = converted.toString();
    }

    for (final c in [_heightCtrl, _chestCtrl, _waistCtrl, _hipCtrl, _shoulderCtrl, _inseamCtrl]) {
      convertLength(c);
    }

    final wt = double.tryParse(_weightCtrl.text.trim());
    if (wt != null) {
      final converted = targetInches ? SizingUnitConverter.kgToLbs(wt) : SizingUnitConverter.lbsToKg(wt);
      _weightCtrl.text = converted.toString();
    }

    ctrl.setUseInches(targetInches);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _chestCtrl.dispose();
    _waistCtrl.dispose();
    _hipCtrl.dispose();
    _shoulderCtrl.dispose();
    _inseamCtrl.dispose();
    _footCtrl.dispose();
    super.dispose();
  }

  double? _parseLength(String raw, bool useInches) {
    final v = double.tryParse(raw.trim());
    if (v == null) return null;
    return useInches ? SizingUnitConverter.inchToCm(v) : v;
  }

  double? _parseWeight(String raw, bool useInches) {
    final v = double.tryParse(raw.trim());
    if (v == null) return null;
    return useInches ? SizingUnitConverter.lbsToKg(v) : v;
  }

  Future<void> _onCalculate(SizeFinderController ctrl) async {
    final imp = ctrl.useInches;
    final profile = BodyProfileModel(
      id: ctrl.savedProfile?.id,
      profileName: ctrl.savedProfile?.profileName ?? 'My Fit',
      gender: _gender,
      heightCm: _parseLength(_heightCtrl.text, imp),
      weightKg: _parseWeight(_weightCtrl.text, imp),
      chestCm: _parseLength(_chestCtrl.text, imp),
      waistCm: _parseLength(_waistCtrl.text, imp),
      hipCm: _parseLength(_hipCtrl.text, imp),
      shoulderCm: _parseLength(_shoulderCtrl.text, imp),
      inseamCm: _parseLength(_inseamCtrl.text, imp),
      footLengthMm: double.tryParse(_footCtrl.text.trim()),
      bodyShape: _bodyShape,
      fitPreference: _fitPreference,
    );
    final isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
    await ctrl.calculateRecommendation(
      productId: widget.productId,
      profile: profile,
      saveProfile: _saveProfile,
      isLoggedIn: isLoggedIn,
    );
  }

  Future<void> _submitVote(SizeFinderController ctrl, int rating) async {
    if (_isVoting) return;
    setState(() => _isVoting = true);
    final ok = await ctrl.submitFitVote(widget.productId, rating);
    if (!mounted) return;
    setState(() => _isVoting = false);
    showCustomSnackBar(
      ok ? _tr('sizing_vote_thanks') : _tr('vton_err_network'),
      context,
      isError: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) {
          return Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Consumer<SizeFinderController>(
              builder: (context, ctrl, _) {
                final guide = ctrl.currentGuide;
                final isFootwear = guide?.garmentType == 'footwear';

                return Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.hintColor.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          Icon(Icons.straighten_rounded, color: theme.primaryColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_tr('sizing_modal_title'), style: textBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                                if (guide != null)
                                  Text(
                                    '${guide.garmentTypeLabel} • ${guide.fitCutLabel} • ${guide.stretchLabel}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.hintColor),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          SegmentedButton<bool>(
                            style: const ButtonStyle(
                              visualDensity: VisualDensity.compact,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            segments: [
                              ButtonSegment<bool>(value: false, label: Text(_tr('sizing_cm'), style: const TextStyle(fontSize: 12))),
                              ButtonSegment<bool>(value: true, label: Text(_tr('sizing_in'), style: const TextStyle(fontSize: 12))),
                            ],
                            selected: {ctrl.useInches},
                            onSelectionChanged: (s) => _toggleUnits(ctrl, s.first),
                          ),
                        ],
                      ),
                    ),
                    TabBar(
                      controller: _tabController,
                      labelColor: theme.primaryColor,
                      indicatorColor: theme.primaryColor,
                      tabs: [
                        Tab(text: _tr('sizing_tab_calculator')),
                        Tab(text: _tr('sizing_tab_chart')),
                      ],
                    ),
                    Expanded(
                      child: ctrl.isGuideLoading
                          ? const Center(child: CircularProgressIndicator())
                          : (guide == null || !guide.hasSizeGuide)
                              ? Center(child: Text(_tr('sizing_no_guide')))
                              : TabBarView(
                                  controller: _tabController,
                                  children: [
                                    _buildCalculatorTab(context, ctrl, guide, isFootwear, scrollCtrl),
                                    _buildSizeChartTab(context, ctrl, guide, isFootwear),
                                  ],
                                ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildCalculatorTab(
    BuildContext context,
    SizeFinderController ctrl,
    ProductSizeGuideModel guide,
    bool isFootwear,
    ScrollController scrollCtrl,
  ) {
    final theme = Theme.of(context);
    final imp = ctrl.useInches;
    final lenUnit = imp ? _tr('sizing_in') : _tr('sizing_cm');
    final wtUnit = imp ? _tr('sizing_lb') : _tr('sizing_kg');
    final rec = ctrl.currentRecommendation;

    return ListView(
      controller: scrollCtrl,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Gender selector (Wrap avoids 360dp clipping)
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _choiceChip(_tr('sizing_men'), _gender == 'male', () => setState(() => _gender = 'male')),
            _choiceChip(_tr('sizing_women'), _gender == 'female', () => setState(() => _gender = 'female')),
            _choiceChip(_tr('sizing_kids'), _gender == 'kids', () => setState(() => _gender = 'kids')),
          ],
        ),
        const SizedBox(height: 14),

        if (isFootwear) ...[
          _numField(_footCtrl, _tr('sizing_foot_mm'), '${_tr('sizing_example_prefix')} 265'),
        ] else ...[
          Row(
            children: [
              Expanded(child: _numField(_heightCtrl, '${_tr('sizing_height')} ($lenUnit)', imp ? '69' : '176')),
              const SizedBox(width: 10),
              Expanded(child: _numField(_weightCtrl, '${_tr('sizing_weight')} ($wtUnit)', imp ? '168' : '76')),
            ],
          ),
          const SizedBox(height: 12),
          Text(_tr('sizing_fit_pref'), style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _choiceChip(_tr('sizing_pref_tight'), _fitPreference == 'tight', () => setState(() => _fitPreference = 'tight')),
              _choiceChip(_tr('sizing_pref_regular'), _fitPreference == 'regular', () => setState(() => _fitPreference = 'regular')),
              _choiceChip(_tr('sizing_pref_loose'), _fitPreference == 'loose', () => setState(() => _fitPreference = 'loose')),
            ],
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => setState(() => _showExactFields = !_showExactFields),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(_showExactFields ? Icons.expand_less : Icons.expand_more, color: theme.primaryColor, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _tr('sizing_exact_tape_toggle'),
                      style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.primaryColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showExactFields) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _numField(_chestCtrl, '${_tr('sizing_chest')} ($lenUnit)', imp ? '38.5' : '98')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_waistCtrl, '${_tr('sizing_waist')} ($lenUnit)', imp ? '33' : '84')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _numField(_hipCtrl, '${_tr('sizing_hip')} ($lenUnit)', imp ? '38.5' : '98')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_shoulderCtrl, '${_tr('sizing_shoulder')} ($lenUnit)', imp ? '17.7' : '45')),
              ],
            ),
            const SizedBox(height: 8),
            _numField(_inseamCtrl, '${_tr('sizing_inseam')} ($lenUnit)', imp ? '30.7' : '78'),
          ],
        ],

        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _saveProfile,
          onChanged: (v) => setState(() => _saveProfile = v ?? true),
          title: Text(_tr('sizing_save_profile'), style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
        ),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: ctrl.isRecommending ? null : () => _onCalculate(ctrl),
            icon: ctrl.isRecommending
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.auto_awesome_rounded),
            label: Text(_tr('sizing_calc_btn')),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),

        if (ctrl.errorMessage != null) ...[
          const SizedBox(height: 10),
          Text(_resolveError(ctrl.errorMessage!), style: textRegular.copyWith(color: Colors.red, fontSize: Dimensions.fontSizeSmall)),
        ],

        if (rec != null && rec.recommendedSize != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_tr('sizing_recommended_title'), style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.hintColor)),
                const SizedBox(height: 6),
                // Overflow-safe Wrap for size + match badge + Select button on 360dp phones
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          rec.recommendedSize!,
                          style: textBold.copyWith(fontSize: 24, color: theme.primaryColor),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _tr('sizing_match_pct', {'pct': '${rec.confidence}'}),
                            style: textBold.copyWith(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    if (widget.onSelectSize != null)
                      ElevatedButton(
                        onPressed: () {
                          widget.onSelectSize!(rec.recommendedSize!);
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(_tr('sizing_apply_btn')),
                      ),
                  ],
                ),
                if (rec.outOfStockWarning != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(rec.outOfStockWarning!, style: textRegular.copyWith(fontSize: 12)),
                  ),
                ],
                if (rec.zoneBreakdown.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: rec.zoneBreakdown.map((z) {
                      final color = z.status == 'ideal'
                          ? Colors.green
                          : (z.status == 'snug' || z.status == 'relaxed' ? Colors.blue : Colors.orange);
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: color.withValues(alpha: 0.45)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${z.label} (${z.score}%)', style: textBold.copyWith(fontSize: 12, color: color)),
                            Text(z.statusLabel, style: textRegular.copyWith(fontSize: 11, color: theme.hintColor)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSizeChartTab(
    BuildContext context,
    SizeFinderController ctrl,
    ProductSizeGuideModel guide,
    bool isFootwear,
  ) {
    final theme = Theme.of(context);
    final imp = ctrl.useInches;
    final unit = imp ? _tr('sizing_in') : _tr('sizing_cm');
    final recSize = ctrl.currentRecommendation?.recommendedSize;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (guide.fitNotes != null && guide.fitNotes!.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(guide.fitNotes!, style: textRegular.copyWith(fontSize: 12)),
          ),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStatePropertyAll(theme.primaryColor.withValues(alpha: 0.08)),
            columnSpacing: 16,
            columns: [
              DataColumn(label: Text(_tr('sizing_size_col'))),
              const DataColumn(label: Text('CN')),
              const DataColumn(label: Text('EU')),
              const DataColumn(label: Text('US')),
              if (!isFootwear) ...[
                DataColumn(label: Text('${_tr('sizing_chest')} ($unit)')),
                DataColumn(label: Text('${_tr('sizing_waist')} ($unit)')),
                DataColumn(label: Text('${_tr('sizing_hip')} ($unit)')),
              ] else
                DataColumn(label: Text(_tr('sizing_foot_mm'))),
              DataColumn(label: Text(_tr('sizing_status_col'))),
            ],
            rows: guide.measurements.map((row) {
              final isRec = recSize != null && row.sizeLabel == recSize;
              return DataRow(
                color: isRec ? WidgetStatePropertyAll(theme.primaryColor.withValues(alpha: 0.14)) : null,
                cells: [
                  DataCell(Text(row.sizeLabel, style: textBold)),
                  DataCell(Text(row.cnEquivalent ?? '-')),
                  DataCell(Text(row.euEquivalent ?? '-')),
                  DataCell(Text(row.usEquivalent ?? '-')),
                  if (!isFootwear) ...[
                    DataCell(Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(SizingUnitConverter.formatRange(row.chestMin, row.chestMax, useInches: imp)),
                    )),
                    DataCell(Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(SizingUnitConverter.formatRange(row.waistMin, row.waistMax, useInches: imp)),
                    )),
                    DataCell(Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(SizingUnitConverter.formatRange(row.hipMin, row.hipMax, useInches: imp)),
                    )),
                  ] else
                    DataCell(Text(row.footLengthMm != null ? '${row.footLengthMm!.round()}' : '-')),
                  DataCell(Text(
                    row.inStock ? _tr('sizing_in_stock') : _tr('sizing_out_of_stock'),
                    style: textBold.copyWith(fontSize: 12, color: row.inStock ? Colors.green : Colors.red),
                  )),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.hintColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_tr('sizing_community_title')} (${guide.communityFit.total})',
                style: textBold.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text('${_tr('sizing_vote_small')} ${guide.communityFit.runsSmallPct}%', style: textRegular.copyWith(fontSize: 12)),
                  Text('${_tr('sizing_vote_true')} ${guide.communityFit.trueToSizePct}%', style: textBold.copyWith(fontSize: 12, color: Colors.green)),
                  Text('${_tr('sizing_vote_large')} ${guide.communityFit.runsLargePct}%', style: textRegular.copyWith(fontSize: 12)),
                ],
              ),
              if (Provider.of<AuthController>(context, listen: false).isLoggedIn()) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton(
                      onPressed: _isVoting ? null : () => _submitVote(ctrl, -1),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                      child: Text(_tr('sizing_vote_small'), style: const TextStyle(fontSize: 12)),
                    ),
                    OutlinedButton(
                      onPressed: _isVoting ? null : () => _submitVote(ctrl, 0),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                      child: Text(_tr('sizing_vote_true'), style: const TextStyle(fontSize: 12)),
                    ),
                    OutlinedButton(
                      onPressed: _isVoting ? null : () => _submitVote(ctrl, 1),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                      child: Text(_tr('sizing_vote_large'), style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _choiceChip(String label, bool selected, VoidCallback onTap) {
    final theme = Theme.of(context);
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, color: selected ? Colors.white : null)),
      selected: selected,
      selectedColor: theme.primaryColor,
      onSelected: (_) => onTap(),
    );
  }

  Widget _numField(TextEditingController controller, String label, String hint) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
