import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/features/events/data/datasources/events_remote_data_source.dart';
import 'package:maktoob/features/events/data/models/event_model.dart';

void main() {
  test('confirmed companions come from the replies, the door count stays the door count', () {
    // GET /events/{id}/statistics: 2 said yes bringing 3; 1 person came in.
    final merged = EventsRemoteDataSourceImpl.mergeDoorStatistics({
      'attending': 2,
      'attending_companions': 3,
      'checked_in': 1,
      'checked_in_companions': 0,
      'attendees': 1,
      'responded': 2,
      'total_invitations': 4,
    });
    final event = EventModel.fromJson({'id': 39, 'title': 'x', 'status': 'active', ...merged});

    expect(event.attending, 2);
    expect(event.attendingCompanions, 3);
    expect(event.attendees, 1);
  });
}
