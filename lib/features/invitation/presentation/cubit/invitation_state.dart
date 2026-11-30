
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/extra_service.dart';
import '../../domain/entities/guest_info.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/event_location.dart';
import '../../domain/entities/event_type_fields.dart';
import '../../domain/entities/wizard_package.dart';
import '../../domain/entities/template_venue.dart';
import '../../domain/entities/event_type.dart';

export '../../domain/entities/event_type.dart';
export '../../domain/entities/event_type_fields.dart';
export '../../domain/entities/wizard_package.dart';
export '../../domain/entities/template_venue.dart';

part 'invitation_state_copy.dart';
part 'invitation_state_rules.dart';

part 'invitation_state_fields.dart';

/// The wizard's screens, in the portal's order. The sixth step ("send")
/// is the event page itself, once the event is active.
enum InvitationStep {
  details,
  guests,
  design,
  settings,
  checkout;

  /// Key of the step's name (`home_step_<key>`), shared with the event page.
  String get key => name;
}

/// Status of invitation operations
enum InvitationStatus {
  initial,
  loading,
  success,
  failure,
}
