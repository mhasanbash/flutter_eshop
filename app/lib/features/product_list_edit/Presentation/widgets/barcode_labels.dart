import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app/core/utils/barcode_code39.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_gallery_saver/flutter_image_gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Everything printed on one barcode sticker.
class BarcodeLabelData {
  const BarcodeLabelData({
    required this.title,
    required this.subtitle,
    required this.code,
  });

  final String title;
  final String subtitle;
  final String code;
}

/// Renders A4 sheets (PNG) with a grid of barcode labels.
///
/// The project has no printing plugin available, so the sheets are generated
/// locally and handed to the platform share sheet (which offers "Print" on
/// Android) or saved to the gallery/documents folder.
class BarcodeLabelSheet {
  BarcodeLabelSheet._();

  static const int _pageWidth = 1240; // A4 @ 150dpi
  static const int _pageHeight = 1754;
  static const double _margin = 36;
  static const double _gap = 10;
  static const int _columns = 3;
  static const double _labelHeight = 190;

  static Future<List<Uint8List>> build(List<BarcodeLabelData> labels) async {
    if (labels.isEmpty) return [];
    final printable = labels
        .where((label) => Code39.supports(label.code))
        .toList(growable: false);
    if (printable.isEmpty) return [];

    final labelWidth =
        (_pageWidth - _margin * 2 - _gap * (_columns - 1)) / _columns;
    final rowsPerPage =
        ((_pageHeight - _margin * 2 + _gap) / (_labelHeight + _gap)).floor();
    final perPage = rowsPerPage * _columns;

    final pages = <Uint8List>[];
    for (var start = 0; start < printable.length; start += perPage) {
      final pageLabels = printable.sublist(
        start,
        (start + perPage).clamp(0, printable.length),
      );

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, _pageWidth * 1.0, _pageHeight * 1.0),
        Paint()..color = Colors.white,
      );

      for (var index = 0; index < pageLabels.length; index++) {
        final column = index % _columns;
        final row = index ~/ _columns;
        final left = _margin + column * (labelWidth + _gap);
        final top = _margin + row * (_labelHeight + _gap);
        _drawLabel(
          canvas,
          pageLabels[index],
          Rect.fromLTWH(left, top, labelWidth, _labelHeight),
        );
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(_pageWidth, _pageHeight);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData != null) {
        pages.add(byteData.buffer.asUint8List());
      }
    }
    return pages;
  }

  static void _drawLabel(Canvas canvas, BarcodeLabelData label, Rect rect) {
    final borderPaint = Paint()
      ..color = const Color(0xFFB0B0B0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(rect.deflate(1), borderPaint);

    final inner = rect.deflate(10);
    final titlePainter = _textPainter(
      label.title,
      const TextStyle(
        fontFamily: 'Vazir',
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Colors.black,
      ),
      inner.width,
      center: true,
    );
    titlePainter.paint(
      canvas,
      Offset(inner.left + (inner.width - titlePainter.width) / 2, inner.top),
    );

    final subtitlePainter = _textPainter(
      label.subtitle,
      const TextStyle(
        fontFamily: 'Vazir',
        fontSize: 12,
        color: Colors.black87,
      ),
      inner.width,
      center: true,
    );
    subtitlePainter.paint(
      canvas,
      Offset(
        inner.left + (inner.width - subtitlePainter.width) / 2,
        inner.top + 22,
      ),
    );

    final barcodeRect = Rect.fromLTWH(
      inner.left,
      inner.top + 44,
      inner.width,
      82,
    );
    canvas.save();
    canvas.translate(barcodeRect.left, barcodeRect.top);
    canvas.clipRect(
      Rect.fromLTWH(0, 0, barcodeRect.width, barcodeRect.height),
    );
    Code39Painter(data: label.code).paint(
      canvas,
      Size(barcodeRect.width, barcodeRect.height),
    );
    canvas.restore();

    final codePainter = _textPainter(
      label.code,
      const TextStyle(
        fontSize: 12,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
      inner.width,
      center: true,
      direction: TextDirection.ltr,
    );
    codePainter.paint(
      canvas,
      Offset(
        inner.left + (inner.width - codePainter.width) / 2,
        inner.top + 130,
      ),
    );
  }

  static TextPainter _textPainter(
    String text,
    TextStyle style,
    double maxWidth, {
    bool center = false,
    TextDirection direction = TextDirection.rtl,
  }) {
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textAlign: center ? TextAlign.center : TextAlign.right,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
  }
}

/// Shows the barcode-label print dialog for [labels].
Future<void> showBarcodeLabelsDialog(
  BuildContext context, {
  required List<BarcodeLabelData> labels,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => BarcodeLabelsDialog(labels: labels),
  );
}

class BarcodeLabelsDialog extends StatefulWidget {
  const BarcodeLabelsDialog({super.key, required this.labels});

  final List<BarcodeLabelData> labels;

  @override
  State<BarcodeLabelsDialog> createState() => _BarcodeLabelsDialogState();
}

class _BarcodeLabelsDialogState extends State<BarcodeLabelsDialog> {
  late final Map<int, int> _copies = {
    for (var i = 0; i < widget.labels.length; i++) i: 1,
  };
  late final Set<int> _selected = {
    for (var i = 0; i < widget.labels.length; i++) i,
  };
  bool _busy = false;

  int get _totalLabels => _selected.fold(
        0,
        (sum, index) => sum + (_copies[index] ?? 1),
      );

  List<BarcodeLabelData> get _expandedLabels {
    final result = <BarcodeLabelData>[];
    for (final index in _selected) {
      final count = _copies[index] ?? 1;
      for (var copy = 0; copy < count; copy++) {
        result.add(widget.labels[index]);
      }
    }
    return result;
  }

  Future<void> _run({required bool saveToGallery}) async {
    if (_busy || _totalLabels == 0) return;
    if (_totalLabels > 200) {
      _showMessage(
        'حداکثر ۲۰۰ برچسب در یک مرحله قابل چاپ است؛ برای تعداد بیشتر، چند بار چاپ کنید.',
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final sheets = await BarcodeLabelSheet.build(_expandedLabels);
      if (sheets.isEmpty) {
        _showMessage('بارکدی برای چاپ پیدا نشد.');
        return;
      }

      if (saveToGallery) {
        final savedPaths = <String>[];
        if (Platform.isAndroid) {
          for (final bytes in sheets) {
            await FlutterImageGallerySaver.saveImage(bytes);
          }
          _showMessage('${sheets.length} صفحه برچسب در گالری ذخیره شد.');
        } else {
          final directory = await getApplicationDocumentsDirectory();
          for (var i = 0; i < sheets.length; i++) {
            final path =
                '${directory.path}/barcode_labels_${DateTime.now().millisecondsSinceEpoch}_$i.png';
            await File(path).writeAsBytes(sheets[i]);
            savedPaths.add(path);
          }
          _showMessage('برچسب‌ها ذخیره شد:\n${savedPaths.join('\n')}');
        }
      } else {
        final directory = await getTemporaryDirectory();
        final files = <XFile>[];
        for (var i = 0; i < sheets.length; i++) {
          final path =
              '${directory.path}/barcode_labels_${DateTime.now().millisecondsSinceEpoch}_$i.png';
          await File(path).writeAsBytes(sheets[i]);
          files.add(XFile(path));
        }
        await Share.shareXFiles(
          files,
          text: 'برچسب‌های بارکد - فروشگاه خلیج فارس',
        );
      }
    } catch (error) {
      _showMessage('ساخت برچسب با خطا مواجه شد: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.print_outlined, color: Colors.teal),
          const SizedBox(width: 8),
          const Expanded(child: Text('چاپ برچسب بارکد')),
          IconButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: SizedBox(
        width: media.width * 0.8,
        height: media.height * 0.6,
        child: widget.labels.isEmpty
            ? const Center(child: Text('هیچ رنگ/سایزی برای چاپ وجود ندارد'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'برچسب‌های انتخاب‌شده به صورت ورق A4 ساخته می‌شوند. '
                      'از پنجره اشتراک‌گذاری می‌توانید چاپ کنید یا فایل را در گالری ذخیره کنید. '
                      'تعداد کل: $_totalLabels برچسب',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: widget.labels.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final label = widget.labels[index];
                        final selected = _selected.contains(index);
                        final copies = _copies[index] ?? 1;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Checkbox(
                                value: selected,
                                onChanged: (value) {
                                  setState(() {
                                    if (value == true) {
                                      _selected.add(index);
                                    } else {
                                      _selected.remove(index);
                                    }
                                  });
                                },
                              ),
                              SizedBox(
                                width: 220,
                                height: 78,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        label.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                      Expanded(
                                        child: Code39View(
                                          data: label.code,
                                          height: 34,
                                          showText: false,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${label.subtitle}\n${label.code}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                              IconButton(
                                tooltip: 'کمتر',
                                onPressed: copies > 1
                                    ? () => setState(() {
                                          _copies[index] = copies - 1;
                                        })
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(
                                '$copies',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                tooltip: 'بیشتر',
                                onPressed: copies < 50
                                    ? () => setState(() {
                                          _copies[index] = copies + 1;
                                        })
                                    : null,
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: _busy
              ? null
              : () {
                  final allSelected = _selected.length == widget.labels.length;
                  setState(() {
                    _selected.clear();
                    if (!allSelected) {
                      _selected.addAll(
                        List<int>.generate(widget.labels.length, (i) => i),
                      );
                    }
                  });
                },
          child: Text(
            _selected.length == widget.labels.length
                ? 'لغو انتخاب همه'
                : 'انتخاب همه',
          ),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _run(saveToGallery: true),
          icon: const Icon(Icons.save_alt),
          label: Text(Platform.isAndroid ? 'ذخیره در گالری' : 'ذخیره فایل'),
        ),
        FilledButton.icon(
          onPressed: _busy ? null : () => _run(saveToGallery: false),
          icon: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.print),
          label: Text(_busy ? 'در حال ساخت...' : 'چاپ / اشتراک‌گذاری'),
        ),
      ],
    );
  }
}
