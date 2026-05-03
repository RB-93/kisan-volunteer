part of 'login_bloc.dart';

enum Status { init, loading, success, error,unauthenticated }


class LoginState extends Equatable {
  final String role;
  final String token;
  final String firstName;
  final String lastName;
  final Status status;
  final String errorMsg;

  const LoginState({
    this.role = "",
    this.token = "",
    this.firstName = "",
    this.lastName = "",
    this.status = Status.init,
    this.errorMsg = '',
  });

  LoginState copyWith(
      {String? role,
      String? token,
      String? firstName,
      String? lastName,
      Status? status,
      String? errorMsg}) {
    return LoginState(
      role: role ?? this.role,
      token: token ?? this.token,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      status: status ?? this.status,
      errorMsg: errorMsg ?? this.errorMsg,
    );
  }

  @override
  List<Object?> get props => [role, token, firstName, lastName,status, errorMsg];
}
