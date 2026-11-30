import 'door_entities.dart';

class DoorCode {
  final int id;
  final String? label;
  final String hint;
  final int? gateId;
  final int maxDevices;
  final int usedCount;
  final DateTime? expiresAt;
  final bool revoked;
  final bool usable;

  const DoorCode({
    required this.id,
    this.label,
    required this.hint,
    this.gateId,
    required this.maxDevices,
    required this.usedCount,
    this.expiresAt,
    this.revoked = false,
    this.usable = true,
  });
}

/// A freshly created door code: the plain code is shown once.
class DoorCodeCreated {
  final String code;
  final String shareText;
  final DoorCode doorCode;

  const DoorCodeCreated({required this.code, required this.shareText, required this.doorCode});
}

/// `GET .../door/summary`: the host's report.
class DoorSummary {
  final int invitations;
  final int checkedIn;
  final int companions;
  final int people;
  final int flagged;

  /// Who came each day of an event of several days (empty for one day).
  final List<DoorDayCount> days;
  final List<DoorGateCount> gates;
  final DoorGateCount noGate;
  final List<DoorDevice> devices;
  final bool canManage;

  const DoorSummary({
    required this.invitations,
    required this.checkedIn,
    required this.companions,
    required this.people,
    required this.flagged,
    this.days = const [],
    required this.gates,
    required this.noGate,
    required this.devices,
    required this.canManage,
  });
}

/// One day of an event of several days: [date] is Y-m-d (Asia/Gaza).
class DoorDayCount {
  final String date;
  final int guests;
  final int companions;

  const DoorDayCount({required this.date, required this.guests, required this.companions});
}

class DoorGateCount {
  final DoorGate? gate;
  final int guests;
  final int companions;

  const DoorGateCount({required this.gate, required this.guests, required this.companions});
}

class DoorDevice {
  final int id;
  final String kind;
  final String name;
  final int? gateId;
  final DateTime? lastSeenAt;
  final DateTime? lastSyncAt;
  final int pending;
  final bool revoked;
  final int checkIns;

  const DoorDevice({
    required this.id,
    required this.kind,
    required this.name,
    this.gateId,
    this.lastSeenAt,
    this.lastSyncAt,
    this.pending = 0,
    this.revoked = false,
    this.checkIns = 0,
  });
}
