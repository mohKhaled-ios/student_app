// ════════════════════════════════════════════════════
//  main.dart - نقطة الدخول الرئيسية للتطبيق
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:student_app/core/di/injection_container.dart';
import 'package:student_app/core/theme/app_theme.dart';
import 'package:student_app/presentation/cubits/auth/auth_cubit.dart';
import 'package:student_app/presentation/cubits/theme/theme_cubit.dart';
import 'package:student_app/presentation/pages/auth/login_page.dart';
import 'package:student_app/presentation/pages/home/home_page.dart';
import 'package:student_app/presentation/pages/materials/subject_detail_page.dart';
import 'package:student_app/presentation/pages/profile/profile_page.dart';

import 'package:student_app/data/models/subject_model.dart';
import 'package:student_app/presentation/pages/setting/settings_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await initDependencies();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()..loadTheme()),
        BlocProvider<AuthCubit>(create: (_) => sl<AuthCubit>()..checkAuth()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'نظام إدارة المدرسة',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            builder: EasyLoading.init(),
            initialRoute: '/',
            onGenerateRoute: _generateRoute,
          );
        },
      ),
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _buildRoute(
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              if (state is AuthAuthenticated) {
                return const HomePage();
              }
              return const LoginPage();
            },
          ),
        );
      case '/login':
        return _buildRoute(const LoginPage());
      case '/home':
        return _buildRoute(const HomePage());
      case '/profile':
        return _buildRoute(const ProfilePage());
      case '/settings':
        return _buildRoute(const SettingsPage());
      case '/subject-detail':
        final subject = settings.arguments as SubjectModel;
        return _buildRoute(SubjectDetailPage(subject: subject));
      default:
        return _buildRoute(const LoginPage());
    }
  }

  MaterialPageRoute _buildRoute(Widget child) {
    return MaterialPageRoute(builder: (_) => child);
  }
}
