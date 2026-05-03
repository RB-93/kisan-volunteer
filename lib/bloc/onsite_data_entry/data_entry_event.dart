
import 'package:equatable/equatable.dart';

import '../../model/data_entry_obj.dart';

abstract class DataEntryEvent extends Equatable {
  const DataEntryEvent();

  @override
  List<Object?> get props => [];
}

class SetDataEntryObjEvent extends DataEntryEvent {
  final DataEntryObj obj;

  const SetDataEntryObjEvent(this.obj);

  @override
  List<Object?> get props => [obj];
}