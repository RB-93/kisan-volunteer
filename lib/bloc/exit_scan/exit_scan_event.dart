part of 'exit_scan_bloc.dart';

abstract class ExitScanEvent extends Equatable {
  const ExitScanEvent();

  @override
  List<Object> get props => [];
}

class ExitScan extends ExitScanEvent {
  final String badgeCode;
  const ExitScan({required this.badgeCode});

  @override
  List<Object> get props => [badgeCode];
}
