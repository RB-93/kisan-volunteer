import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../model/data_entry_obj.dart';
import 'data_entry_event.dart';
import 'data_entry_state.dart';

class DataEntryBloc extends Bloc<DataEntryEvent, DataEntryState> {
  DataEntryBloc() : super(DataEntryInitial()) {
    on<SetDataEntryObjEvent>((event, emit) {
      emit(DataEntryObjState(dataEntryObj: event.obj));
    });
  }

  DataEntryObj? get dataEntryObj {
    if (state is DataEntryObjState) {
      return (state as DataEntryObjState).dataEntryObj;
    }
    return null;
  }
}
