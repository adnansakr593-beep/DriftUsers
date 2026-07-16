// import 'package:equatable/equatable.dart';

// abstract class EmailLinkAuthState extends Equatable {
// @override
//   List<Object?> get props => [];
// }

// class EmailLinkAuthInitial extends EmailLinkAuthState {
// }

// class EmailLinkAuthLoading extends EmailLinkAuthState {
//   @override
//   List<Object?> get props => [];
// }

// class EmailLinkAuthSent extends EmailLinkAuthState {
// }

// class EmailLinkAuthError extends EmailLinkAuthState {
//   final String message;
//   const EmailLinkAuthError(this.message);
//   @override
//   List<Object?> get props => [message];
// }






import 'package:equatable/equatable.dart';

abstract class EmailLinkAuthState extends Equatable {
  const EmailLinkAuthState();
  @override
  List<Object?> get props => [];
}

class EmailLinkAuthInitial extends EmailLinkAuthState {
  const EmailLinkAuthInitial();
}

class EmailLinkAuthLoading extends EmailLinkAuthState {
  const EmailLinkAuthLoading();
}

class EmailLinkAuthSent extends EmailLinkAuthState{
  const EmailLinkAuthSent();
}

class EmailLinkAuthError extends EmailLinkAuthState {
  final String message;
  const EmailLinkAuthError(this.message);
  @override
  List<Object?> get props => [message];
}