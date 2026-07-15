import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ligo_wallet_app/core/theme/app_theme.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp({required Widget child, required SessionCubit sessionCubit, GoRouter? router}) async {
    if (router != null) {
      await pumpWidget(
        BlocProvider<SessionCubit>.value(
          value: sessionCubit,
          child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: AppTheme.light, routerConfig: router),
        ),
      );

      return;
    }

    await pumpWidget(
      BlocProvider<SessionCubit>.value(
        value: sessionCubit,
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: AppTheme.light, home: child),
      ),
    );
  }
}
