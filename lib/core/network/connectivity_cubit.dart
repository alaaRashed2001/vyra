import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/network/connectivity_state.dart';
import 'package:vyra/core/network/network_info.dart';

class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit(this._networkInfo) : super(const ConnectivityState()) {
    unawaited(_start());
  }

  final NetworkInfo _networkInfo;
  StreamSubscription<bool>? _subscription;

  Future<void> _start() async {
    emit(ConnectivityState(isConnected: await _networkInfo.isConnected));
    _subscription = _networkInfo.onStatusChanged.listen((connected) {
      if (!isClosed) {
        emit(ConnectivityState(isConnected: connected));
      }
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
