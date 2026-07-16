import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_form_field.dart';
import '../cubit/forgot_password_cubit.dart';
import 'sign_in_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  static const String id = 'forgot_password';

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  String? _email;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 95),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surface,
                  ),
                  child: Icon(
                    Icons.lock_reset,
                    size: 55,
                    color: colors.onSurface.withOpacity(0.7),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'Forgot Password',
                style: TextStyle(
                  color: colors.onSurface.withOpacity(0.8),
                  fontSize: 30,
                  fontFamily: AppConfig.fontFamily,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Don\'t worry! It happens. Enter your email address below to receive a password reset link.',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: AppConfig.fontFamily,
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'Enter your email',
                style: TextStyle(
                  color: colors.onSurface.withOpacity(0.8),
                  fontSize: 18,
                  fontFamily: AppConfig.fontFamily,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              AppTextFormField(
                width: double.infinity,
                hintText: 'name@example.com',
                prefixIcon: Icon(Icons.email_outlined, color: colors.onSurface),
                onChanged: (v) => _email = v,
                fillColor: colors.surface,
              ),
              const SizedBox(height: 25),
              BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
                listener: (context, state) {
                  if (state is ForgotPasswordSent) {
                    Navigator.pushReplacementNamed(context, SignInPage.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Sign in with your new password',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontFamily: AppConfig.fontFamily,
                          ),
                        ),
                        backgroundColor: colors.primary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  } else if (state is ForgotPasswordError) {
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
                  final isLoading = state is ForgotPasswordLoading;
                  return AppButton(
                    text: isLoading ? 'Sending...' : 'Send Reset Link',
                    isLoading: isLoading,
                    onTap: isLoading
                        ? null
                        : () {
                            if (_email == null || _email!.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Enter your email first!'),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            context
                                .read<ForgotPasswordCubit>()
                                .sendResetEmail(_email!);
                          },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
