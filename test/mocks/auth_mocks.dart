import 'package:bloc_test/bloc_test.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginBloc extends MockBloc<LoginEvent, LoginState> implements LoginBloc {}

class MockSessionCubit extends MockCubit<SessionState> implements SessionCubit {}
