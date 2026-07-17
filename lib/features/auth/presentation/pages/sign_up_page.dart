// ignore_for_file: deprecated_member_use
import 'package:drift_app/features/auth/presentation/pages/email_link_auth_page.dart';
import 'package:drift_app/shared/widgets/app_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../cubit/auth_cubit.dart';
import 'sign_in_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  static const String id = 'sign_up';

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  String? _name;
  String? _email;
  String? _password;
  // ignore: unused_field
  String? _confirmPassword;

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
                    padding:
                        const EdgeInsets.symmetric(vertical: 25, horizontal: 5),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_ios_new,
                              color: colors.onSurface, size: 28),
                        ),
                        Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 22,
                            fontFamily: AppConfig.fontFamily,
                            color: colors.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  BlocConsumer<AuthCubit, AuthState>(
                    listener: (context, state) {
                      if (state is AuthSuccess) {
                        Navigator.pushReplacementNamed(
                            context, EmailLinkAuthPage.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Sign in here to join Drift'),
                            backgroundColor: colors.surface,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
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
                                _label('Full Name', colors),
                                AppTextFormField(
                                  width: double.infinity,
                                  hintText: 'Your name',
                                  prefixIcon: Icon(Icons.person_outline,
                                      color: colors.onSurface),
                                  onChanged: (v) => _name = v,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Name is required';
                                    }
                                    if (v.length < 2) {
                                      return 'Name too short';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                _label('Email', colors),
                                AppTextFormField(
                                  width: double.infinity,
                                  hintText: 'name@example.com',
                                  keyboardType: TextInputType.emailAddress,
                                  prefixIcon: Icon(Icons.email_outlined,
                                      color: colors.onSurface),
                                  onChanged: (v) => _email = v,
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Email is required'
                                      : null,
                                  fillColor: colors.surface,
                                ),
                                const SizedBox(height: 12),
                                _label('Password', colors),
                                AppTextFormField(
                                  width: double.infinity,
                                  hintText: 'Min 6 characters',
                                  prefixIcon: Icon(Icons.lock_outline,
                                      color: colors.onSurface),
                                  isPassword: true,
                                  onChanged: (v) => _password = v,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Password is required';
                                    }
                                    if (v.length < 6) {
                                      return 'At least 6 characters';
                                    }
                                    return null;
                                  },
                                  fillColor: colors.surface,
                                ),
                                const SizedBox(height: 12),
                                _label('Confirm Password', colors),
                                AppTextFormField(
                                  width: double.infinity,
                                  hintText: 'Repeat password',
                                  prefixIcon: Icon(Icons.lock_outline,
                                      color: colors.onSurface),
                                  isPassword: true,
                                  onChanged: (v) => _confirmPassword = v,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Please confirm password';
                                    }
                                    if (v != _password) {
                                      return 'Passwords do not match';
                                    }
                                    return null;
                                  },
                                  fillColor: colors.surface,
                                ),
                                const SizedBox(height: 20),
                                AppButton(
                                  text: isLoading
                                      ? 'Creating account...'
                                      : 'Create Account',
                                  isLoading: isLoading,
                                  onTap: isLoading
                                      ? null
                                      : () {
                                          if (_formKey.currentState!
                                              .validate()) {
                                            context.read<AuthCubit>().signUp(
                                                  email: _email!,
                                                  password: _password!,
                                                  displayName: _name!,
                                                );
                                          }
                                        },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 15,
                          fontFamily: AppConfig.fontFamily,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacementNamed(
                            context, SignInPage.id),
                        child: Text(
                          'Sign In',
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
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: TextStyle(
            color: colors.onSurface.withOpacity(0.8),
            fontFamily: AppConfig.fontFamily,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      );
}
