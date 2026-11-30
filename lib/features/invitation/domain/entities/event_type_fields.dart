import 'package:equatable/equatable.dart';

/// Occasion group (أفراح، مواليد، ...) used by the two-step type picker.
class EventTypeGroup extends Equatable {
  final int id;
  final String slug;
  final String nameAr;
  final String nameEn;
  final String? icon;
  final String? color;

  const EventTypeGroup({
    required this.id,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    this.icon,
    this.color,
  });

  bool get isOther => slug == 'other';

  @override
  List<Object?> get props => [id, slug, nameAr, nameEn, icon, color];
}

/// One option of a `select` / `radio` form field.
class FormFieldOption extends Equatable {
  final String value;
  final String labelAr;
  final String labelEn;

  const FormFieldOption({
    required this.value,
    required this.labelAr,
    required this.labelEn,
  });

  @override
  List<Object?> get props => [value, labelAr, labelEn];
}

/// Form field definition from API
class EventTypeFormField extends Equatable {
  final String key;
  final String label; // English label
  final String labelAr;
  final String type; // text, textarea, number, date, time, select, checkbox, radio
  final bool isRequired;
  final bool required; // Alias for isRequired
  final String? hint; // English placeholder
  final String? hintAr;
  final List<FormFieldOption> options;
  final int sortOrder;

  const EventTypeFormField({
    required this.key,
    required this.label,
    required this.labelAr,
    required this.type,
    bool isRequired = false,
    bool? required,
    this.hint,
    this.hintAr,
    this.options = const [],
    this.sortOrder = 0,
  }) : isRequired = required ?? isRequired,
       required = required ?? isRequired;

  String localizedLabel(bool isEnglish) => isEnglish ? label : labelAr;

  String? localizedHint(bool isEnglish) => isEnglish ? (hint ?? hintAr) : (hintAr ?? hint);

  @override
  List<Object?> get props =>
      [key, label, labelAr, type, isRequired, hint, hintAr, options, sortOrder];
}
