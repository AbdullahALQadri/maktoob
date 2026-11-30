import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/utils/app_colors.dart';

/// True when [bytes] are a PDF (its first four bytes say so).
bool isPdf(Uint8List bytes) =>
    bytes.length > 4 && bytes[0] == 0x25 && bytes[1] == 0x50 && bytes[2] == 0x44 && bytes[3] == 0x46;

/// Hands a PDF to the phone's own reader. The app draws pictures only, so
/// the file is put in the app's private temporary folder for the reader
/// and removed again when the page that opened it closes.
class StaffPdfHandoff extends StatefulWidget {
  const StaffPdfHandoff({super.key, required this.bytes, required this.name, this.open});

  final Uint8List bytes;
  final String name;

  /// Replaces the hand-off in tests.
  final Future<void> Function(File file)? open;

  @override
  State<StaffPdfHandoff> createState() => _StaffPdfHandoffState();
}

class _StaffPdfHandoffState extends State<StaffPdfHandoff> {
  File? _file;
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    final file = _file;
    if (file != null) file.delete().ignore();
    super.dispose();
  }

  Future<void> _open() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final file = _file ??= await _write();
      await (widget.open ?? _share)(file);
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<File> _write() async {
    final folder = await getTemporaryDirectory();
    final safe = widget.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final name = safe.toLowerCase().endsWith('.pdf') ? safe : '$safe.pdf';
    return File('${folder.path}/staff-$name').writeAsBytes(widget.bytes, flush: true);
  }

  static Future<void> _share(File file) =>
      SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')]));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.picture_as_pdf_outlined, color: AppColors.white, size: 56),
          const SizedBox(height: 12),
          Text(
            context.tr(_failed ? 'staff_pdf_failed' : 'staff_pdf_note'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.white, fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('staff_pdf_open'),
            onPressed: _busy ? null : _open,
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(context.tr('staff_pdf_open')),
            style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
          ),
        ],
      ),
    );
  }
}
