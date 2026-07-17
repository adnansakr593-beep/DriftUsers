import 'package:drift_app/features/auth/presentation/cubit/email_link_auth_cubit.dart';
import 'package:drift_app/features/auth/presentation/cubit/email_link_auth_state.dart';
import 'package:drift_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:drift_app/shared/widgets/app_button.dart';
import 'package:drift_app/shared/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EmailLinkAuthPage extends StatelessWidget {
  static String id = 'email link auth page';
  const EmailLinkAuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GlassContainer(
          child: BlocConsumer<EmailLinkAuthCubit, EmailLinkAuthState>(
            listener: (context, state) {
              if (State is EmailLinkAuthSent) {
                Navigator.pushReplacementNamed(context, SignInPage.id);
              }
              if (state is EmailLinkAuthError) {
                print(state.message.toString());
              }
            },
            builder: (context, state) {
              return AppButton(
                text: 'click here',
                onTap: context.read<EmailLinkAuthCubit>().sendEmailLinkAuth,
              );
            },
          ),
        ),
      ),
    );
  }
}
