import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Core
import 'core/api/api_consumer.dart';
import 'core/api/app_interceptors.dart';
import 'core/api/auth_interceptor.dart';
import 'core/api/dio_consumer.dart';
import 'core/network/network_info.dart';
import 'core/services/security/device_security_service.dart';
import 'core/utils/storage/secure_storage_service.dart';
import 'core/utils/storage/shared_preferences.dart';

// Authentication Feature
import 'features/authentication/data/datasources/auth_remote_data_source.dart';
import 'features/authentication/data/repositories/auth_repository_impl.dart';
import 'features/authentication/domain/repositories/auth_repository.dart';
import 'features/authentication/presentation/cubit/auth_cubit.dart';

// Home Feature
import 'features/explore/data/datasources/explore_remote_data_source.dart';
import 'features/explore/data/repositories/explore_repository_impl.dart';
import 'features/explore/domain/repositories/explore_repository.dart';
import 'features/explore/domain/usecases/get_occasion_groups_usecase.dart';
import 'features/explore/domain/usecases/get_public_templates_usecase.dart';
import 'features/explore/presentation/cubit/explore_cubit.dart';
import 'core/services/pending_wizard_intent_service.dart';
import 'features/events/events_module.dart';
import 'features/payment/my_payments_module.dart';
import 'features/guest_groups/guest_groups_module.dart';
import 'features/home/home_module.dart';
import 'features/staff/staff_module.dart';

// Events Feature


// Scanner Feature (the offline door)
import 'core/offline/android_hub_service.dart';
import 'core/offline/background_sync.dart';
import 'core/offline/offline_database.dart';
import 'core/offline/pending_actions_queue.dart';
import 'features/scanner/data/datasources/door_remote_data_source.dart';
import 'features/scanner/data/datasources/door_store.dart';
import 'features/scanner/data/door_engine.dart';
import 'features/scanner/data/door_session_manager.dart';
import 'features/scanner/data/repositories/door_admin_repository_impl.dart';
import 'features/scanner/data/repositories/scanner_repository_impl.dart';
import 'features/scanner/domain/repositories/door_admin_repository.dart';
import 'features/scanner/domain/repositories/scanner_repository.dart';
import 'features/scanner/domain/usecases/check_in_guest_usecase.dart';
import 'features/scanner/domain/usecases/get_guest_list_usecase.dart';
import 'features/scanner/domain/usecases/scan_qr_code_usecase.dart';
import 'features/scanner/presentation/cubit/scanner_cubit.dart';

// Payment Feature
import 'features/payment/payment_module.dart';

// Settings Feature
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/settings/presentation/cubit/profile_cubit.dart';

// AI Design Studio
import 'features/ai_design/data/repositories/ai_design_repository.dart';

// Push Notifications (FCM)
import 'core/services/fcm_service.dart';

import 'features/invitation/invitation_module.dart';
import 'core/api/event_wizard_api_service.dart';
import 'features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'features/notifications/data/repositories/notifications_repository_impl.dart';
import 'features/notifications/domain/repositories/notifications_repository.dart';
import 'features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'features/notifications/presentation/cubit/notifications_cubit.dart';
import 'features/identity/identity_module.dart';
import 'features/institution/data/datasources/institution_remote_data_source.dart';
import 'features/institution/data/repositories/institution_repository_impl.dart';
import 'features/institution/domain/repositories/institution_repository.dart';
import 'features/institution/presentation/cubit/institution_cubit.dart';

part 'injection_container_init.dart';

final GetIt sl = GetIt.instance;
