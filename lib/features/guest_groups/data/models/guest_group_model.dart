import '../../domain/entities/guest_group.dart';

class GuestGroupModel extends GuestGroup {
  const GuestGroupModel({required super.id, required super.name, super.guestsCount, super.guests, super.relations});

  factory GuestGroupModel.fromJson(Map<String, dynamic> json) {
    final list = json['guests'];
    final guests = [
      for (final item in list is List ? list : const [])
        if (item is Map)
          GroupGuest(
            id: _int(item['id']),
            name: '${item['name'] ?? ''}',
            phone: _text(item['phone']),
            relationId: _int(item['relation_type_id']),
            note: _text(item['note']),
          ),
    ];
    final types = json['relation_types'];
    final relations = [
      for (final item in types is List ? types : const [])
        if (item is Map && _int(item['id']) != null)
          GroupRelation(id: _int(item['id'])!, nameAr: _text(item['name_ar']), nameEn: _text(item['name_en'])),
    ];
    return GuestGroupModel(
      id: _int(json['id']) ?? 0,
      name: '${json['name'] ?? ''}',
      guestsCount: _int(json['guests_count']) ?? guests.length,
      guests: guests,
      relations: relations,
    );
  }

  /// One group, inside "data" or bare.
  factory GuestGroupModel.fromResponse(dynamic response) => GuestGroupModel.fromJson(_data(response));

  static GuestGroupsOverview overview(dynamic response) {
    final data = _data(response);
    final list = data['groups'];
    return GuestGroupsOverview(
      totalGuests: _int(data['total_guests']) ?? 0,
      groups: [
        for (final item in list is List ? list : const [])
          if (item is Map) GuestGroupModel.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }

  static List<Map<String, dynamic>> guestsToJson(List<GroupGuest> guests) => [
        for (final guest in guests)
          {
            'name': guest.name.trim(),
            if ((guest.phone ?? '').trim().isNotEmpty) 'phone': guest.phone!.trim(),
            ...detailsToJson(guest.relationId, guest.note, blanks: false),
          },
      ];

  /// How the client knows a guest. [blanks]: send an empty value too, so
  /// an edit can clear what was set.
  static Map<String, dynamic> detailsToJson(int? relationId, String? note, {bool blanks = true}) {
    final text = note?.trim() ?? '';
    return {
      if (blanks || relationId != null) 'relation_type_id': relationId,
      if (blanks || text.isNotEmpty) 'note': text.isEmpty ? null : text,
    };
  }

  static Map<String, dynamic> _data(dynamic response) {
    final root = response is Map ? response['data'] ?? response : null;
    return root is Map ? Map<String, dynamic>.from(root) : const {};
  }

  static int? _int(dynamic value) => value is num ? value.toInt() : int.tryParse('${value ?? ''}');

  static String? _text(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
