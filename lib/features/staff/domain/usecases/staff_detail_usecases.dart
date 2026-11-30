import '../../../../core/usecases/usecase.dart';
import '../entities/staff_detail_entities.dart';
import '../entities/staff_entities.dart';
import '../entities/staff_review_entities.dart';
import '../repositories/staff_repository.dart';
import '../repositories/staff_reviews_repository.dart';

/// One page of the clients, searched.
class GetStaffClientsUseCase implements UseCase<StaffRows<StaffClientRow>, StaffListQuery> {
  GetStaffClientsUseCase(this.repository);

  final StaffRepository repository;

  @override
  StaffResult<StaffRows<StaffClientRow>> call(StaffListQuery query) =>
      repository.clients(search: query.search.trim(), page: query.page);
}

/// One page of the occasions, searched.
class GetStaffEventsUseCase implements UseCase<StaffRows<StaffEventRow>, StaffListQuery> {
  GetStaffEventsUseCase(this.repository);

  final StaffRepository repository;

  @override
  StaffResult<StaffRows<StaffEventRow>> call(StaffListQuery query) =>
      repository.events(search: query.search.trim(), page: query.page);
}

class GetStaffClientUseCase implements UseCase<StaffClientDetail, int> {
  GetStaffClientUseCase(this.repository);

  final StaffRepository repository;

  @override
  StaffResult<StaffClientDetail> call(int id) => repository.client(id);
}

class GetStaffEventUseCase implements UseCase<StaffEventDetail, int> {
  GetStaffEventUseCase(this.repository);

  final StaffRepository repository;

  @override
  StaffResult<StaffEventDetail> call(int id) => repository.event(id);
}

/// Suspends or reinstates an institution, decides on its edits, sets its
/// discount or adds credits. Answers with the file as it now stands.
class ChangeStaffInstitutionUseCase implements UseCase<StaffInstitution, StaffInstitutionChange> {
  ChangeStaffInstitutionUseCase(this.repository);

  final StaffReviewsRepository repository;

  @override
  StaffResult<StaffInstitution> call(StaffInstitutionChange change) => repository.changeInstitution(change);
}

/// The full document number, asked for on purpose: the server records who
/// asked, and the phone shows it without keeping it.
class RevealStaffIdentityNumberUseCase implements UseCase<String, int> {
  RevealStaffIdentityNumberUseCase(this.repository);

  final StaffReviewsRepository repository;

  @override
  StaffResult<String> call(int id) => repository.revealIdentityNumber(id);
}
