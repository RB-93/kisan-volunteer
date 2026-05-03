import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../service/login/login_api_service.dart';
import '../login/login_bloc.dart';

part 'profile_details_event.dart';
part 'profile_details_state.dart';

class ProfileDetailsBloc
    extends Bloc<ProfileDetailsEvent, ProfileDetailsState> {
  ApiService apiService;

  ProfileDetailsBloc({required this.apiService})
      : super(ProfileDetailsState()) {
    on<ProfileDetailsEvent>(_getProfileDetails);
    on<ResetProfileDetails>(_resetProfileDetails);
  }

  Future<FutureOr<void>> _getProfileDetails(
      ProfileDetailsEvent event, Emitter<ProfileDetailsState> emit) async {
    emit((state).copyWith(status: ProfileStatus.loading));
    String mobileNumber;
    mobileNumber = "+91${event.mobile}";

    Map<String, dynamic> data = {
      "type": "mobile",
      "mobile": mobileNumber,
    };

    final response = await apiService.profileDetails(data).onError(
        (error, stacktree) => emit((state).copyWith(
            status: ProfileStatus.error, errorMsg: error.toString())));
    if (response["success"] == "true") {
      emit((state).copyWith(
          firstName: response['data']['user']['first_name'],
          lastName: response['data']['user']['last_name'],
          state: response['data']['user']['user_profile']['state'],
          city: response['data']['user']['user_profile']['city'],
          status: ProfileStatus.success,
          errorMsg: ""));
    } else {
      if (response['response_code'] == 2005) {
        emit((state).copyWith(
          status: ProfileStatus.success,
          errorMsg: "User does not exist",
        ));
      } else {
        emit((state).copyWith(
          status: ProfileStatus.error,
          errorMsg: "something went wrong",
        ));
      }
    }
  }

  void _resetProfileDetails(
      ResetProfileDetails event, Emitter<ProfileDetailsState> emit) {
    // 🔹 Clear everything back to initial
    emit(const ProfileDetailsState());
  }
}
