part of 'exit_scan_bloc.dart';

enum ExitScanStatus { init, loading, success, error }

class ExitScanState extends Equatable {
  final BadgeScanAction? badgeScanAction;
  final ExitScanStatus status;

  final String? errorMessage;
  const ExitScanState(
      {this.badgeScanAction,
      this.errorMessage,
      this.status = ExitScanStatus.init});

  ExitScanState copyWith({
    BadgeScanAction? badgeScanAction,
    ExitScanStatus? status,
    String? errorMessage,
  }) {
    return ExitScanState(
        badgeScanAction: badgeScanAction ?? this.badgeScanAction,
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage);
  }

  @override
  List<Object?> get props => [badgeScanAction, status, errorMessage];
}
