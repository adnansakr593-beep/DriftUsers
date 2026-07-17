import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../cubit/email_verification_cubit.dart';
import 'sign_in_page.dart';

class EmailVerificationPage extends StatefulWidget {
  const EmailVerificationPage({super.key});
  static const String id = 'email_verification';

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  late final EmailVerificationCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<EmailVerificationCubit>();
    _cubit.sendVerificationEmail();
    _cubit.startAutoPolling();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, SignInPage.id, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return BlocProvider.value(
      value: _cubit,
      child: PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            child: BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
              listener: (context, state) {
                if (state is EmailVerificationVerified) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/map_page', (r) => false);
                } else if (state is EmailVerificationError) {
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
                final sending = state is EmailVerificationSending;
                final checking = state is EmailVerificationChecking;
                final cooldown =
                    state is EmailVerificationCooldown ? state.secondsRemaining : 0;

                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 60),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.surface,
                            ),
                            child: Icon(Icons.mark_email_unread_rounded,
                                size: 55,
                                color: colors.onSurface.withOpacity(0.7)),
                          ),
                        ),
                        const SizedBox(height: 25),
                        Text(
                          'Verify your email',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 28,
                            fontFamily: AppConfig.fontFamily,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'We sent a verification link to $email. Open it, then come back here and continue.',
                          style: TextStyle(
                            color: colors.onSurface.withOpacity(0.7),
                            fontSize: 15,
                            fontFamily: AppConfig.fontFamily,
                          ),
                        ),
                        const SizedBox(height: 30),
                        GlassContainer(
                          width: double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppButton(
                                text: checking
                                    ? 'Checking...'
                                    : "I've verified — Continue",
                                isLoading: checking,
                                onTap:
                                    checking ? null : () => _cubit.checkVerification(),
                              ),
                              const SizedBox(height: 12),
                              AppButton(
                                text: sending
                                    ? 'Sending...'
                                    : cooldown > 0
                                        ? 'Resend in ${cooldown}s'
                                        : 'Resend Verification Email',
                                isLoading: sending,
                                onTap: (sending || cooldown > 0)
                                    ? null
                                    : () => _cubit.sendVerificationEmail(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: _logout,
                            child: Text(
                              'Use a different account',
                              style: TextStyle(
                                color: colors.onSurface.withOpacity(0.6),
                                fontFamily: AppConfig.fontFamily,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}