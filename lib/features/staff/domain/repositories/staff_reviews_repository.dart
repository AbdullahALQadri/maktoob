import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../entities/staff_detail_entities.dart';
import '../entities/staff_review_entities.dart';
import 'staff_repository.dart';

/// Identity and institution reviews of the staff mode.
abstract class StaffReviewsRepository {
  StaffResult<List<StaffIdentity>> identities();
  StaffResult<StaffIdentity> identity(int id);

  /// One photo of the document (`front` / `back`). The server records who
  /// opened it; the phone keeps it in memory only.
  StaffResult<Uint8List> identityPhoto(int id, String side);
  StaffResult<Unit> approveIdentity(int id, {String? notes});
  StaffResult<Unit> rejectIdentity(int id, String reason);

  /// The full document number. The server records who asked.
  StaffResult<String> revealIdentityNumber(int id);

  /// [status]: `pending`, `approved`, `suspended`, `rejected` or `all`.
  StaffResult<List<StaffInstitution>> institutions({String status = 'pending'});
  StaffResult<StaffInstitution> institution(int id);
  StaffResult<Uint8List> institutionDocument(int id, int documentId);
  StaffResult<Unit> approveInstitution(int id, {String? notes});
  StaffResult<Unit> rejectInstitution(int id, String reason);

  /// Answers with the file as it now stands.
  StaffResult<StaffInstitution> changeInstitution(StaffInstitutionChange change);
}
