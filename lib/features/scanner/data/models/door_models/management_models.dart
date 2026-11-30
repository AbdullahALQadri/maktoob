part of '../door_models.dart';

/// `POST /door/pair`.
class DoorPairing {
  final String token;
  final DoorEventInfo event;
  final List<DoorGate> gates;
  final int? gateId;
  final String deviceName;

  const DoorPairing({
    required this.token,
    required this.event,
    required this.gates,
    required this.gateId,
    required this.deviceName,
  });

  factory DoorPairing.fromJson(Map<String, dynamic> j) {
    final device = _map(j['device']);
    return DoorPairing(
      token: '${j['token'] ?? ''}',
      event: DoorJson.event(_map(j['event'])),
      gates: _list(j['gates']).map(DoorJson.gate).toList(),
      gateId: _intOrNull(device['gate_id']),
      deviceName: '${device['name'] ?? ''}',
    );
  }
}
