part of 'profile_details_bloc.dart';

enum ProfileStatus { init, loading, success, error }

class ProfileDetailsState extends Equatable {
  final String firstName;
  final String lastName;
  final String state;
  final String city;
  final ProfileStatus status;
  final String errorMsg;

  const ProfileDetailsState(
      {this.firstName = "",
      this.lastName = "",
      this.state = "",
      this.city = "",
      this.status = ProfileStatus.init,
      this.errorMsg = ''});

  ProfileDetailsState copyWith({
    String? firstName,
    String? lastName,
    String? state,
    String? city,
    ProfileStatus? status,
    String? errorMsg,
  }) {
    return ProfileDetailsState(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      state: state ?? this.state,
      city: city ?? this.city,
      status: status ?? this.status,
      errorMsg: errorMsg ?? this.errorMsg,
    );
  }

  @override
  List<Object> get props =>
      [firstName, lastName, state, city, status, errorMsg];
}

