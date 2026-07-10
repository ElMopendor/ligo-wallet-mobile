import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/connectivity/connectivity_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/widgets/no_connection_overlay.dart';

class AppConnectivityGate extends StatelessWidget {
  const AppConnectivityGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ConnectivityCubit, ConnectivityState, bool>(
      selector: (state) => state.isDisconnected,
      builder: (context, isDisconnected) {
        return Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (isDisconnected) NoConnectionOverlay(onRetry: context.read<ConnectivityCubit>().checkConnection),
          ],
        );
      },
    );
  }
}
