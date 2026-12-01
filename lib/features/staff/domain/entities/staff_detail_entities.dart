import 'package:equatable/equatable.dart';

import 'staff_entities.dart';

/// A name the server keeps in both languages (`name_ar` / `name_en`).
typedef StaffName = ({String? ar, String? en});

extension StaffNamePick on StaffName {
  /// The name in the reader's language, else the other one.
  String? pick({required bool arabic}) => arabic ? (ar ?? en) : (en ?? ar);
}

/// One page of a long list, and whether more follows.
class StaffRows<T> extends Equatable {
  const StaffRows(this.rows, {this.hasMore = false});

  final List<T> rows;
  final bool hasMore;

  @override
  List<Object?> get props => [rows, hasMore];
}

/// Which page of a searched list to read.
class StaffListQuery extends Equatable {
  const StaffListQuery({this.search = '', this.page = 1});

  final String search;
  final int page;

  @override
  List<Object?> get props => [search, page];
}

/// A client as staff look them up: who they are, how far they are verified,
/// their latest occasions and the institution file behind the account.
class StaffClientDetail extends Equatable {
  const StaffClientDetail({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.isInstitution = false,
    this.isVerified = false,
    this.isActive = true,
    this.identityStatus,
    this.eventsCount = 0,
    this.paymentsCount = 0,
    this.joinedAt,
    this.institutionId,
    this.institutionName,
    this.institutionStatus,
    this.recentEvents = const [],
  });

  final int id;
  final String name;
  final String? phone;
  final String? email;
  final bool isInstitution;

  /// The mobile number was confirmed by a code (not the identity).
  final bool isVerified;
  final bool isActive;

  /// `none`, `pending`, `verified` or `rejected`.
  final String? identityStatus;
  final int eventsCount;
  final int paymentsCount;
  final DateTime? joinedAt;
  final int? institutionId;
  final String? institutionName;
  final String? institutionStatus;
  final List<StaffEventRow> recentEvents;

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        isInstitution,
        isVerified,
        isActive,
        identityStatus,
        eventsCount,
        paymentsCount,
        joinedAt,
        institutionId,
        institutionName,
        institutionStatus,
        recentEvents,
      ];
}

/// An occasion as staff look it up: its state, its people and its money.
class StaffEventDetail extends Equatable {
  const StaffEventDetail({
    required this.id,
    required this.title,
    required this.status,
    this.date,
    this.clientId,
    this.clientName,
    this.clientPhone,
    this.typeName,
    this.venueName,
    this.packageName,
    this.invitations = 0,
    this.invitationsLimit,
    this.attending = 0,
    this.notAttending = 0,
    this.checkedIn = 0,
    this.amountDue = 0,
    this.amountPaid = 0,
    this.designUrl,
  });

  final int id;
  final String title;
  final String status;
  final DateTime? date;
  final int? clientId;
  final String? clientName;
  final String? clientPhone;
  final StaffName? typeName;
  final StaffName? venueName;
  final StaffName? packageName;
  final int invitations;
  final int? invitationsLimit;
  final int attending;
  final int notAttending;
  final int checkedIn;

  /// In shekels, computed by the server.
  final double amountDue;
  final double amountPaid;
  final String? designUrl;

  @override
  List<Object?> get props => [
        id,
        title,
        status,
        date,
        clientId,
        clientName,
        clientPhone,
        typeName,
        venueName,
        packageName,
        invitations,
        invitationsLimit,
        attending,
        notAttending,
        checkedIn,
        amountDue,
        amountPaid,
        designUrl,
      ];
}

/// Something staff do to an institution's file after (or instead of) the
/// first decision. The server answers with the file as it now stands.
class StaffInstitutionChange extends Equatable {
  const StaffInstitutionChange._(this.id, this.action, [this.body = const {}]);

  /// Stops an approved institution; the reason is kept on the file.
  StaffInstitutionChange.suspend(int id, String reason) : this._(id, 'suspend', {'reason': reason.trim()});

  const StaffInstitutionChange.reinstate(int id) : this._(id, 'reinstate');

  /// The edits an approved institution made to its official details.
  const StaffInstitutionChange.approveChanges(int id) : this._(id, 'changes/approve');

  StaffInstitutionChange.rejectChanges(int id, String reason) : this._(id, 'changes/reject', {'reason': reason.trim()});

  StaffInstitutionChange.pricing(int id, double discountPercent, {String? notes})
      : this._(id, 'pricing', {'discount_percent': discountPercent, 'admin_notes': notes?.trim()});

  /// A top-up is money received; an adjustment corrects the balance and
  /// needs its reason.
  StaffInstitutionChange.credits(
    int id, {
    required int amount,
    required bool topUp,
    double? paidAmount,
    String? paymentMethod,
    String? reference,
    String? note,
  }) : this._(id, 'credits', {
          'amount': amount,
          'type': topUp ? 'topup' : 'adjustment',
          if (topUp) 'paid_amount': paidAmount,
          if (topUp) 'payment_method': paymentMethod,
          if ((reference ?? '').trim().isNotEmpty) 'reference': reference!.trim(),
          if ((note ?? '').trim().isNotEmpty) 'note': note!.trim(),
        });

  final int id;

  /// The path after the institution: `suspend`, `changes/approve`, `pricing`…
  final String action;
  final Map<String, dynamic> body;

  @override
  List<Object?> get props => [id, action, body];
}
