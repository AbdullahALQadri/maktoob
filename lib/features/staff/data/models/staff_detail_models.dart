import '../../domain/entities/staff_detail_entities.dart';
import 'staff_models.dart';
import '../../../../core/utils/gaza_time.dart';

/// Readers for the pages staff open from a list: a client, an occasion.
class StaffDetailModels {
  const StaffDetailModels._();

  /// A paginated answer: `data` is the rows, `meta` says where we are.
  static StaffRows<T> page<T>(Map<String, dynamic> response, T Function(dynamic) read) {
    final meta = _map(response['meta']);
    final current = _int(meta['current_page']) ?? 1;
    final last = _int(meta['last_page']) ?? current;
    return StaffRows(StaffModels.rows(response, read), hasMore: current < last);
  }

  /// `{ client, institution }`.
  static StaffClientDetail client(Map<String, dynamic> data) {
    final map = _map(data['client']);
    final institution = _map(data['institution']);
    final events = map['events'];
    return StaffClientDetail(
      id: _int(map['id']) ?? 0,
      name: '${map['name'] ?? ''}',
      phone: _text(map['phone']),
      email: _text(map['email']),
      isInstitution: map['account_type'] == 'institution',
      isVerified: _flag(map['is_verified']),
      isActive: map['is_active'] == null || _flag(map['is_active']),
      identityStatus: _text(map['identity_status']),
      eventsCount: _int(map['events_count']) ?? 0,
      paymentsCount: _int(map['payments_count']) ?? 0,
      joinedAt: DateTime.tryParse('${map['created_at'] ?? ''}'),
      institutionId: _int(institution['id']),
      institutionName: _text(institution['name_ar']) ?? _text(institution['name_en']),
      institutionStatus: _text(institution['status']),
      recentEvents: [for (final event in events is List ? events : const []) StaffModels.event(event)],
    );
  }

  /// `{ event, amount_due, amount_paid, invitations_limit, package }`.
  static StaffEventDetail event(Map<String, dynamic> data) {
    final map = _map(data['event']);
    final client = _map(map['client']);
    final type = _map(map['event_type']);
    final venue = _map(map['venue']);
    final package = _map(data['package']);
    return StaffEventDetail(
      id: _int(map['id']) ?? 0,
      title: '${map['title'] ?? ''}',
      status: '${map['status'] ?? ''}',
      date: GazaTime.wallClock(map['event_date']),
      clientId: _int(client['id']) ?? _int(map['client_id']),
      clientName: _text(client['name']),
      clientPhone: _text(client['phone']),
      typeName: (ar: _text(type['name_ar']), en: _text(type['name_en'])),
      // A typed place when no listed venue was picked.
      venueName: (
        ar: _text(venue['name_ar']) ?? _text(map['custom_venue_name_ar']),
        en: _text(venue['name_en']) ?? _text(map['custom_venue_name_en']),
      ),
      packageName: (ar: _text(package['name_ar']), en: _text(package['name_en'])),
      invitations: _int(map['invitations_count']) ?? 0,
      invitationsLimit: _int(data['invitations_limit']),
      attending: _int(map['attending_count']) ?? 0,
      notAttending: _int(map['not_attending_count']) ?? 0,
      checkedIn: _int(map['checked_in_count']) ?? 0,
      amountDue: _number(data['amount_due']),
      amountPaid: _number(data['amount_paid']),
      designUrl: _text(_map(map['final_ai_image'])['image_url']),
    );
  }

  static Map<String, dynamic> _map(dynamic value) => value is Map ? Map<String, dynamic>.from(value) : const {};

  static int? _int(dynamic value) => value is num ? value.toInt() : int.tryParse('${value ?? ''}');

  /// MySQL sends decimals as text.
  static double _number(dynamic value) => value is num ? value.toDouble() : double.tryParse('${value ?? ''}') ?? 0;

  static bool _flag(dynamic value) => value == true || value == 1 || value == '1';

  static String? _text(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
