
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';



import '../../../constant/constant.dart';
import '../../../model/volunteer_list_response.dart';
import '../../../model/volunteer.dart';
import '../../../service/manage/manage_api_service.dart';
import 'get_volunteer_list_state.dart';

part 'get_volunteer_list_event.dart';

class GetVolunteerListBloc
    extends Bloc<GetVolunteerListEvent, GetVolunteerListState> {
  final ManageApiService apiService;

  GetVolunteerListBloc({required this.apiService})
      : super(GetVolunteerListState()) {
    on<GetVolunteerListEvent>(_getVolunteerList);
  }

  Future<void> _getVolunteerList(
    GetVolunteerListEvent event,
    Emitter<GetVolunteerListState> emit,
  ) async {
    emit(state.copyWith(status: VolunteerListStatus.loading));

    try {
      final data = {
        "event_code": eventCode,
        "search": "",
      };

      final response = await apiService.getvolunteerlist(data);

      if (response["success"] == "true") {
        final parsedResponse = VolunterListResponse.fromJson(response);

        final List<Volunteer> volunteerList = (parsedResponse.data ?? [])
            .map<Volunteer>((v) => mapToVolunteer(v))
            .toList();

        emit(state.copyWith(
          status: VolunteerListStatus.success,
          response: parsedResponse,
          volunteerList: volunteerList,
          errorMsg: "",
        ));
      } else {
        emit(state.copyWith(
          status: VolunteerListStatus.error,
          errorMsg: response["message"] ?? "Something went wrong",
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: VolunteerListStatus.error,
        errorMsg: e.toString(),
      ));
    }
  }

  Volunteer mapToVolunteer(VolResponse v) {
    return Volunteer(
      id: v.userId ?? 0,
      name: v.volunteerName ?? '',
      mobile: v.mobile1 ?? '',
      singleEntryIssuedCount: v.singleIssuedCount ?? 0,
      multiEntryIssuedCount: v.multiIssuedCount ?? 0,
      exhBadgeIssuedCount: v.exhibitorIssuedCount ?? 0,
      singleEntryAllottedCount: v.singleAllotedCount ?? 0,
      multiEntryAllottedCount: v.multiAllotedCount ?? 0,
      exhBadgeAllottedCount: v.exhibitorAllotedCount ?? 0,
      singleEntryColledtedCount: v.singleCollectedCount ?? 0,
      multiEntryColledtedCount: v.multiCollectedCount ?? 0,
      exhBadgeColledtedCount: v.exhibitorCollectedCount ?? 0,
      singleEntryBalance: v.singleBalanceCount ?? 0,
      multiEntryBalance: v.multiBalanceCount ?? 0,
      exhBadgeBalance: v.exhibitorBalanceCount ?? 0,
      totalBalance: v.totalBalanceCount ?? 0,
    );
  }
}
