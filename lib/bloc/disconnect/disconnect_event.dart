part of 'disconnect_bloc.dart';

abstract class DisconnectEvent extends Equatable {
  const DisconnectEvent();

  @override
  List<Object> get props => [];
}

class Disconnect extends DisconnectEvent {
  final String badgeCode;
  const Disconnect({required this.badgeCode});

  @override
  List<Object> get props => [badgeCode];
}