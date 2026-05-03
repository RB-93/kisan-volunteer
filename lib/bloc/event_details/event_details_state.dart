part of 'event_details_bloc.dart';

enum EventDetailsStatus { init, loading, success, error }

class EventDetailsState extends Equatable {
  final EventDetailsStatus status;
  final String error;
  final EventInfo? eventInfo;
  final String errorMsg;

  const EventDetailsState(
      {this.status = EventDetailsStatus.init,
      this.error = '',
      this.eventInfo,
      this.errorMsg = ''});

  EventDetailsState copyWith({
    EventDetailsStatus? status,
    String? error,
    int? length,
    List<String>? imagePaths,
    List<String>? eventCode,
    EventInfo? eventInfo,
    String? errorMsg,
  }) {
    return EventDetailsState(
        status: status ?? this.status,
        error: error ?? this.error,
        eventInfo: eventInfo ?? this.eventInfo,
        errorMsg: errorMsg ?? this.errorMsg);
  }

  @override
  List<Object?> get props => [status, error, eventInfo, errorMsg];
}
