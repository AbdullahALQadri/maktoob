import '../../domain/entities/event_type_fields.dart';
import 'json_values.dart';

/// Reading and writing a [EventTypeGroup] as the API sends it.
extension EventTypeGroupJson on EventTypeGroup {
  static EventTypeGroup fromJson(Map<String, dynamic> json) {
    final nameAr = asString(json['name_ar']) ?? asString(json['name']) ?? '';
    final nameEn = asString(json['name_en']) ?? nameAr;
    return EventTypeGroup(
      id: asInt(json['id']) ?? 0,
      slug: asString(json['slug']) ?? '',
      nameAr: nameAr.isNotEmpty ? nameAr : nameEn,
      nameEn: nameEn,
      icon: asString(json['icon']),
      color: asString(json['color']),
    );
  }
}

/// Reading and writing a [FormFieldOption] as the API sends it.
extension FormFieldOptionJson on FormFieldOption {
  /// Accepts `{value,label_ar,label_en}`, `{value,label}` or a plain string.
  static FormFieldOption? tryParse(dynamic raw) {
    if (raw is String || raw is num) {
      final v = raw.toString();
      return v.isEmpty ? null : FormFieldOption(value: v, labelAr: v, labelEn: v);
    }
    if (raw is Map) {
      final value = asString(raw['value']) ??
          asString(raw['key']) ??
          asString(raw['label_en']) ??
          asString(raw['label_ar']) ??
          asString(raw['label']);
      if (value == null) return null;
      final ar = asString(raw['label_ar']) ?? asString(raw['label']) ?? value;
      final en = asString(raw['label_en']) ?? asString(raw['label']) ?? ar;
      return FormFieldOption(value: value, labelAr: ar, labelEn: en);
    }
    return null;
  }
}

/// Reading and writing a [EventTypeFormField] as the API sends it.
extension EventTypeFormFieldJson on EventTypeFormField {
  static EventTypeFormField fromJson(Map<String, dynamic> json) {
    final key = asString(json['field_key']) ?? asString(json['key']) ?? '';
    final labelAr = asString(json['label_ar']) ?? asString(json['label']) ?? key;
    final labelEn = asString(json['label_en']) ?? asString(json['label']) ?? labelAr;
    final hintAr = asString(json['placeholder_ar']) ??
        asString(json['hint_ar']) ??
        asString(json['placeholder']);
    final hintEn = asString(json['placeholder_en']) ??
        asString(json['hint']) ??
        asString(json['placeholder']);

    var rawOptions = json['options'];
    if (rawOptions is Map) rawOptions = rawOptions.values.toList();
    final options = rawOptions is List
        ? rawOptions.map(FormFieldOptionJson.tryParse).whereType<FormFieldOption>().toList()
        : const <FormFieldOption>[];

    return EventTypeFormField(
      key: key,
      label: labelEn,
      labelAr: labelAr,
      type: asString(json['field_type']) ?? asString(json['type']) ?? 'text',
      isRequired: asBool(json['is_required'] ?? json['required']),
      hint: hintEn,
      hintAr: hintAr,
      options: options,
      sortOrder: asInt(json['sort_order']) ?? 0,
    );
  }

  /// Parses a list of fields, dropping ones without a key, sorted by sort_order.
  static List<EventTypeFormField> listFromJson(dynamic raw) {
    if (raw is! List) return const [];
    final fields = raw
        .whereType<Map>()
        .map((m) => EventTypeFormFieldJson.fromJson(Map<String, dynamic>.from(m)))
        .where((f) => f.key.isNotEmpty)
        .toList();
    fields.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return fields;
  }
}
