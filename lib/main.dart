// import 'package:drift_app/features/profile/presentation/pages/history_page.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import 'core/di/injection.dart';
// import 'core/theme/app_theme.dart';
// import 'core/theme/theme_cubit.dart';
// import 'firebase_options.dart';
// import 'features/auth/presentation/cubit/auth_cubit.dart';
// import 'features/auth/presentation/cubit/google_auth_cubit.dart';
// import 'features/auth/presentation/cubit/forgot_password_cubit.dart';
// import 'features/auth/presentation/pages/sign_in_page.dart';
// import 'features/auth/presentation/pages/sign_up_page.dart';
// import 'features/auth/presentation/pages/forgot_password_page.dart';
// import 'features/map/presentation/pages/map_page.dart';
// import 'features/profile/presentation/cubit/profile_cubit.dart';
// import 'shared/services/presence_service.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   await initDependencies();
//   runApp(const DriftApp());
// }

// class DriftApp extends StatelessWidget {
//   const DriftApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (_) => sl<ThemeCubit>()),
//         BlocProvider(create: (_) => sl<AuthCubit>()),
//         BlocProvider(create: (_) => sl<GoogleAuthCubit>()),
//         BlocProvider(create: (_) => sl<ForgotPasswordCubit>()),
//         BlocProvider(create: (_) => sl<ProfileCubit>()),
//       ],
//       child: BlocBuilder<ThemeCubit, ThemeState>(
//         builder: (context, themeState) {
//           return MaterialApp(
//             title: 'Drift',
//             theme: AppTheme.light,
//             darkTheme: AppTheme.dark,
//             themeMode: themeState.themeMode,
//             debugShowCheckedModeBanner: false,
//             routes: {
//               SignInPage.id: (_) => const SignInPage(),
//               SignUpPage.id: (_) => const SignUpPage(),
//               ForgotPasswordPage.id: (_) => const ForgotPasswordPage(),
//               MapPage.id: (_) => const MapPage(),
//               HistoryPage.id: (_) => const HistoryPage(),
//             },
//             home: const AuthWrapper(),
//           );
//         },
//       ),
//     );
//   }
// }

// class AuthWrapper extends StatefulWidget {
//   const AuthWrapper({super.key});

//   @override
//   State<AuthWrapper> createState() => _AuthWrapperState();
// }

// class _AuthWrapperState extends State<AuthWrapper> with WidgetsBindingObserver {
//   late final PresenceService _presence;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _presence = sl<PresenceService>();
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;
//     if (state == AppLifecycleState.resumed) {
//       _presence.setOnline();
//     } else if (state == AppLifecycleState.paused ||
//         state == AppLifecycleState.detached) {
//       _presence.setOffline();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<User?>(
//       stream: FirebaseAuth.instance.authStateChanges(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           final colors = Theme.of(context).colorScheme;
//           return Scaffold(
//             backgroundColor: colors.background,
//             body: Center(
//               child: CircularProgressIndicator(color: colors.primary),
//             ),
//           );
//         }

//         if (snapshot.hasData && snapshot.data != null) {
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             _presence.setOnline();
//           });
//           return const MapPage();
//         }

//         return const SignInPage();
//       },
//     );
//   }
// }

import 'package:drift_app/features/profile/presentation/pages/history_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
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
import 'shared/services/presence_service.dart';
import 'shared/services/fcm_service.dart';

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
            },
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> with WidgetsBindingObserver {
  late final PresenceService _presence;
  bool _fcmInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _presence = sl<PresenceService>();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (state == AppLifecycleState.resumed) {
      _presence.setOnline();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _presence.setOffline();
    }
  }

  void _initFcmIfNeeded() {
    if (_fcmInitialized) return;
    _fcmInitialized = true;
    FcmService.instance.initialize(
      onMessageTap: (RemoteMessage message) {
        final type = message.data['type'];
        if (type == null) return;
        Navigator.of(context).pushNamedAndRemoveUntil(
          MapPage.id,
          (route) => false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          final colors = Theme.of(context).colorScheme;
          return Scaffold(
            backgroundColor: colors.background,
            body: Center(
              child: CircularProgressIndicator(color: colors.primary),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _presence.setOnline();
            _initFcmIfNeeded();
          });
          return const MapPage();
        }

        _fcmInitialized = false;
        return const SignInPage();
      },
    );
  }
}