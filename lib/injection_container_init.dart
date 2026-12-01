part of 'injection_container.dart';

/// [pushAvailable] is false when Firebase failed to start (see main.dart).
Future<void> init({bool pushAvailable = true}) async {
  //! ========== External Dependencies ==========
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton<InternetConnection>(InternetConnection.new);

  //! ========== Core ==========
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectionChecker: sl()),
  );

  // Secure Storage (encrypted tokens & Hive cache) — must init before Dio
  final secureStorage = SecureStorageService();
  await secureStorage.init();
  sl.registerLazySingleton(() => secureStorage);

  // SharedPref Controller (non-sensitive flags only)
  await SharedPrefController().initPreferences();

  // Dio & API Consumer
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => AppIntercepters());
  sl.registerLazySingleton(() => AuthInterceptor(
        secureStorage: sl(),
        onUnauthenticated: () => sl<AuthCubit>().forceLogout(),
      ));
  sl.registerLazySingleton(() => LogInterceptor(
        request: true,
        requestBody: true,
        requestHeader: true,
        responseBody: true,
        responseHeader: true,
        error: true,
      ));
  sl.registerLazySingleton<ApiConsumer>(
    () => DioConsumer(client: sl()),
  );

  // Device Security Service (root/jailbreak detection)
  sl.registerLazySingleton(() => DeviceSecurityService());

  //! ========== AUTHENTICATION FEATURE ==========
  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiConsumer: sl()),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      sharedPrefController: SharedPrefController(),
    ),
  );

  // Cubit — singleton so AuthInterceptor.forceLogout() reaches the same
  // instance the UI is observing (factory would create a throw-away cubit
  // per resolution and silently drop logout signals).
  sl.registerLazySingleton(
    () => AuthCubit(authRepository: sl(), fcmService: sl<FcmService>()),
  );

  //! ========== HOME FEATURE ==========
  registerHomeModule(sl);

  //! ========== NOTIFICATIONS (client in-app inbox) ==========
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSourceImpl(apiConsumer: sl()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetNotificationsUseCase(sl()));
  sl.registerLazySingleton(() => MarkNotificationReadUseCase(sl()));
  sl.registerFactory(
    () => NotificationsCubit(getNotifications: sl(), markReadUseCase: sl()),
  );

  //! ========== EXPLORE (browse without account) ==========
  sl.registerLazySingleton<ExploreRemoteDataSource>(
    () => ExploreRemoteDataSourceImpl(apiConsumer: sl()),
  );
  sl.registerLazySingleton<ExploreRepository>(
    () => ExploreRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetOccasionGroupsUseCase(sl()));
  sl.registerLazySingleton(() => GetPublicTemplatesUseCase(sl()));
  // Explore → sign-up → wizard hand-off (in memory, consumed once).
  sl.registerLazySingleton(() => PendingWizardIntentService());
  sl.registerFactory(
    () => ExploreCubit(
      getOccasionGroupsUseCase: sl(),
      getPublicTemplatesUseCase: sl(),
    ),
  );

  //! ========== EVENTS FEATURE ==========
  registerEventsModule(sl);
  registerMyPaymentsModule(sl);

  //! ========== SCANNER FEATURE (offline door) ==========
  // One SQLite file for door packs, door check-ins and queued writes; the
  // background sync task opens the same file from its own isolate.
  final offlineDb = await OfflineDatabase.shared();
  sl.registerLazySingleton<DoorStore>(() => SqliteDoorStore(offlineDb));

  // Door calls carry the client token, or a paired phone's / scanner
  // account's own token; never the app's AuthInterceptor (no forced logout).
  sl.registerLazySingleton<DoorRemoteDataSource>(
    () => DoorRemoteDataSource(DoorHttp(tokenFor: (s) => DoorSessionManager.tokenFor(secureStorage, s))),
  );
  sl.registerLazySingleton<DoorSessionManager>(
    () => DoorSessionManager(store: sl(), remote: sl(), secure: secureStorage),
  );
  sl.registerLazySingleton<DoorEngine>(
    () => DoorEngine(
      store: sl(),
      remote: sl(),
      connectivity: sl<InternetConnection>()
          .onStatusChange
          .map((s) => s == InternetStatus.connected),
      onQueued: BackgroundSync.scheduleSoon,
      keepAlive: AndroidHubService(),
    ),
  );

  // Writes made offline elsewhere in the app (sent when the connection returns).
  sl.registerLazySingleton<PendingActionsQueue>(
    () => PendingActionsQueue(database: OfflineDatabase.shared, token: secureStorage.getToken)
      ..onQueued = BackgroundSync.scheduleSoon,
  );

  // Repositories
  sl.registerLazySingleton<ScannerRepository>(
    () => ScannerRepositoryImpl(engine: sl()),
  );
  sl.registerLazySingleton<DoorAdminRepository>(
    () => DoorAdminRepositoryImpl(remote: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => ScanQrCodeUseCase(sl()));
  sl.registerLazySingleton(() => CheckInGuestUseCase(sl()));
  sl.registerLazySingleton(() => GetGuestListUseCase(sl()));

  // Cubit
  sl.registerFactory(
    () => ScannerCubit(
      repository: sl(),
      scanQrCodeUseCase: sl(),
      checkInGuestUseCase: sl(),
      getGuestListUseCase: sl(),
    ),
  );

  //! ========== INSTITUTION FEATURE ==========
  sl.registerLazySingleton<InstitutionRemoteDataSource>(
    () => InstitutionRemoteDataSourceImpl(apiConsumer: sl()),
  );
  sl.registerLazySingleton<InstitutionRepository>(
    () => InstitutionRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerFactory(() => InstitutionCubit(repository: sl()));
  sl.registerFactory(() => InstitutionTeamCubit(repository: sl()));
  sl.registerFactory(() => InstitutionCreditsCubit(repository: sl()));

  registerIdentityModule(sl);

  registerPaymentModule(sl);
  registerGuestGroupsModule(sl);
  registerStaffModule(sl);

  //! ========== SETTINGS FEATURE ==========
  // Cubit (no data/domain layer - simple local settings)
  sl.registerFactory(() => SettingsCubit(sl()));

  // Profile Cubit
  sl.registerFactory(
    () => ProfileCubit(authRepository: sl()),
  );

  //! ========== PUSH NOTIFICATIONS (FCM) ==========
  // Singleton — initialize() is called from main.dart after Firebase.initializeApp
  sl.registerLazySingleton<FcmService>(
    () => FcmService(available: pushAvailable),
  );

  //! ========== AI DESIGN STUDIO ==========
  sl.registerLazySingleton<AiDesignRepository>(
    () => AiDesignRepository(sl<EventWizardApiService>()),
  );
  // AiDesignCubit is registered per-page (needs eventId + eventTypeId at runtime)
  // — instantiated directly in AppRoutes with GetIt.I<AiDesignRepository>()

  registerInvitationModule(sl);
}
