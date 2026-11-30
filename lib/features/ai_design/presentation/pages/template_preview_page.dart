import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../../data/models/ai_image_model.dart';
import '../cubit/ai_design_cubit.dart';
import '../cubit/ai_design_state.dart';
import '../widgets/template_invitation_canvas.dart';

part 'template_preview_page_state.dart';

/// "Ready template": the chosen text-free background with the event's texts
/// laid over it. Nothing is generated — on confirm the composed invitation is
/// exported to a 1080×1920 PNG on-device and saved as the event design.
class TemplatePreviewPage extends StatefulWidget {
  final AiImageModel template;
  final InvitationTexts initialTexts;

  const TemplatePreviewPage({
    super.key,
    required this.template,
    required this.initialTexts,
  });

  @override
  State<TemplatePreviewPage> createState() => _TemplatePreviewPageState();
}
