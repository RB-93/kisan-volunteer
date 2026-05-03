part of 'login_bloc.dart';

abstract class LoginEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AppStarted extends LoginEvent {}

class LoginRequested extends LoginEvent {
  final String mobile;
  final String pass;

  LoginRequested({required this.mobile, required this.pass});

  @override
  List<Object> get props => [mobile, pass];
}

class LogoutEvent extends LoginEvent {}
