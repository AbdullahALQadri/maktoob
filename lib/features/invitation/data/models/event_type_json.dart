import '../../domain/entities/event_type.dart';

/// Reading and writing a [EventType] as the API sends it.
extension EventTypeJson on EventType {
  static EventType fromJson(Map<String, dynamic> json) {
    // API returns name_en/name_ar, fallback to name for compatibility
    final nameEn = json['name_en'] as String? ?? json['name'] as String? ?? '';
    final nameAr = json['name_ar'] as String? ?? nameEn;
    return EventType(
      id: json['id'] as int?,
      name: nameEn.isNotEmpty ? nameEn : nameAr,
      nameAr: nameAr.isNotEmpty ? nameAr : nameEn,
      iconUrl: json['icon_url'] as String?,
      emoji: json['emoji'] as String?,
      groupId: _int(json['group_id']),
      isClientCustom: _bool(json['is_custom']),
      slug: _string(json['slug']),
      hasEndTime: _bool(json['has_end_time']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'name_ar': nameAr,
      if (iconUrl != null) 'icon_url': iconUrl,
      if (emoji != null) 'emoji': emoji,
    };
  }
}

int? _int(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

bool _bool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) return v == '1' || v.toLowerCase() == 'true';
  return false;
}

String? _string(dynamic v) {
  if (v == null) return null;
  final s = v.toString();
  return s.isEmpty ? null : s;
}
