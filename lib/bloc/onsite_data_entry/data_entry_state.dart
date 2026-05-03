
import 'package:equatable/equatable.dart';

import '../../model/data_entry_obj.dart';

abstract class DataEntryState extends Equatable {
  const DataEntryState();

  @override
  List<Object?> get props => [];
}

class DataEntryInitial extends DataEntryState {}

class DataEntryObjState extends DataEntryState {
  final DataEntryObj dataEntryObj;

  const DataEntryObjState({required this.dataEntryObj});

  @override
  List<Object?> get props => [dataEntryObj];
}