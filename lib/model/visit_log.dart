import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class VisitLog extends Equatable {
  final DateTime? entryTime;
  final DateTime? exitTime;

  String? get formatedEntry {
    if (entryTime == null) {
      return null;
    }

    return DateFormat('d/M/y').add_jms().format(entryTime!);
  }

  String? get formatedExit {
    if (exitTime == null) {
      return null;
    }

    return DateFormat('d/M/y').add_jms().format(exitTime!);
  }

  const VisitLog({
    this.entryTime,
    this.exitTime,
  });

  factory VisitLog.fromJson(Map<String, dynamic> json) {
    return VisitLog(
      entryTime: json['entry_time'] != null
          ? DateTime.tryParse(json['entry_time'])?.toLocal()
          : null,
      exitTime: json['exit_time'] != null
          ? DateTime.tryParse(
              json['exit_time'],
            )?.toLocal()
          : null,
    );
  }

  @override
  List<Object?> get props => [entryTime, exitTime];

  @override
  bool? get stringify => true;
}
