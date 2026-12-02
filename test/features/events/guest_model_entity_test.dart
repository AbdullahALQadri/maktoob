import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/features/events/data/models/guest_model.dart';

void main() {
  test('a sent invitation stays sent on the way to the screen', () {
    // As GET /events/{id}/invitations answers after an SMS went out.
    final guest = GuestModel.fromJson({
      'id': 69,
      'display_name': 'Abdullah',
      'status': 'sent',
      'delivery_method': 'sms',
      'response_status': 'no_response',
      'is_checked_in': false,
      'invitation_url': 'https://maktoob.social/i/deeme4ynrawk',
      'sent_at': '2026-12-02T12:46:08.000000Z',
      'opened_at': null,
      'guest': {'name': 'Abdullah', 'phone': '+970567074004'},
    }).toEntity();

    expect(guest.invitationStatus, 'sent');
    expect(guest.sentAt, isNotNull);
    expect(guest.unsent, isFalse);
    expect(guest.invitationUrl, contains('deeme4ynrawk'));
  });
}
