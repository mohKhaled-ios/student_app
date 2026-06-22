// // ════════════════════════════════════════════════════
// //  injection_container.dart
// //  Dependency Injection باستخدام GetIt
// //  ترتيب التسجيل:
// //  1. External (Hive, Dio, SecureStorage)
// //  2. Datasources
// //  3. Repositories
// //  4. Cubits
// // ════════════════════════════════════════════════════

// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:get_it/get_it.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// // Core
// import '../network/dio_client.dart';
// import '../network/network_checker.dart';

// // Models
// import '../../data/models/user_model.dart';
// import '../../data/models/subject_model.dart';
// import '../../data/models/grade_model.dart';
// import '../../data/models/attendance_model.dart';
// import '../../data/models/exam_model.dart';
// import '../../data/models/notification_model.dart';
// import '../../data/models/message_model.dart';

// // Datasources
// import '../../data/datasources/local/local_datasource.dart';
// import '../../data/datasources/remote/auth_remote_datasource.dart';
// import '../../data/datasources/remote/grades_remote_datasource.dart';
// import '../../data/datasources/remote/attendance_remote_datasource.dart';
// import '../../data/datasources/remote/subjects_remote_datasource.dart';
// import '../../data/datasources/remote/exams_remote_datasource.dart';
// import '../../data/datasources/remote/notifications_remote_datasource.dart';
// import '../../data/datasources/remote/chat_remote_datasource.dart';

// // Repositories
// import '../../data/repositories/auth_repository_impl.dart';
// import '../../data/repositories/grades_repository_impl.dart';
// import '../../data/repositories/attendance_repository_impl.dart';
// import '../../data/repositories/subjects_repository_impl.dart';
// import '../../data/repositories/exams_repository_impl.dart';
// import '../../data/repositories/notifications_repository_impl.dart';
// import '../../data/repositories/chat_repository_impl.dart';
// import '../../domain/repositories/auth_repository.dart';
// import '../../domain/repositories/grades_repository.dart';
// import '../../domain/repositories/attendance_repository.dart';
// import '../../domain/repositories/subjects_repository.dart';
// import '../../domain/repositories/exams_repository.dart';
// import '../../domain/repositories/notifications_repository.dart';
// import '../../domain/repositories/chat_repository.dart';

// // Cubits
// import '../../presentation/cubits/auth/auth_cubit.dart';
// import '../../presentation/cubits/grades/grades_cubit.dart';
// import '../../presentation/cubits/attendance/attendance_cubit.dart';
// import '../../presentation/cubits/exams/exams_cubit.dart';
// import '../../presentation/cubits/notifications/notifications_cubit.dart';
// import '../../presentation/cubits/chat/chat_cubit.dart';
// import '../../presentation/cubits/theme/theme_cubit.dart';

// import '../constants/app_constants.dart';

// final sl = GetIt.instance;

// Future<void> initDependencies() async {
//   // ══════════════════════════════════════
//   //  1. EXTERNAL DEPENDENCIES
//   // ══════════════════════════════════════

//   // Secure Storage
//   const secureStorage = FlutterSecureStorage();
//   sl.registerSingleton<FlutterSecureStorage>(secureStorage);

//   // Shared Preferences
//   final prefs = await SharedPreferences.getInstance();
//   sl.registerSingleton<SharedPreferences>(prefs);

//   // Connectivity
//   sl.registerLazySingleton<Connectivity>(() => Connectivity());

//   // ══════════════════════════════════════
//   //  2. HIVE BOXES
//   // ══════════════════════════════════════

//   // Register Adapters
//   if (!Hive.isAdapterRegistered(AppConstants.userTypeId)) {
//     Hive.registerAdapter(UserModelAdapter());
//   }
//   if (!Hive.isAdapterRegistered(AppConstants.subjectTypeId)) {
//     Hive.registerAdapter(SubjectModelAdapter());
//   }
//   if (!Hive.isAdapterRegistered(AppConstants.gradeTypeId)) {
//     Hive.registerAdapter(GradeModelAdapter());
//   }
//   if (!Hive.isAdapterRegistered(AppConstants.attendanceTypeId)) {
//     Hive.registerAdapter(AttendanceModelAdapter());
//   }
//   if (!Hive.isAdapterRegistered(AppConstants.examTypeId)) {
//     Hive.registerAdapter(ExamModelAdapter());
//   }
//   if (!Hive.isAdapterRegistered(AppConstants.notifTypeId)) {
//     Hive.registerAdapter(NotificationModelAdapter());
//   }
//   if (!Hive.isAdapterRegistered(AppConstants.messageTypeId)) {
//     Hive.registerAdapter(MessageModelAdapter());
//   }

//   // Open Boxes
//   await Hive.openBox<UserModel>(AppConstants.userBox);
//   await Hive.openBox<SubjectModel>(AppConstants.subjectsBox);
//   await Hive.openBox<GradeModel>(AppConstants.gradesBox);
//   await Hive.openBox<AttendanceModel>(AppConstants.attendanceBox);
//   await Hive.openBox<ExamModel>(AppConstants.examsBox);
//   await Hive.openBox<NotificationModel>(AppConstants.notifBox);
//   await Hive.openBox<MessageModel>(AppConstants.chatBox);
//   await Hive.openBox(AppConstants.settingsBox);

//   // ══════════════════════════════════════
//   //  3. NETWORK
//   // ══════════════════════════════════════

//   sl.registerLazySingleton<NetworkChecker>(
//     () => NetworkCheckerImpl(sl<Connectivity>()),
//   );

//   sl.registerLazySingleton<DioClient>(
//     () => DioClient(sl<FlutterSecureStorage>()),
//   );

//   // ══════════════════════════════════════
//   //  4. LOCAL DATASOURCE (Hive)
//   // ══════════════════════════════════════

//   sl.registerLazySingleton<LocalDatasource>(
//     () => LocalDatasource(sl<FlutterSecureStorage>()),
//   );

//   // ══════════════════════════════════════
//   //  5. REMOTE DATASOURCES
//   // ══════════════════════════════════════

//   sl.registerLazySingleton<AuthRemoteDatasource>(
//     () => AuthRemoteDatasourceImpl(sl<DioClient>()),
//   );
//   sl.registerLazySingleton<GradesRemoteDatasource>(
//     () => GradesRemoteDatasourceImpl(sl<DioClient>()),
//   );
//   sl.registerLazySingleton<AttendanceRemoteDatasource>(
//     () => AttendanceRemoteDatasourceImpl(sl<DioClient>()),
//   );
//   sl.registerLazySingleton<SubjectsRemoteDatasource>(
//     () => SubjectsRemoteDatasourceImpl(sl<DioClient>()),
//   );
//   sl.registerLazySingleton<ExamsRemoteDatasource>(
//     () => ExamsRemoteDatasourceImpl(sl<DioClient>()),
//   );
//   sl.registerLazySingleton<NotificationsRemoteDatasource>(
//     () => NotificationsRemoteDatasourceImpl(sl<DioClient>()),
//   );
//   sl.registerLazySingleton<ChatRemoteDatasource>(
//     () => ChatRemoteDatasourceImpl(sl<DioClient>()),
//   );

//   // ══════════════════════════════════════
//   //  6. REPOSITORIES
//   // ══════════════════════════════════════

//   sl.registerLazySingleton<AuthRepository>(
//     () => AuthRepositoryImpl(
//       remote: sl<AuthRemoteDatasource>(),
//       local: sl<LocalDatasource>(),
//       networkChecker: sl<NetworkChecker>(),
//     ),
//   );
//   sl.registerLazySingleton<GradesRepository>(
//     () => GradesRepositoryImpl(
//       remote: sl<GradesRemoteDatasource>(),
//       local: sl<LocalDatasource>(),
//       networkChecker: sl<NetworkChecker>(),
//     ),
//   );
//   sl.registerLazySingleton<AttendanceRepository>(
//     () => AttendanceRepositoryImpl(
//       remote: sl<AttendanceRemoteDatasource>(),
//       local: sl<LocalDatasource>(),
//       networkChecker: sl<NetworkChecker>(),
//     ),
//   );
//   sl.registerLazySingleton<SubjectsRepository>(
//     () => SubjectsRepositoryImpl(
//       remote: sl<SubjectsRemoteDatasource>(),
//       local: sl<LocalDatasource>(),
//       networkChecker: sl<NetworkChecker>(),
//     ),
//   );
//   sl.registerLazySingleton<ExamsRepository>(
//     () => ExamsRepositoryImpl(
//       remote: sl<ExamsRemoteDatasource>(),
//       local: sl<LocalDatasource>(),
//       networkChecker: sl<NetworkChecker>(),
//     ),
//   );
//   sl.registerLazySingleton<NotificationsRepository>(
//     () => NotificationsRepositoryImpl(
//       remote: sl<NotificationsRemoteDatasource>(),
//       local: sl<LocalDatasource>(),
//       networkChecker: sl<NetworkChecker>(),
//     ),
//   );
//   sl.registerLazySingleton<ChatRepository>(
//     () => ChatRepositoryImpl(
//       remote: sl<ChatRemoteDatasource>(),
//       local: sl<LocalDatasource>(),
//       networkChecker: sl<NetworkChecker>(),
//     ),
//   );

//   // ══════════════════════════════════════
//   //  7. CUBITS (registerFactory → instance جديدة في كل مرة)
//   // ══════════════════════════════════════

//   sl.registerFactory<ThemeCubit>(() => ThemeCubit(sl<LocalDatasource>()));
//   sl.registerFactory<AuthCubit>(() => AuthCubit(sl<AuthRepository>()));
//   sl.registerFactory<GradesCubit>(() => GradesCubit(sl<GradesRepository>()));
//   sl.registerFactory<AttendanceCubit>(
//     () => AttendanceCubit(sl<AttendanceRepository>()),
//   );
//   sl.registerFactory<ExamsCubit>(() => ExamsCubit(sl<ExamsRepository>()));
//   sl.registerFactory<NotificationsCubit>(
//     () => NotificationsCubit(sl<NotificationsRepository>()),
//   );
//   sl.registerFactory<ChatCubit>(() => ChatCubit(sl<ChatRepository>()));
// }
// ════════════════════════════════════════════════════
//  injection_container.dart
//  Dependency Injection باستخدام GetIt
//  ترتيب التسجيل:
//  1. External (Hive, Dio, SecureStorage)
//  2. Datasources
//  3. Repositories
//  4. Cubits
// ════════════════════════════════════════════════════

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Core
import '../network/dio_client.dart';
import '../network/network_checker.dart';

// Models
import '../../data/models/user_model.dart';
import '../../data/models/subject_model.dart';
import '../../data/models/grade_model.dart';
import '../../data/models/attendance_model.dart';
import '../../data/models/exam_model.dart';
import '../../data/models/notification_model.dart';
import '../../data/models/message_model.dart';

// Datasources
import '../../data/datasources/local/local_datasource.dart';
import '../../data/datasources/remote/auth_remote_datasource.dart';
import '../../data/datasources/remote/grades_remote_datasource.dart';
import '../../data/datasources/remote/attendance_remote_datasource.dart';
import '../../data/datasources/remote/subjects_remote_datasource.dart';
import '../../data/datasources/remote/exams_remote_datasource.dart';
import '../../data/datasources/remote/notifications_remote_datasource.dart';
import '../../data/datasources/remote/chat_remote_datasource.dart';

// Repositories
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/grades_repository_impl.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../data/repositories/subjects_repository_impl.dart';
import '../../data/repositories/exams_repository_impl.dart';
import '../../data/repositories/notifications_repository_impl.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/grades_repository.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../../domain/repositories/exams_repository.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../../domain/repositories/chat_repository.dart';

// Cubits
import '../../presentation/cubits/auth/auth_cubit.dart';
import '../../presentation/cubits/grades/grades_cubit.dart';
import '../../presentation/cubits/attendance/attendance_cubit.dart';
import '../../presentation/cubits/exams/exams_cubit.dart';
import '../../presentation/cubits/notifications/notifications_cubit.dart';
import '../../presentation/cubits/chat/chat_cubit.dart';
import '../../presentation/cubits/theme/theme_cubit.dart';

import '../constants/app_constants.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ══════════════════════════════════════
  //  1. EXTERNAL DEPENDENCIES
  // ══════════════════════════════════════

  // Secure Storage
  const secureStorage = FlutterSecureStorage();
  sl.registerSingleton<FlutterSecureStorage>(secureStorage);

  // Shared Preferences
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // Connectivity
  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  // ══════════════════════════════════════
  //  2. HIVE BOXES
  // ══════════════════════════════════════

  // Register Adapters
  if (!Hive.isAdapterRegistered(AppConstants.userTypeId)) {
    Hive.registerAdapter(UserModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppConstants.subjectTypeId)) {
    Hive.registerAdapter(SubjectModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppConstants.gradeTypeId)) {
    Hive.registerAdapter(GradeModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppConstants.attendanceTypeId)) {
    Hive.registerAdapter(AttendanceModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppConstants.examTypeId)) {
    Hive.registerAdapter(ExamModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppConstants.notifTypeId)) {
    Hive.registerAdapter(NotificationModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppConstants.messageTypeId)) {
    Hive.registerAdapter(MessageModelAdapter());
  }

  // Open Boxes
  await Hive.openBox<UserModel>(AppConstants.userBox);
  await Hive.openBox<SubjectModel>(AppConstants.subjectsBox);
  await Hive.openBox<GradeModel>(AppConstants.gradesBox);
  await Hive.openBox<AttendanceModel>(AppConstants.attendanceBox);
  await Hive.openBox<ExamModel>(AppConstants.examsBox);
  await Hive.openBox<NotificationModel>(AppConstants.notifBox);
  await Hive.openBox<MessageModel>(AppConstants.chatBox);
  await Hive.openBox(AppConstants.settingsBox);

  // ══════════════════════════════════════
  //  3. NETWORK
  // ══════════════════════════════════════

  sl.registerLazySingleton<NetworkChecker>(
    () => NetworkCheckerImpl(sl<Connectivity>()),
  );

  sl.registerLazySingleton<DioClient>(
    () => DioClient(sl<FlutterSecureStorage>()),
  );

  // ══════════════════════════════════════
  //  4. LOCAL DATASOURCE (Hive)
  // ══════════════════════════════════════

  sl.registerLazySingleton<LocalDatasource>(
    () => LocalDatasource(sl<FlutterSecureStorage>()),
  );

  // ══════════════════════════════════════
  //  5. REMOTE DATASOURCES
  // ══════════════════════════════════════

  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<GradesRemoteDatasource>(
    () => GradesRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<AttendanceRemoteDatasource>(
    () => AttendanceRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<SubjectsRemoteDatasource>(
    () => SubjectsRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<ExamsRemoteDatasource>(
    () => ExamsRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<NotificationsRemoteDatasource>(
    () => NotificationsRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<ChatRemoteDatasource>(
    () => ChatRemoteDatasourceImpl(sl<DioClient>()),
  );

  // ══════════════════════════════════════
  //  6. REPOSITORIES
  // ══════════════════════════════════════

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: sl<AuthRemoteDatasource>(),
      local: sl<LocalDatasource>(),
      networkChecker: sl<NetworkChecker>(),
    ),
  );
  sl.registerLazySingleton<GradesRepository>(
    () => GradesRepositoryImpl(
      remote: sl<GradesRemoteDatasource>(),
      local: sl<LocalDatasource>(),
      networkChecker: sl<NetworkChecker>(),
    ),
  );
  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(
      remote: sl<AttendanceRemoteDatasource>(),
      local: sl<LocalDatasource>(),
      networkChecker: sl<NetworkChecker>(),
    ),
  );
  sl.registerLazySingleton<SubjectsRepository>(
    () => SubjectsRepositoryImpl(
      remote: sl<SubjectsRemoteDatasource>(),
      local: sl<LocalDatasource>(),
      networkChecker: sl<NetworkChecker>(),
    ),
  );
  sl.registerLazySingleton<ExamsRepository>(
    () => ExamsRepositoryImpl(
      remote: sl<ExamsRemoteDatasource>(),
      local: sl<LocalDatasource>(),
      networkChecker: sl<NetworkChecker>(),
    ),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(
      remote: sl<NotificationsRemoteDatasource>(),
      local: sl<LocalDatasource>(),
      networkChecker: sl<NetworkChecker>(),
    ),
  );
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      remote: sl<ChatRemoteDatasource>(),
      local: sl<LocalDatasource>(),
      networkChecker: sl<NetworkChecker>(),
    ),
  );

  // ══════════════════════════════════════
  //  7. CUBITS (registerFactory → instance جديدة في كل مرة)
  // ══════════════════════════════════════

  sl.registerFactory<ThemeCubit>(() => ThemeCubit(sl<LocalDatasource>()));
  sl.registerFactory<AuthCubit>(() => AuthCubit(sl<AuthRepository>()));
  sl.registerFactory<GradesCubit>(() => GradesCubit(sl<GradesRepository>()));
  sl.registerFactory<AttendanceCubit>(
    () => AttendanceCubit(sl<AttendanceRepository>()),
  );
  sl.registerFactory<ExamsCubit>(() => ExamsCubit(sl<ExamsRepository>()));
  sl.registerFactory<NotificationsCubit>(
    () => NotificationsCubit(sl<NotificationsRepository>()),
  );
  sl.registerFactory<ChatCubit>(() => ChatCubit(sl<ChatRepository>()));
}
