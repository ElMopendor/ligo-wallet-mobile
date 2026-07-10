part of 'connectivity_cubit.dart';

enum ConnectivityStatus { checking, connected, disconnected }

class ConnectivityState extends Equatable {
  const ConnectivityState({this.status = ConnectivityStatus.checking});

  final ConnectivityStatus status;

  bool get isDisconnected => status == ConnectivityStatus.disconnected;

  ConnectivityState copyWith({ConnectivityStatus? status}) {
    return ConnectivityState(status: status ?? this.status);
  }

  @override
  List<Object?> get props => [status];
}
