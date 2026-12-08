import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kk_thotix_norvex_lunaro/utill/images.dart';


class CustomImageWidget extends StatelessWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final String? placeholder;
  const CustomImageWidget({super.key, required this.image, this.height, this.width, this.fit = BoxFit.cover, this.placeholder = Images.placeholder});

  bool get _isEmptyOrNull {
    final String t = image.trim();
    return t.isEmpty || t == 'null' || !t.startsWith('http');
  }

  bool get _isSvg => image.trim().toLowerCase().split('?').first.endsWith('.svg');

  Widget _buildPlaceholder() => Image.asset(
        placeholder ?? Images.placeholder,
        height: height,
        width: width,
        fit: BoxFit.cover,
      );

  @override
  Widget build(BuildContext context) {
    if (_isEmptyOrNull) {
      return _buildPlaceholder();
    }
    if (_isSvg) {
      return _CachedNetworkSvg(
        url: image.trim(),
        width: width,
        height: height,
        fit: fit ?? BoxFit.contain,
        placeholder: _buildPlaceholder(),
      );
    }
    return CachedNetworkImage(
      placeholder: (context, url) => _buildPlaceholder(),
      imageUrl: image.trim(),
      fit: fit ?? BoxFit.cover,
      height: height,
      width: width,
      memCacheWidth: _memCacheWidth(context),
      fadeInDuration: const Duration(milliseconds: 180),
      fadeOutDuration: const Duration(milliseconds: 100),
      errorWidget: (c, o, s) => _buildPlaceholder(),
    );
  }

  /// Decodes the image at (roughly) the size it is drawn at instead of the full source resolution,
  /// so list thumbnails don't hold multi-megabyte bitmaps in memory. Falls back to a safe 720px cap
  /// when callers omit explicit width/height so uncompressed full-res bitmaps never bloat RAM.
  int? _memCacheWidth(BuildContext context) {
    final double devicePixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final double? w = (width != null && width!.isFinite && width! > 0) ? width : null;
    final double? h = (height != null && height!.isFinite && height! > 0) ? height : null;
    if (w == null && h == null) {
      return (360 * devicePixelRatio).round().clamp(480, 900);
    }
    final double target = math.max(w ?? 0, h ?? 0);
    return (target * devicePixelRatio).round().clamp(64, 1200);
  }
}

class _SvgTextItem {
  const _SvgTextItem({
    required this.text,
    required this.x,
    required this.y,
    required this.fontSize,
    required this.color,
    required this.fontWeight,
    required this.letterSpacing,
    required this.anchor,
  });

  final String text;
  final double x;
  final double y;
  final double fontSize;
  final Color color;
  final FontWeight fontWeight;
  final double letterSpacing;
  final String anchor;
}

class _ParsedSvgText {
  const _ParsedSvgText({
    required this.viewBoxWidth,
    required this.viewBoxHeight,
    required this.items,
  });

  final double viewBoxWidth;
  final double viewBoxHeight;
  final List<_SvgTextItem> items;

  static final RegExp _viewBoxRegex =
      RegExp(r'viewBox\s*=\s*"([^"]+)"', caseSensitive: false);
  static final RegExp _svgWidthRegex =
      RegExp(r'<svg[^>]*\bwidth\s*=\s*"([0-9.]+)', caseSensitive: false);
  static final RegExp _svgHeightRegex =
      RegExp(r'<svg[^>]*\bheight\s*=\s*"([0-9.]+)', caseSensitive: false);
  static final RegExp _textTagRegex = RegExp(
      r'<text\b([^>]*)>([\s\S]*?)</text>',
      caseSensitive: false);

  static String? _attr(String attrs, String name) {
    final m = RegExp('$name\\s*=\\s*"([^"]*)"', caseSensitive: false)
        .firstMatch(attrs);
    return m?.group(1);
  }

  static Color _parseColor(String? raw) {
    if (raw == null || raw.isEmpty) return Colors.white;
    final String s = raw.trim().toLowerCase();
    if (s == 'white') return Colors.white;
    if (s == 'black') return Colors.black;
    if (s.startsWith('#')) {
      String hex = s.substring(1);
      if (hex.length == 3) {
        hex = '${hex[0]}${hex[0]}${hex[1]}${hex[1]}${hex[2]}${hex[2]}';
      }
      if (hex.length == 6) {
        final int? val = int.tryParse('FF$hex', radix: 16);
        if (val != null) return Color(val);
      } else if (hex.length == 8) {
        final int? val = int.tryParse(hex, radix: 16);
        if (val != null) return Color(val);
      }
    }
    return Colors.white;
  }

  static FontWeight _parseWeight(String? raw) {
    final String w = (raw ?? '').trim().toLowerCase();
    if (w == 'bold' || w == '700') return FontWeight.w700;
    if (w == '800' || w == '900') return FontWeight.w800;
    if (w == '600') return FontWeight.w600;
    if (w == '500') return FontWeight.w500;
    return FontWeight.w400;
  }

  static _ParsedSvgText? parse(String svgContent) {
    if (!svgContent.contains('<text')) return null;

    double vbW = 240;
    double vbH = 240;
    final vbMatch = _viewBoxRegex.firstMatch(svgContent);
    if (vbMatch != null) {
      final parts = vbMatch.group(1)!.trim().split(RegExp(r'[\s,]+'));
      if (parts.length == 4) {
        vbW = double.tryParse(parts[2]) ?? vbW;
        vbH = double.tryParse(parts[3]) ?? vbH;
      }
    } else {
      final wM = _svgWidthRegex.firstMatch(svgContent);
      final hM = _svgHeightRegex.firstMatch(svgContent);
      if (wM != null) vbW = double.tryParse(wM.group(1)!) ?? vbW;
      if (hM != null) vbH = double.tryParse(hM.group(1)!) ?? vbH;
    }

    final List<_SvgTextItem> items = <_SvgTextItem>[];
    for (final m in _textTagRegex.allMatches(svgContent)) {
      final String attrs = m.group(1) ?? '';
      final String rawText = (m.group(2) ?? '')
          .replaceAll(RegExp(r'<[^>]*>'), '')
          .replaceAll('&amp;', '&')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .trim();
      if (rawText.isEmpty) continue;

      final double x = double.tryParse(_attr(attrs, 'x') ?? '') ?? (vbW / 2);
      final double y = double.tryParse(_attr(attrs, 'y') ?? '') ?? (vbH / 2);
      final double fontSize =
          double.tryParse((_attr(attrs, 'font-size') ?? '24').replaceAll('px', '')) ?? 24;
      final double letterSpacing =
          double.tryParse((_attr(attrs, 'letter-spacing') ?? '0').replaceAll('px', '')) ?? 0;

      items.add(_SvgTextItem(
        text: rawText,
        x: x,
        y: y,
        fontSize: fontSize,
        color: _parseColor(_attr(attrs, 'fill')),
        fontWeight: _parseWeight(_attr(attrs, 'font-weight')),
        letterSpacing: letterSpacing,
        anchor: (_attr(attrs, 'text-anchor') ?? 'start').trim().toLowerCase(),
      ));
    }

    if (items.isEmpty) return null;
    return _ParsedSvgText(viewBoxWidth: vbW, viewBoxHeight: vbH, items: items);
  }
}

class _SvgTextOverlayPainter extends CustomPainter {
  const _SvgTextOverlayPainter({
    required this.parsed,
    required this.fit,
  });

  final _ParsedSvgText parsed;
  final BoxFit fit;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final double sx = size.width / parsed.viewBoxWidth;
    final double sy = size.height / parsed.viewBoxHeight;
    final double scale = (fit == BoxFit.cover) ? math.max(sx, sy) : math.min(sx, sy);
    final double drawnW = parsed.viewBoxWidth * scale;
    final double drawnH = parsed.viewBoxHeight * scale;
    final double ox = (size.width - drawnW) / 2;
    final double oy = (size.height - drawnH) / 2;

    final double maxTextWidth = drawnW * 0.88;

    for (final item in parsed.items) {
      double fs = item.fontSize * scale;
      double ls = item.letterSpacing * scale;

      TextPainter buildPainter(double fontSize, double spacing) {
        final tp = TextPainter(
          text: TextSpan(
            text: item.text,
            style: TextStyle(
              color: item.color,
              fontSize: fontSize,
              fontWeight: item.fontWeight,
              letterSpacing: spacing,
              height: 1.0,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
        return tp;
      }

      TextPainter tp = buildPainter(fs, ls);
      if (tp.width > maxTextWidth && tp.width > 0) {
        final double shrink = maxTextWidth / tp.width;
        tp = buildPainter(fs * shrink, ls * shrink);
      }

      double dx = ox + item.x * scale;
      if (item.anchor == 'middle') {
        dx -= tp.width / 2;
      } else if (item.anchor == 'end') {
        dx -= tp.width;
      }
      // SVG `y` is the text baseline; convert to top-left paint offset.
      final double baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      final double dy = oy + item.y * scale - baseline;

      tp.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _SvgTextOverlayPainter oldDelegate) {
    return oldDelegate.parsed != parsed || oldDelegate.fit != fit;
  }
}

/// Disk-cached SVG loader backed by flutter_cache_manager + in-memory file map
/// so scrolling through factory/brand SVG logos never re-fetches over the network.
/// Also renders `<text>` nodes that `flutter_svg` ignores, ensuring factory &
/// brand monogram SVGs display with full typography.
class _CachedNetworkSvg extends StatefulWidget {
  const _CachedNetworkSvg({
    required this.url,
    this.width,
    this.height,
    required this.fit,
    required this.placeholder,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget placeholder;

  @override
  State<_CachedNetworkSvg> createState() => _CachedNetworkSvgState();
}

class _CachedNetworkSvgState extends State<_CachedNetworkSvg> {
  static final Map<String, File> _memoryFiles = <String, File>{};
  static final Map<String, _ParsedSvgText?> _parsedTextCache = <String, _ParsedSvgText?>{};
  static final Map<String, Future<File>> _inFlight = <String, Future<File>>{};

  File? _file;
  _ParsedSvgText? _parsedText;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _CachedNetworkSvg oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _file = null;
      _parsedText = null;
      _failed = false;
      _load();
    }
  }

  void _parseFileText(File file) {
    if (_parsedTextCache.containsKey(widget.url)) {
      _parsedText = _parsedTextCache[widget.url];
      return;
    }
    try {
      final String content = file.readAsStringSync();
      final parsed = _ParsedSvgText.parse(content);
      if (_parsedTextCache.length > 200) {
        _parsedTextCache.remove(_parsedTextCache.keys.first);
      }
      _parsedTextCache[widget.url] = parsed;
      _parsedText = parsed;
    } catch (_) {
      _parsedTextCache[widget.url] = null;
      _parsedText = null;
    }
  }

  void _load() {
    if (kIsWeb) return;
    final File? cached = _memoryFiles[widget.url];
    if (cached != null && cached.existsSync()) {
      _file = cached;
      _parseFileText(cached);
      return;
    }
    final Future<File> future = _inFlight.putIfAbsent(
      widget.url,
      () => DefaultCacheManager().getSingleFile(widget.url),
    );
    future.then((File file) {
      _inFlight.remove(widget.url);
      if (_memoryFiles.length > 200) {
        _memoryFiles.remove(_memoryFiles.keys.first);
      }
      _memoryFiles[widget.url] = file;
      if (mounted) {
        _parseFileText(file);
        setState(() => _file = file);
      }
    }).catchError((_) {
      _inFlight.remove(widget.url);
      if (mounted) {
        setState(() => _failed = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.placeholder;
    if (kIsWeb) {
      return SvgPicture.network(
        widget.url,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        placeholderBuilder: (_) => widget.placeholder,
      );
    }
    if (_file == null) return widget.placeholder;

    final Widget svgWidget = SvgPicture.file(
      _file!,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      placeholderBuilder: (_) => widget.placeholder,
    );

    if (_parsedText == null) {
      return svgWidget;
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          svgWidget,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SvgTextOverlayPainter(
                  parsed: _parsedText!,
                  fit: widget.fit,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
