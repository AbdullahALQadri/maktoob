import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../cubit/edit_event/edit_event_cubit.dart';
import '../cubit/edit_event/edit_event_state.dart';
import '../widgets/edit_request_banner.dart';
import '../widgets/edit_event_fields.dart';
import '../widgets/edit_request_status_card.dart';
import 'package:maktoob/core/widgets/loading/mk_spinner.dart';

part 'edit_event_header.dart';
part 'edit_event_form.dart';

class EditEventScreen extends StatefulWidget {
  const EditEventScreen({super.key});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _venueController;
  late TextEditingController _descriptionController;
  late TextEditingController _maxCompanionsController;

  late FocusNode _nameFocus;
  late FocusNode _venueFocus;
  late FocusNode _descriptionFocus;
  late FocusNode _maxCompanionsFocus;

  @override
  void initState() {
    super.initState();
    final state = context.read<EditEventCubit>().state;
    _nameController = TextEditingController(text: state.name);
    _venueController = TextEditingController(text: state.venue);
    _descriptionController =
        TextEditingController(text: state.description ?? '');
    _maxCompanionsController =
        TextEditingController(text: state.maxCompanions.toString());

    _nameFocus = FocusNode();
    _venueFocus = FocusNode();
    _descriptionFocus = FocusNode();
    _maxCompanionsFocus = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _venueController.dispose();
    _descriptionController.dispose();
    _maxCompanionsController.dispose();

    _nameFocus.dispose();
    _venueFocus.dispose();
    _descriptionFocus.dispose();
    _maxCompanionsFocus.dispose();

    super.dispose();
  }

  void _saveChanges() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<EditEventCubit>().saveChanges();
    }
  }

  @override
  Widget build(BuildContext context) => _buildView(context);
}
