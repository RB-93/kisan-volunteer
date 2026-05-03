part of 'scan_badge_bloc.dart';

enum ScanBadgeStatus { init, loading, success, error }

class ScanBadgeState extends Equatable {
  final BadgeScanAction? badgeScanAction;
  final ScanBadgeStatus status;
  final TicketData? scannedBadge;
  final String? errorMessage;
  const ScanBadgeState({this.badgeScanAction,
      this.scannedBadge,
      this.errorMessage,
      this.status = ScanBadgeStatus.init});

       ScanBadgeState copyWith({
    BadgeScanAction? badgeScanAction,
    ScanBadgeStatus? status,
    TicketData? scannedBadge,
    String? errorMessage,
  }) {
    return ScanBadgeState(
        badgeScanAction: badgeScanAction ?? this.badgeScanAction,
        status: status ?? this.status,
        scannedBadge: scannedBadge ?? this.scannedBadge,
        errorMessage: errorMessage ?? this.errorMessage);
  }


  @override
  List<Object?> get props => [badgeScanAction, status, scannedBadge, errorMessage];
}
