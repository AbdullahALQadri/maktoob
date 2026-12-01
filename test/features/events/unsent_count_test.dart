import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/features/events/domain/entities/guest_entity.dart';
import 'package:maktoob/features/events/presentation/cubit/event_details/event_details_state.dart';

GuestEntity _guest(String id, {String? delivery, DateTime? sentAt}) => GuestEntity(
      id: id,
      name: 'g$id',
      email: '',
      phone: '+970599000000',
      status: GuestStatus.pending,
      invitationStatus: delivery,
      sentAt: sentAt,
    );

void main() {
  test('"Send" counts the guests each row shows as not sent, even without a delivery status', () {
    final state = EventDetailsState(guests: [
      _guest('1'), // the event payload carries no delivery status
      _guest('2', delivery: 'pending'),
      _guest('3', delivery: 'failed', sentAt: DateTime(2026, 12, 1)),
      _guest('4', delivery: 'sent', sentAt: DateTime(2026, 12, 1)),
    ]);
    expect(state.unsentCount, 3);
    expect(state.guests.first.unsent, isTrue);
    expect(state.guests[3].unsent, isFalse);
  });
}
