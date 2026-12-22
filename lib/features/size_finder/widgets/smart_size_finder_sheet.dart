import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/controllers/size_finder_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/domain/models/size_finder_models.dart';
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ctrl = Provider.of<SizeFinderController>(context, listen: false);
      final isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
      await ctrl.syncProfileFromServerIfLoggedIn(isLoggedIn);
      _prefillFromSaved(ctrl);
      await ctrl.fetchProductSizeGuide(widget.productId);
      if (mounted && ctrl.currentGuide != null && ctrl.savedProfile == null) {
        final g = ctrl.currentGuide!.gender;
        setState(() {
          _gender = g == 'women' ? 'female' : (g == 'kids' ? 'kids' : 'male');
        });
      }
    });
  }

  void _prefillFromSaved(SizeFinderController ctrl) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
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
                              Text('اعرف مقاسك المناسب', style: textBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                              if (guide != null)
                                Text(
                                  '${guide.garmentTypeLabel} • ${guide.fitCutLabel} • ${guide.stretchLabel}',
                                  style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.hintColor),
                                ),
                            ],
                          ),
                        ),
                        SegmentedButton<bool>(
                          style: ButtonStyle(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          segments: const [
                            ButtonSegment<bool>(value: false, label: Text('سم', style: TextStyle(fontSize: 12))),
                            ButtonSegment<bool>(value: true, label: Text('إنش', style: TextStyle(fontSize: 12))),
                          ],
                          selected: {ctrl.useInches},
                          onSelectionChanged: (s) => ctrl.setUseInches(s.first),
                        ),
                      ],
                    ),
                  ),
                  TabBar(
                    controller: _tabController,
                    labelColor: theme.primaryColor,
                    indicatorColor: theme.primaryColor,
                    tabs: const [
                      Tab(text: 'حاسبة المقاس الذكي'),
                      Tab(text: 'جدول القياسات (CN / EU / INT)'),
                    ],
                  ),
                  Expanded(
                    child: ctrl.isGuideLoading
                        ? const Center(child: CircularProgressIndicator())
                        : (guide == null || !guide.hasSizeGuide)
                            ? const Center(child: Text('لا يوجد جدول مقاسات لهذا المنتج حالياً.'))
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
    final lenUnit = ctrl.useInches ? 'إنش' : 'سم';
    final wtUnit = ctrl.useInches ? 'رطل' : 'كجم';
    final rec = ctrl.currentRecommendation;

    return ListView(
      controller: scrollCtrl,
      padding: const EdgeInsets.all(16),
      children: [
        // Gender selector
        Row(
          children: [
            _choiceChip('رجالي', _gender == 'male', () => setState(() => _gender = 'male')),
            const SizedBox(width: 8),
            _choiceChip('حريمي', _gender == 'female', () => setState(() => _gender = 'female')),
            const SizedBox(width: 8),
            _choiceChip('أطفال', _gender == 'kids', () => setState(() => _gender = 'kids')),
          ],
        ),
        const SizedBox(height: 14),

        if (isFootwear) ...[
          _numField(_footCtrl, 'طول القدم بالمليمتر (mm)', 'مثلاً 265'),
        ] else ...[
          Row(
            children: [
              Expanded(child: _numField(_heightCtrl, 'الطول ($lenUnit)', ctrl.useInches ? '69' : '176')),
              const SizedBox(width: 10),
              Expanded(child: _numField(_weightCtrl, 'الوزن ($wtUnit)', ctrl.useInches ? '168' : '76')),
            ],
          ),
          const SizedBox(height: 12),
          Text('كيف تفضّل القَصّة؟', style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _choiceChip('ماسك', _fitPreference == 'tight', () => setState(() => _fitPreference = 'tight'))),
              const SizedBox(width: 6),
              Expanded(child: _choiceChip('مظبوط', _fitPreference == 'regular', () => setState(() => _fitPreference = 'regular'))),
              const SizedBox(width: 6),
              Expanded(child: _choiceChip('واسع مريح', _fitPreference == 'loose', () => setState(() => _fitPreference = 'loose'))),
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
                  Text(
                    'إدخال قياسات المازورة الدقيقة (صدر / وسط / أرداف — اختياري)',
                    style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.primaryColor),
                  ),
                ],
              ),
            ),
          ),
          if (_showExactFields) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _numField(_chestCtrl, 'الصدر ($lenUnit)', '98')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_waistCtrl, 'الوسط ($lenUnit)', '84')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _numField(_hipCtrl, 'الأرداف ($lenUnit)', '98')),
                const SizedBox(width: 8),
                Expanded(child: _numField(_shoulderCtrl, 'الكتف ($lenUnit)', '45')),
              ],
            ),
            const SizedBox(height: 8),
            _numField(_inseamCtrl, 'طول الساق الداخلي ($lenUnit)', '78'),
          ],
        ],

        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _saveProfile,
          onChanged: (v) => setState(() => _saveProfile = v ?? true),
          title: Text('احفظ مقاساتي للتسوق السريع بفلتر «متوفر بمقاسي»', style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
        ),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: ctrl.isRecommending ? null : () => _onCalculate(ctrl),
            icon: ctrl.isRecommending
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.auto_awesome_rounded),
            label: const Text('احسب مقاسي المناسب الآن'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),

        if (ctrl.errorMessage != null) ...[
          const SizedBox(height: 10),
          Text(ctrl.errorMessage!, style: textRegular.copyWith(color: Colors.red, fontSize: Dimensions.fontSizeSmall)),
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
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('المقاس المقترح لك', style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.hintColor)),
                          Row(
                            children: [
                              Text(
                                rec.recommendedSize!,
                                style: textBold.copyWith(fontSize: 26, color: theme.primaryColor),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'تطابق ${rec.confidence}%',
                                  style: textBold.copyWith(color: Colors.white, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (widget.onSelectSize != null)
                      ElevatedButton(
                        onPressed: () {
                          widget.onSelectSize!(rec.recommendedSize!);
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('اختيار المقاس'),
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
    final unit = imp ? 'إنش' : 'سم';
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
              const DataColumn(label: Text('المقاس')),
              const DataColumn(label: Text('CN')),
              const DataColumn(label: Text('EU')),
              const DataColumn(label: Text('US')),
              if (!isFootwear) ...[
                DataColumn(label: Text('الصدر ($unit)')),
                DataColumn(label: Text('الوسط ($unit)')),
                DataColumn(label: Text('الأرداف ($unit)')),
              ] else
                const DataColumn(label: Text('القدم (mm)')),
              const DataColumn(label: Text('التوفر')),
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
                    DataCell(Text(SizingUnitConverter.formatRange(row.chestMin, row.chestMax, useInches: imp))),
                    DataCell(Text(SizingUnitConverter.formatRange(row.waistMin, row.waistMax, useInches: imp))),
                    DataCell(Text(SizingUnitConverter.formatRange(row.hipMin, row.hipMax, useInches: imp))),
                  ] else
                    DataCell(Text(row.footLengthMm != null ? '${row.footLengthMm!.round()}' : '-')),
                  DataCell(Text(
                    row.inStock ? 'متوفر' : 'نفذت',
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
              Text('تقييم العملاء لمطابقة المقاس (${guide.communityFit.total})', style: textBold.copyWith(fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('أصغر ${guide.communityFit.runsSmallPct}%', style: textRegular.copyWith(fontSize: 12)),
                  Text('مظبوط ${guide.communityFit.trueToSizePct}%', style: textBold.copyWith(fontSize: 12, color: Colors.green)),
                  Text('أكبر ${guide.communityFit.runsLargePct}%', style: textRegular.copyWith(fontSize: 12)),
                ],
              ),
              if (Provider.of<AuthController>(context, listen: false).isLoggedIn()) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => ctrl.submitFitVote(widget.productId, -1),
                        child: const Text('أصغر', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => ctrl.submitFitVote(widget.productId, 0),
                        child: const Text('مظبوط', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => ctrl.submitFitVote(widget.productId, 1),
                        child: const Text('أكبر', style: TextStyle(fontSize: 12)),
                      ),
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
