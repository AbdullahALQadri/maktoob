import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/event_type_fields.dart';
import '../../domain/entities/extra_service.dart';
import '../../domain/entities/guest_info.dart';
import '../../domain/entities/template_venue.dart';
import '../entities/wizard_results.dart';

typedef WizardResult<T> = Future<Either<Failure, T>>;

/// Everything the event wizard asks the server, step by step.
abstract class EventWizardRepository {
  WizardResult<WizardCatalogue> catalogue();
  WizardResult<List<DesignTemplate>> templates(int eventTypeId);
  WizardResult<List<EventTypeFormField>> typeFields(int eventTypeId);

  /// Creates the draft event and returns its id.
  WizardResult<int> createDraft({int? eventTypeId, String? customTypeName, int? templateId, int? institutionId});
  WizardResult<WizardDraft> draft(int eventId);
  WizardResult<Unit> saveDetails(int eventId, WizardDetails details);

  /// The whole list: a guest left out is removed there too.
  WizardResult<Unit> saveGuests(int eventId, List<GuestInfo> guests);

  WizardResult<String?> editorUrl(int eventId);
  WizardResult<String?> designUrl(int eventId);

  WizardResult<Unit> saveInvitationConfig(int eventId, WizardInvitationConfig config);
  WizardResult<List<ExtraService>> services(int eventId);

  /// [levels]: service id => the level picked for it.
  WizardResult<Unit> saveServices(int eventId, List<int> serviceIds, Map<String, int> levels);

  /// For a draft; with no [eventId], what the client can choose from before
  /// the draft exists.
  WizardResult<WizardPackages> packages(int? eventId, {int? institutionId});

  /// No package and not custom = clear the choice.
  WizardResult<Unit> selectPackage(int eventId, {int? packageId, bool custom = false, int? customInvitations});
  WizardResult<double?> customPackagePrice(int invitations);
  WizardResult<WizardInvoice> invoice(int eventId);

  WizardResult<WizardSaveResult> save(int eventId, {required bool asDraft});
  WizardResult<Unit> activate(int eventId);
}
