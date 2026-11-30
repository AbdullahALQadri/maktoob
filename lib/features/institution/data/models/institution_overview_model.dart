part of 'institution_models.dart';

class InstitutionOverviewModel extends InstitutionOverviewEntity {
  const InstitutionOverviewModel({
    super.isInstitutionAccount,
    super.institution,
    super.memberships,
    super.pendingInvites,
  });

  /// Accepts `GET /institution` (envelope or bare `data`).
  factory InstitutionOverviewModel.fromJson(dynamic body) {
    final json = _dataOf(body);
    final invites = json['pending_invites'];
    return InstitutionOverviewModel(
      isInstitutionAccount: json['account_type'] == 'institution',
      institution: InstitutionModel.tryParse(json['institution']),
      memberships: InstitutionMembershipModel.listFrom(
          json['memberships'] ?? json['institution_memberships']),
      pendingInvites: invites is List
          ? invites
              .whereType<Map>()
              .map((m) => PendingInviteModel.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : const [],
    );
  }
}

class InstitutionCreditsModel extends InstitutionCreditsEntity {
  const InstitutionCreditsModel({
    required super.balance,
    super.discountPercent,
    super.transactions,
  });

  factory InstitutionCreditsModel.fromJson(dynamic body) {
    final json = _dataOf(body);
    final rows = json['transactions'];
    return InstitutionCreditsModel(
      balance: _int(json['balance']),
      discountPercent: _double(json['discount_percent']),
      transactions: rows is List
          ? rows.whereType<Map>().map((r) {
              final m = Map<String, dynamic>.from(r);
              return CreditTransactionEntity(
                id: _int(m['id']),
                type: _str(m['type']) ?? 'adjustment',
                amount: _int(m['amount']),
                balanceAfter: _int(m['balance_after']),
                eventId: _intOrNull(m['event_id']),
                note: _str(m['note']),
                createdAt: DateTime.tryParse('${m['created_at'] ?? ''}'),
              );
            }).toList()
          : const [],
    );
  }
}
