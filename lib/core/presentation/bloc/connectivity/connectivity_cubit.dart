import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../network/network_info.dart';

part 'connectivity_state.dart';

class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit(this._networkInfo) : super(const ConnectivityState()) {
    _subscription = _networkInfo.onStatusChange.listen(_onConnectionChanged);
  }

  final NetworkInfo _networkInfo;
  late final StreamSubscription<bool> _subscription;

  Future<void> checkConnection() async {
    final isConnected = await _networkInfo.isConnected;

    emit(state.copyWith(status: isConnected ? ConnectivityStatus.connected : ConnectivityStatus.disconnected));
  }

  void _onConnectionChanged(bool isConnected) {
    emit(state.copyWith(status: isConnected ? ConnectivityStatus.connected : ConnectivityStatus.disconnected));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
