import 'package:drift_app/features/auth/presentation/pages/email_verification_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_form_field.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../../map/presentation/pages/map_page.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/google_auth_cubit.dart';
import 'forgot_password_page.dart';
import 'sign_up_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  static const String id = 'sign_in';

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  String? _email;
  String? _password;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomCenter,
              colors: [
                colors.surface.withOpacity(0.7),
                colors.background,
                colors.surface.withOpacity(0.7),
                colors.background,
              ],
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 25, vertical: 10),
                    child: Container(
                      height: 150,
                      width: 280,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        image: const DecorationImage(
                          image: AssetImage(AppConfig.logoPath2),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Welcome to Drift',
                    style: TextStyle(
                      fontSize: 34,
                      fontFamily: AppConfig.fontFamily,
                      color: colors.onSurface,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sign in to your account',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: AppConfig.fontFamily,
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Navigation on successful auth (email or Google) is
                  // handled exclusively by AuthWrapper's authStateChanges
                  // StreamBuilder, which rebuilds automatically the instant
                  // FirebaseAuth's state changes — no manual Navigator
                  // calls here, since those raced with AuthWrapper and
                  // required a hot restart to recover from.
                  MultiBlocListener(
                    listeners: [
                      BlocListener<AuthCubit, AuthState>(
                        listener: (context, state) {
                          if (state is AuthSuccess) {
                            final verified = FirebaseAuth
                                    .instance.currentUser?.emailVerified ??
                                false;
                            if (verified) {
                              Navigator.pushReplacementNamed(
                                  context, MapPage.id);
                            } else {
                              Navigator.pushReplacementNamed(
                                  context, EmailVerificationPage.id);
                            }
                          } else if (state is AuthError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(state.message),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),
                      BlocListener<GoogleAuthCubit, GoogleAuthState>(
                        listener: (context, state) {
                          if (state is GoogleAuthSuccess) {
                            Navigator.pushReplacementNamed(context, MapPage.id);
                          } else if (state is GoogleAuthError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(state.message),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                    child: BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        final isLoading = state is AuthLoading;
                        return Form(
                          key: _formKey,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: GlassContainer(
                              width: double.infinity,
                              border: BoxBorder.all(
                                  color: colors.onSurface.withOpacity(0.4),
                                  width: 1.5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Email', colors),
                                  const SizedBox(height: 8),
                                  AppTextFormField(
                                    width: double.infinity,
                                    hintText: 'name@example.com',
                                    prefixIcon: Icon(Icons.email_outlined,
                                        color: colors.onSurface),
                                    keyboardType: TextInputType.emailAddress,
                                    onChanged: (v) => _email = v,
                                    validator: (v) => v == null || v.isEmpty
                                        ? 'Email is required'
                                        : null,
                                  ),
                                  const SizedBox(height: 14),
                                  _label('Password', colors),
                                  const SizedBox(height: 8),
                                  AppTextFormField(
                                    width: double.infinity,
                                    hintText: 'Password',
                                    prefixIcon: Icon(Icons.lock_outline_rounded,
                                        color: colors.onSurface),
                                    isPassword: true,
                                    onChanged: (v) => _password = v,
                                    validator: (v) => v == null || v.isEmpty
                                        ? 'Password is required'
                                        : null,
                                  ),
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: GestureDetector(
                                      onTap: () => Navigator.pushNamed(
                                          context, ForgotPasswordPage.id),
                                      child: Text(
                                        'Forgot Password?',
                                        style: TextStyle(
                                          color: colors.onSurface,
                                          fontSize: 14,
                                          fontFamily: AppConfig.fontFamily,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  AppButton(
                                    text:
                                        isLoading ? 'Signing in...' : 'Sign In',
                                    isLoading: isLoading,
                                    onTap: isLoading
                                        ? null
                                        : () {
                                            if (_formKey.currentState!
                                                .validate()) {
                                              context.read<AuthCubit>().signIn(
                                                    email: _email!,
                                                    password: _password!,
                                                  );
                                            }
                                          },
                                  ),
                                  const SizedBox(height: 12),
                                  BlocBuilder<GoogleAuthCubit, GoogleAuthState>(
                                    builder: (context, googleState) {
                                      final isGoogleLoading =
                                          googleState is GoogleAuthLoading;
                                      return AppButton(
                                        text: isGoogleLoading
                                            ? 'Signing in...'
                                            : 'Sign In with Google',
                                        isLoading: isGoogleLoading,
                                        icon: isGoogleLoading
                                            ? null
                                            : Image.asset(
                                                'assets/images/google.png',
                                                height: 18,
                                                color: colors.onSurface,
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(
                                                        Icons.g_mobiledata,
                                                        size: 22),
                                              ),
                                        onTap: isGoogleLoading
                                            ? null
                                            : () => context
                                                .read<GoogleAuthCubit>()
                                                .signInWithGoogle(),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 15,
                          fontFamily: AppConfig.fontFamily,
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, SignUpPage.id),
                        child: Text(
                          'Sign Up',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            fontFamily: AppConfig.fontFamily,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _label(String text, ColorScheme colors) => Padding(
        padding: const EdgeInsets.only(left: 2),
        child: Text(
          text,
          style: TextStyle(
            color: colors.onSurface.withOpacity(0.8),
            fontFamily: AppConfig.fontFamily,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
}
