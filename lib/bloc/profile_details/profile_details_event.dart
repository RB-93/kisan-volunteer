part of 'profile_details_bloc.dart';

class ProfileDetailsEvent extends Equatable {
  final String mobile;
  const ProfileDetailsEvent(this.mobile);

  @override
  List<Object> get props => [mobile];
}
// 🔹 Event to reset/clear state
class ResetProfileDetails extends ProfileDetailsEvent {
  const ResetProfileDetails(super.mobile);
}