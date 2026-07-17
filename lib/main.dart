import 'package:drift_app/features/auth/presentation/cubit/email_link_auth_cubit.dart';
import 'package:drift_app/features/auth/presentation/pages/email_link_auth_page.dart';
import 'package:drift_app/features/profile/presentation/pages/history_page.dart';
import 'package:drift_app/shared/widgets/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'firebase_options.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/google_auth_cubit.dart';
import 'features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/auth/presentation/pages/sign_up_page.dart';
import 'features/auth/presentation/pages/forgot_password_page.dart';
import 'features/map/presentation/pages/map_page.dart';
import 'features/profile/presentation/cubit/profile_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initDependencies();
  runApp(const DriftApp());
}

class DriftApp extends StatelessWidget {
  const DriftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeCubit>()),
        BlocProvider(create: (_) => sl<AuthCubit>()),
        BlocProvider(create: (_) => sl<GoogleAuthCubit>()),
        BlocProvider(create: (_) => sl<ForgotPasswordCubit>()),
        BlocProvider(create: (_) => sl<EmailLinkAuthCubit>()),
        BlocProvider(create: (_) => sl<ProfileCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'Drift',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeState.themeMode,
            debugShowCheckedModeBanner: false,
            routes: {
              SignInPage.id: (_) => const SignInPage(),
              SignUpPage.id: (_) => const SignUpPage(),
              ForgotPasswordPage.id: (_) => const ForgotPasswordPage(),
              MapPage.id: (_) => const MapPage(),
              HistoryPage.id: (_) => const HistoryPage(),
              EmailLinkAuthPage.id: (_) => const EmailLinkAuthPage()
            },
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}
