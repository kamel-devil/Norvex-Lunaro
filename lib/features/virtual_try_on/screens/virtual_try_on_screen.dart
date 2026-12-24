import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_app_bar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_image_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/product_details/domain/models/product_details_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/product_details/widgets/cart_bottom_sheet_widget.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/controllers/size_finder_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/virtual_try_on/controllers/vton_controller.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/utill/custom_themes.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class VirtualTryOnScreen extends StatefulWidget {
  final ProductDetailsModel product;
  final String? initialColorHex;
  final String? initialSizeLabel;

  const VirtualTryOnScreen({
    super.key,
    required this.product,
    this.initialColorHex,
    this.initialSizeLabel,
  });

  @override
  State<VirtualTryOnScreen> createState() => _VirtualTryOnScreenState();
}

class _VirtualTryOnScreenState extends State<VirtualTryOnScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedPhoto;
  String _fitPreference = 'regular';
  bool _savePhoto = false;
  double _sliderFraction = 0.5;
  bool _isSharing = false;
  String? _selectedColorHex;
  String? _selectedSizeLabel;
  VtonController? _vtonController;

  String _tr(String key, [Map<String, String>? vars]) {
    var out = getTranslated(key, context) ?? key;
    if (vars != null) {
      vars.forEach((k, v) => out = out.replaceAll('{$k}', v));
    }
    return out;
  }

  String _resolveError(String raw) {
    if (raw.startsWith('vton_') || raw.startsWith('sizing_')) {
      return _tr(raw);
    }
    return raw;
  }

  @override
  void initState() {
    super.initState();
    _selectedColorHex = widget.initialColorHex ??
        ((widget.product.colors?.isNotEmpty ?? false) ? widget.product.colors!.first.code : null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sizeCtrl = Provider.of<SizeFinderController>(context, listen: false);
      final authCtrl = Provider.of<AuthController>(context, listen: false);
      _vtonController = Provider.of<VtonController>(context, listen: false);
      setState(() {
        _selectedSizeLabel = widget.initialSizeLabel ?? sizeCtrl.currentRecommendation?.recommendedSize;
      });
      _vtonController!.resetSession(notify: false);
      _vtonController!.loadStatus(isGuest: !authCtrl.isLoggedIn());
    });
  }

  @override
  void dispose() {
    _vtonController?.cancelActiveWork();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1080,
        maxHeight: 1440,
        imageQuality: 88,
      );
      if (file != null && mounted) {
        setState(() => _pickedPhoto = file);
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      if (e.code == 'camera_access_denied' || e.code == 'photo_access_denied') {
        showCustomSnackBar(_tr('vton_err_camera_denied'), context);
        openAppSettings();
      } else {
        showCustomSnackBar(_tr('vton_err_capture_failed'), context);
      }
    } catch (_) {
      if (mounted) {
        showCustomSnackBar(_tr('vton_err_capture_failed'), context);
      }
    }
  }

  Future<void> _runGeneration(VtonController ctrl, {int? savedPhotoId}) async {
    if (savedPhotoId == null && _pickedPhoto == null) {
      showCustomSnackBar(_tr('vton_err_pick_photo_first'), context);
      return;
    }
    final authCtrl = Provider.of<AuthController>(context, listen: false);
    final isLoggedIn = authCtrl.isLoggedIn();
    await ctrl.startTryOn(
      productId: widget.product.id!,
      photo: savedPhotoId == null ? _pickedPhoto : null,
      savedPhotoId: savedPhotoId,
      colorHex: _selectedColorHex,
      sizeLabel: _selectedSizeLabel,
      fitPreference: _fitPreference,
      savePhoto: isLoggedIn && _savePhoto,
      isGuest: !isLoggedIn,
    );
  }

  Future<void> _shareResult(VtonController ctrl) async {
    setState(() => _isSharing = true);
    final File? file = await ctrl.prepareShareableResultFile();
    if (!mounted) return;
    setState(() => _isSharing = false);

    if (file == null) {
      showCustomSnackBar(_tr('vton_err_share_failed'), context);
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: _tr('vton_share_caption', {'product': widget.product.name ?? ''}),
      ),
    );
  }

  void _openFullScreenZoom(String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(_tr('vton_preview_zoom_title')),
          ),
          body: PhotoView(
            imageProvider: NetworkImage(imageUrl),
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 3,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();

    return Scaffold(
      appBar: CustomAppBar(title: _tr('vton_modal_title')),
      body: Consumer<VtonController>(
        builder: (context, ctrl, _) {
          final sess = ctrl.activeSession;
          final isBusy = ctrl.isSubmitting || ctrl.isPolling || (sess != null && sess.isPending);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Garment summary header
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.hintColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CustomImageWidget(
                        image: widget.product.thumbnailFullUrl?.path ?? '',
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.name ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            children: [
                              if (_selectedSizeLabel != null && _selectedSizeLabel!.isNotEmpty)
                                Chip(
                                  label: Text(
                                    _tr('vton_size_chip', {'size': _selectedSizeLabel!}),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                ),
                              if (ctrl.status != null)
                                Chip(
                                  label: Text(
                                    _tr('vton_quota_remaining', {
                                      'remaining': '${ctrl.status!.quota.remaining}',
                                      'limit': '${ctrl.status!.quota.limit}',
                                    }),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Privacy notice
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, color: theme.primaryColor, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _tr('vton_privacy_banner', {'hours': '${ctrl.status?.retentionHours ?? 24}'}),
                        style: textRegular.copyWith(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Processing State
              if (isBusy) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: theme.primaryColor.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 18),
                      Text(
                        _tr('vton_processing_title'),
                        textAlign: TextAlign.center,
                        style: textBold.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _tr('vton_processing_subtitle'),
                        textAlign: TextAlign.center,
                        style: textRegular.copyWith(fontSize: 12, color: theme.hintColor),
                      ),
                    ],
                  ),
                ),
              ] else if (sess != null && sess.isCompleted && sess.resultImageUrl != null) ...[
                // Interactive Before / After Slider
                _buildBeforeAfterCompare(
                  context,
                  beforeUrl: sess.inputImageUrl,
                  afterUrl: sess.resultImageUrl!,
                ),
                const SizedBox(height: 8),
                Text(
                  _tr('vton_slider_hint_mobile'),
                  textAlign: TextAlign.center,
                  style: textRegular.copyWith(fontSize: 12, color: theme.hintColor),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => CartBottomSheetWidget(product: widget.product),
                          );
                        },
                        icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                        label: Text(_tr('vton_add_to_cart_btn')),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isSharing ? null : () => _shareResult(ctrl),
                        icon: _isSharing
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.share_rounded, size: 18),
                        label: Text(_tr('vton_share_result_btn')),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => ctrl.resetSession(),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(_tr('vton_try_another_btn')),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () async {
                          final authCtrl = Provider.of<AuthController>(context, listen: false);
                          await ctrl.deleteActiveSession(
                            isGuest: !authCtrl.isLoggedIn(),
                          );
                          if (!context.mounted) return;
                          setState(() => _pickedPhoto = null);
                          showCustomSnackBar(_tr('vton_wipe_success'), context, isError: false);
                        },
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                        label: Text(_tr('vton_wipe_now_btn'), style: const TextStyle(color: Colors.red)),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Saved photo shortcut
                if (ctrl.status?.savedPhoto != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_tr('vton_saved_banner'), style: textBold.copyWith(fontSize: 13)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _runGeneration(ctrl, savedPhotoId: ctrl.status!.savedPhoto!.id),
                                child: Text(_tr('vton_use_saved_btn')),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () async {
                                final authCtrl = Provider.of<AuthController>(context, listen: false);
                                await ctrl.deleteSavedPhoto(
                                  isGuest: !authCtrl.isLoggedIn(),
                                );
                              },
                              child: Text(_tr('vton_delete_saved_btn'), style: const TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                // Camera & Gallery Pick Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_rounded),
                        label: Text(_tr('vton_mobile_camera_btn')),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(_tr('vton_upload_photo_btn')),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),

                if (_pickedPhoto != null) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 3 / 4,
                      child: Image.file(
                        File(_pickedPhoto!.path),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(_tr('vton_fit_pref_label'), style: textMedium.copyWith(fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Text(_tr('vton_fit_tight'), style: const TextStyle(fontSize: 11)),
                          selected: _fitPreference == 'tight',
                          onSelected: (_) => setState(() => _fitPreference = 'tight'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ChoiceChip(
                          label: Text(_tr('vton_fit_regular'), style: const TextStyle(fontSize: 11)),
                          selected: _fitPreference == 'regular',
                          onSelected: (_) => setState(() => _fitPreference = 'regular'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ChoiceChip(
                          label: Text(_tr('vton_fit_loose'), style: const TextStyle(fontSize: 11)),
                          selected: _fitPreference == 'loose',
                          onSelected: (_) => setState(() => _fitPreference = 'loose'),
                        ),
                      ),
                    ],
                  ),
                  if (isLoggedIn)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _savePhoto,
                      onChanged: (v) => setState(() => _savePhoto = v ?? false),
                      title: Text(
                        _tr('vton_save_photo_checkbox'),
                        style: textRegular.copyWith(fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _runGeneration(ctrl),
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: Text(_tr('vton_start_tryon_btn')),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ],

              if (ctrl.errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    _resolveError(ctrl.errorMessage!),
                    style: textRegular.copyWith(color: Colors.red.shade800, fontSize: 13),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildBeforeAfterCompare(
    BuildContext context, {
    required String? beforeUrl,
    required String afterUrl,
  }) {
    return GestureDetector(
      onTap: () => _openFullScreenZoom(afterUrl),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GestureDetector(
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    _sliderFraction = (_sliderFraction + (details.delta.dx / width)).clamp(0.05, 0.95);
                  });
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(afterUrl, fit: BoxFit.cover),
                    if (beforeUrl != null && beforeUrl.isNotEmpty)
                      ClipRect(
                        clipper: _HorizontalClipper(_sliderFraction),
                        child: Image.network(beforeUrl, fit: BoxFit.cover),
                      ),
                    if (beforeUrl != null && beforeUrl.isNotEmpty)
                      Positioned(
                        left: (width * _sliderFraction) - 1.5,
                        top: 0,
                        bottom: 0,
                        child: Container(width: 3, color: Colors.white),
                      ),
                    if (beforeUrl != null && beforeUrl.isNotEmpty)
                      Positioned(
                        left: (width * _sliderFraction) - 18,
                        top: (constraints.maxHeight / 2) - 18,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.compare_arrows_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: _overlayTag(_tr('vton_before_tag')),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: _overlayTag(_tr('vton_after_tag'), highlight: true),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _overlayTag(String text, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xD90F766E) : Colors.black54,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _HorizontalClipper extends CustomClipper<Rect> {
  final double fraction;
  _HorizontalClipper(this.fraction);

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(covariant _HorizontalClipper oldClipper) => oldClipper.fraction != fraction;
}
