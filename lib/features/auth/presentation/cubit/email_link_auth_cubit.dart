import 'package:drift_app/features/auth/domain/usecases/email_link_auth_usecase.dart';
import 'package:drift_app/features/auth/presentation/cubit/email_link_auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EmailLinkAuthCubit extends Cubit<EmailLinkAuthState> {
  final EmailLinkAuthUsecase _emailLinkAuthUsecase;
  EmailLinkAuthCubit({required EmailLinkAuthUsecase emailLinkAuthUsecase})
      : _emailLinkAuthUsecase = emailLinkAuthUsecase,
        super(const EmailLinkAuthInitial());

  Future<void> sendEmailLinkAuth() async {
    emit(const EmailLinkAuthLoading());
    final result = await _emailLinkAuthUsecase.call();

    result.fold((failure) => EmailLinkAuthError(failure.message),
        (_) => const EmailLinkAuthSent());
  }

  void reset() => emit(const EmailLinkAuthInitial());
}
