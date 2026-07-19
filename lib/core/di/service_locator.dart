import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/compliance/data/datasources/compliance_remote_data_source.dart';
import '../../features/compliance/data/repositories/compliance_repository_impl.dart';
import '../../features/compliance/domain/repositories/compliance_repository.dart';
import '../../features/compliance/domain/usecases/get_compliance_by_date_usecase.dart';
import '../../features/compliance/domain/usecases/record_dose_usecase.dart';
import '../../features/pharmacy/data/datasources/pharmacy_remote_data_source.dart';
import '../../features/pharmacy/data/repositories/pharmacy_repository_impl.dart';
import '../../features/pharmacy/domain/repositories/pharmacy_repository.dart';
import '../../features/pharmacy/domain/usecases/add_pharmacy_usecase.dart';
import '../../features/pharmacy/domain/usecases/delete_pharmacy_usecase.dart';
import '../../features/pharmacy/domain/usecases/get_pharmacies_usecase.dart';
import '../../features/pharmacy/domain/usecases/update_pharmacy_usecase.dart';
import '../../features/pharmacy/presentation/cubit/pharmacy_cubit.dart';
import '../../features/pharmacy/presentation/pages/add_pharmacy_page.dart';
import '../../features/pharmacy/presentation/pages/all_pharmacies_page.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/check_auth_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/main/presentation/pages/main_layout.dart';
import '../../features/medicines/data/datasources/medicine_local_data_source.dart';
import '../../features/medicines/data/datasources/medicine_remote_data_source.dart';
import '../../features/medicines/data/repositories/medicine_repository_impl.dart';
import '../../features/medicines/domain/repositories/medicine_repository.dart';
import '../../features/medicines/domain/usecases/add_medicine_usecase.dart';
import '../../features/medicines/domain/usecases/delete_medicine_usecase.dart';
import '../../features/medicines/domain/usecases/get_medicines_usecase.dart';
import '../../features/medicines/domain/usecases/toggle_medicine_active_usecase.dart';
import '../../features/medicines/domain/usecases/update_medicine_usecase.dart';
import '../../features/medicines/presentation/cubit/medicine_cubit.dart';
import '../../features/medicines/presentation/pages/add_medicine_page.dart';
import '../../features/medicines/presentation/pages/all_medicines_page.dart';
import '../../features/profile/presentation/pages/dose_awareness_detail_page.dart';
import '../../features/profile/presentation/pages/health_tips_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/settings/presentation/pages/app_preferences_page.dart';
import '../../features/settings/presentation/pages/emergency_contacts_page.dart';
import '../../features/settings/presentation/pages/notifications_settings_page.dart';
import '../../features/settings/presentation/pages/privacy_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../router/app_router.dart';
import '../router/route_names.dart';
import '../services/api_client.dart';
import '../services/firestore_service.dart';
import '../services/internet_connection_service.dart';
import '../services/local_storage.dart';
import '../services/localization_service.dart';
import '../services/logger_service.dart';
import '../services/notification_service.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton<LocalizationService>(() => LocalizationService());
  sl.registerLazySingleton<LoggerService>(() => LoggerService());
  await sl<LocalizationService>().init();
  await NotificationService.initialize();

  await Firebase.initializeApp();
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  sl.registerLazySingleton<http.Client>(() => http.Client());
  sl.registerLazySingleton<ApiClient>(() => ApiClient(client: sl()));

  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  sl.registerLazySingleton<LocalStorageService>(
    () => LocalStorageService(prefs: sl()),
  );

  sl.registerLazySingleton<FirestoreService>(
    () => FirestoreService(firestore: sl()),
  );

  final internetService = InternetConnectionService();
  internetService.start();
  sl.registerLazySingleton<InternetConnectionService>(() => internetService);

  _registerAuthDependencies();
  _registerMedicineDependencies();
  _registerComplianceDependencies();
  _registerPharmacyDependencies();
  _registerDefaultRoute();
}

void _registerAuthDependencies() {
  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(sl(), sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSource(sl()),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUseCase(sl()));
  sl.registerLazySingleton(() => CheckAuthUseCase(sl()));

  // Cubit
  sl.registerLazySingleton(
    () => AuthCubit(
      loginUseCase: sl(),
      registerUseCase: sl(),
      signOutUseCase: sl(),
      checkAuthUseCase: sl(),
    ),
  );
}

void _registerMedicineDependencies() {
  sl.registerLazySingleton<MedicineRemoteDataSource>(
    () => MedicineRemoteDataSource(
      sl(),
      sl(),
    ),
  );
  sl.registerLazySingleton<MedicineLocalDataSource>(
    () => MedicineLocalDataSource(sl()),
  );
  sl.registerLazySingleton<MedicineRepository>(
    () => MedicineRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      logger: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetMedicinesUseCase(sl()));
  sl.registerLazySingleton(() => AddMedicineUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMedicineUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMedicineUseCase(sl()));
  sl.registerLazySingleton(() => ToggleMedicineActiveUseCase(sl()));

  sl.registerLazySingleton<MedicineCubit>(
    () {
      final authState = sl<AuthCubit>().state;
      final uid = authState.user?.id ?? sl<FirebaseAuth>().currentUser?.uid ?? '';
      return MedicineCubit(
        userId: uid,
        getMedicinesUseCase: sl(),
        addMedicineUseCase: sl(),
        updateMedicineUseCase: sl(),
        deleteMedicineUseCase: sl(),
        toggleMedicineActiveUseCase: sl(),
        recordDoseUseCase: sl(),
      );
    },
  );
}

void _registerComplianceDependencies() {
  sl.registerLazySingleton<ComplianceRemoteDataSource>(
    () => ComplianceRemoteDataSource(sl(), sl()),
  );
  sl.registerLazySingleton<ComplianceRepository>(
    () => ComplianceRepositoryImpl(
      remoteDataSource: sl(),
      logger: sl(),
    ),
  );
  sl.registerLazySingleton(() => RecordDoseUseCase(sl()));
  sl.registerLazySingleton(() => GetComplianceByDateUseCase(sl()));
}

void _registerPharmacyDependencies() {
  sl.registerLazySingleton<PharmacyRemoteDataSource>(
    () => PharmacyRemoteDataSource(sl(), sl()),
  );
  sl.registerLazySingleton<PharmacyRepository>(
    () => PharmacyRepositoryImpl(
      remoteDataSource: sl(),
      logger: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetPharmaciesUseCase(sl()));
  sl.registerLazySingleton(() => AddPharmacyUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePharmacyUseCase(sl()));
  sl.registerLazySingleton(() => DeletePharmacyUseCase(sl()));

  sl.registerLazySingleton<PharmacyCubit>(
    () {
      final authState = sl<AuthCubit>().state;
      final uid = authState.user?.id ?? sl<FirebaseAuth>().currentUser?.uid ?? '';
      return PharmacyCubit(
        userId: uid,
        getPharmaciesUseCase: sl(),
        addPharmacyUseCase: sl(),
        updatePharmacyUseCase: sl(),
        deletePharmacyUseCase: sl(),
      );
    },
  );
}

void _registerDefaultRoute() {
  AppRouter.register(RouteNames.splash, (ctx) => _authPageProvider(const SplashPage()));
  AppRouter.register(RouteNames.login, (ctx) => _authPageProvider(const LoginPage()));
  AppRouter.register(RouteNames.register, (ctx) => _authPageProvider(const RegisterPage()));
  AppRouter.register(RouteNames.main, (ctx) => _medicinePageProvider(const MainLayout()));
  AppRouter.register(RouteNames.addMedicine, (ctx) => _medicinePageProvider(const AddMedicinePage()));
  AppRouter.register(RouteNames.allMedicines, (ctx) => _medicinePageProvider(const AllMedicinesPage()));
  AppRouter.register(RouteNames.settings, (ctx) => _medicinePageProvider(_pharmacyPageProvider(const SettingsPage())));
  AppRouter.register(RouteNames.appPreferences, (ctx) => const AppPreferencesPage());
  AppRouter.register(
    RouteNames.emergencyContacts,
    (ctx) => _pharmacyPageProvider(const EmergencyContactsPage()),
  );
  AppRouter.register(
    RouteNames.notifications,
    (ctx) => const NotificationsSettingsPage(),
  );
  AppRouter.register(RouteNames.privacy, (ctx) => const PrivacyPage());
  AppRouter.register(RouteNames.profile, (ctx) => const ProfilePage());
  AppRouter.register(RouteNames.healthTips, (ctx) => const HealthTipsPage());
  AppRouter.register(
    RouteNames.doseAwarenessDetail,
    (ctx) => const DoseAwarenessDetailPage(),
  );
  AppRouter.register(RouteNames.reports, (ctx) => _medicinePageProvider(const ReportsPage()));
  AppRouter.register(RouteNames.addPharmacy, (ctx) => _pharmacyPageProvider(const AddPharmacyPage()));
  AppRouter.register(RouteNames.allPharmacies, (ctx) => _pharmacyPageProvider(const AllPharmaciesPage()));
  AppRouter.register(RouteNames.editProfile, (ctx) => const EditProfilePage());
}

BlocProvider<AuthCubit> _authPageProvider(Widget page) {
  return BlocProvider<AuthCubit>.value(
    value: sl<AuthCubit>(),
    child: page,
  );
}

BlocProvider<MedicineCubit> _medicinePageProvider(Widget page) {
  return BlocProvider<MedicineCubit>.value(
    value: sl<MedicineCubit>(),
    child: page,
  );
}

BlocProvider<PharmacyCubit> _pharmacyPageProvider(Widget page) {
  return BlocProvider<PharmacyCubit>.value(
    value: sl<PharmacyCubit>(),
    child: page,
  );
}
