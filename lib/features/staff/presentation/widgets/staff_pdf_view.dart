import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/loading/mk_spinner.dart';

/// True when [bytes] are a PDF (its first four bytes say so).
bool isPdf(Uint8List bytes) =>
    bytes.length > 4 && bytes[0] == 0x25 && bytes[1] == 0x50 && bytes[2] == 0x44 && bytes[3] == 0x46;

/// A PDF (an ID paper, a registration certificate) read inside the app: the
/// phone's own engine draws the pages from memory, so the file is never
/// written where another app could read it. Pinch to zoom; the page count
/// shows below.
class StaffPdfView extends StatefulWidget {
  const StaffPdfView({super.key, required this.bytes});

  final Uint8List bytes;

  @override
  State<StaffPdfView> createState() => _StaffPdfViewState();
}

class _StaffPdfViewState extends State<StaffPdfView> {
  late final PdfControllerPinch _controller = PdfControllerPinch(document: PdfDocument.openData(widget.bytes));
  int _page = 1;
  int _pages = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PdfViewPinch(
            key: const Key('staff_pdf_view'),
            controller: _controller,
            backgroundDecoration: const BoxDecoration(color: AppColors.black),
            onDocumentLoaded: (document) => setState(() => _pages = document.pagesCount),
            onPageChanged: (page) => setState(() => _page = page),
            builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
              options: const DefaultBuilderOptions(),
              documentLoaderBuilder: (_) => const Center(child: MkSpinner()),
              pageLoaderBuilder: (_) => const Center(child: MkSpinner()),
              errorBuilder: (context, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    context.tr('staff_pdf_failed'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.white, fontSize: 15, height: 1.6),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_pages > 1)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              context.tr('staff_pdf_page', {'page': _page, 'pages': _pages}),
              key: const Key('staff_pdf_page'),
              style: const TextStyle(color: AppColors.white, fontSize: 14),
            ),
          ),
      ],
    );
  }
}
