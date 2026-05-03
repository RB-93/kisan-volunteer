import 'dart:async';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constant/Environment.dart';
import '../../constant/constant.dart' show source, token, eventCode;
import '../../service/login/login_api_service.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final ApiService apiService;
  late SharedPreferences prefs;

  LoginBloc({required this.apiService}) : super(LoginState()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_login);
    on<LogoutEvent>(_logout);
  }

  /// Check login status when app starts
  Future<void> _onAppStarted(AppStarted event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: Status.loading));
    prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final role = prefs.getString('role');
    await Future.delayed(const Duration(seconds: 2));
    if (token != null) {
      emit(state.copyWith(
        token: token,
        role: role ?? 'volunteer',
        status: Status.success,
      ));
    } else {
      emit(state.copyWith(status: Status.unauthenticated));
    }
  }

  /// Handle login
  Future<FutureOr<void>> _login(
      LoginRequested event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: Status.loading));

    String mobileNumber = "+91${event.mobile}";
    Map<String, dynamic> data = {
      'mobile': mobileNumber,
      'password': event.pass,
      "source": source,
      "account_type": 3,
      "client_id": Environment.clientId,
      "eventcode": eventCode,
    };

    final response = await apiService.login(data).onError((error, stackTrace) {
      emit(state.copyWith(status: Status.error, errorMsg: error.toString()));
    });

    if (response != null && response["success"] == "true") {
      String responseToken = response['token'];
      String userRole =
          response['user']['user_roles'].contains('volunteer_admin')
              ? 'volunteer_admin'
              : 'volunteer';

      prefs = await SharedPreferences.getInstance();
      token = responseToken;
      await prefs.setString('token', responseToken);
      await prefs.setString('role', userRole);
      await prefs.setString('userID', response['user']['user_profile']['id']);

      var userName =
          "${response['user']['first_name']} ${response['user']['last_name']}";
      await prefs.setString('name', userName);

      emit(state.copyWith(
        firstName: response['user']['first_name'],
        lastName: response['user']['last_name'],
        token: responseToken,
        role: userRole,
        status: Status.success,
        errorMsg: "",
      ));
    } else {
      emit(state.copyWith(
          status: Status.error,
          errorMsg: response?["message"] ?? "Something went wrong"));
    }
  }

  
  
  /// Handle logout
  Future<void> _logout(LogoutEvent event, Emitter<LoginState> emit) async {
    prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.clear(); 
    


    emit(state.copyWith(status: Status.unauthenticated));
  }
}
