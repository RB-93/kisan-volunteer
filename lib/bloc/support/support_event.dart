part of 'support_bloc.dart';

abstract class SupportEvent extends Equatable {
  const SupportEvent();

  @override
  List<Object> get props => [];
}

class GetSupport extends SupportEvent {
  final String mobile;

  const GetSupport({required this.mobile});

  @override
  List<Object> get props => [mobile];
}
