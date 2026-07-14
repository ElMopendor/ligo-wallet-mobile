import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:ligo_wallet_app/core/auth/token_refresh_handler.dart';
import 'package:ligo_wallet_app/core/auth/token_refresh_handler_impl.dart';
import 'package:ligo_wallet_app/core/network/network_info.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/app_events/movement_updates_cubit.dart';
import 'package:ligo_wallet_app/core/presentation/bloc/connectivity/connectivity_cubit.dart';
import 'package:ligo_wallet_app/core/session/session_manager.dart';
import 'package:ligo_wallet_app/core/session/session_manager_impl.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/payment_token_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/providers/contacts_provider.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/payment_token_repository_impl.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/payment_token_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/find_counterparty_by_movement_usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/find_receiver_by_payment_token_usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_my_payment_token_usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/transfer_money_usecase.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movement_flow/movement_flow_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/payment_token/payment_token_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/transfer/transfer_money/transfer_money_cubit.dart';
import 'package:ligo_wallet_app/core/network/dio_client.dart';
import 'package:ligo_wallet_app/core/storage/secure_storage_service.dart';
import 'package:ligo_wallet_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ligo_wallet_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ligo_wallet_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:ligo_wallet_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:ligo_wallet_app/features/auth/presentation/bloc/session/session_cubit.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/movements_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/movements_repository_impl.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_movement_detail_usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_movements_usecase.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/detail/movement_detail_cubit.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/movements_bloc.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/contacts_local_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/contacts_repository_impl.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/contacts_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_contacts_usecase.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/contacts/contacts_cubit.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/users_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/users_repository_impl.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/users_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/find_user_by_phone_usecase.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/transfer/transfer_intent/transfer_intent_cubit.dart';
import 'package:ligo_wallet_app/features/movements/data/datasources/accounts_remote_datasource.dart';
import 'package:ligo_wallet_app/features/movements/data/repositories/accounts_repository_impl.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/accounts_repository.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_my_account_usecase.dart';
import 'package:ligo_wallet_app/features/movements/presentation/bloc/account/account_cubit.dart';
import 'package:ligo_wallet_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:ligo_wallet_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:ligo_wallet_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:ligo_wallet_app/features/notifications/domain/usecases/handle_notification_usecase.dart';
import 'package:ligo_wallet_app/features/notifications/domain/usecases/initialize_notifications_usecase.dart';
import 'package:ligo_wallet_app/features/notifications/domain/usecases/register_device_token_usecase.dart';
import 'package:ligo_wallet_app/features/notifications/presentation/cubit/notifications_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  //CORE
  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService(sl()));
  sl.registerLazySingleton<SessionManager>(() => SessionManagerImpl(sl()));
  sl.registerLazySingleton<AuthTokenRefreshHandler>(() => AuthTokenRefreshHandlerImpl(sl()));
  sl.registerLazySingleton<DioClient>(() => DioClient(sl(), sl(), sl()));
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().dio);
  sl.registerLazySingleton(() => MovementUpdatesCubit());

  sl.registerLazySingleton<InternetConnection>(InternetConnection.new);
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton(() => ConnectivityCubit(sl()));

  //AUTH
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: sl(), storageService: sl()));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerFactory(() => LoginBloc(loginUseCase: sl()));
  sl.registerLazySingleton(() => SessionCubit(getCurrentUserUseCase: sl(), logoutUseCase: sl(), sessionManager: sl()));
  sl.registerFactory(() => RegisterBloc(registerUseCase: sl()));

  //MOVEMENTS
  sl.registerLazySingleton<MovementsRemoteDataSource>(() => MovementsRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<MovementsRepository>(() => MovementsRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetMovementsUseCase(sl()));
  sl.registerFactory(() => MovementsBloc(getMovementsUseCase: sl()));
  sl.registerLazySingleton(() => GetMovementDetailUseCase(sl()));
  sl.registerFactory(() => MovementDetailCubit(getMovementDetailUseCase: sl()));
  sl.registerLazySingleton(() => MovementFlowCubit());

  //==> CONTACTS
  sl.registerLazySingleton<ContactsProvider>(() => const FlutterContactsProvider());
  sl.registerLazySingleton<ContactsLocalDataSource>(() => ContactsLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<ContactsRepository>(() => ContactsRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetContactsUseCase(sl()));
  sl.registerFactory(() => ContactsCubit(getContactsUseCase: sl()));

  //TRANSFER iNTENT
  sl.registerLazySingleton<UsersRemoteDataSource>(() => UsersRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<UsersRepository>(() => UsersRepositoryImpl(sl()));
  sl.registerLazySingleton(() => FindUserByPhoneUseCase(sl()));
  sl.registerLazySingleton(() => FindCounterpartyByMovementUseCase(sl()));
  sl.registerFactory(
    () => TransferIntentCubit(
      findUserByPhoneUseCase: sl(),
      findCounterpartyByMovementUseCase: sl(),
      findReceiverByPaymentTokenUseCase: sl(),
    ),
  );

  //TRANSFER MONEY
  sl.registerLazySingleton(() => TransferMoneyUseCase(sl()));
  sl.registerFactory(() => TransferMoneyCubit(transferMoneyUseCase: sl()));

  //ACCOUNTS
  sl.registerLazySingleton<AccountsRemoteDataSource>(() => AccountsRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<AccountsRepository>(() => AccountsRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetMyAccountUseCase(sl()));
  sl.registerFactory(() => AccountCubit(getMyAccountUseCase: sl()));

  //PAYMENT TOKEN
  sl.registerLazySingleton<PaymentTokenRemoteDataSource>(() => PaymentTokenRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<PaymentTokenRepository>(() => PaymentTokenRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetMyPaymentTokenUseCase(sl()));
  sl.registerLazySingleton(() => FindReceiverByPaymentTokenUseCase(sl()));
  sl.registerFactory(() => PaymentTokenCubit(getMyPaymentTokenUseCase: sl()));

  //NOTIFICATIONS
  sl.registerLazySingleton<FirebaseMessaging>(() => FirebaseMessaging.instance);
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSourceImpl(firebaseMessaging: sl(), dio: sl<Dio>()),
  );
  sl.registerLazySingleton<NotificationsRepository>(() => NotificationsRepositoryImpl(sl()));
  sl.registerLazySingleton(() => InitializeNotificationsUseCase(sl()));
  sl.registerLazySingleton(() => RegisterDeviceTokenUseCase(sl()));
  sl.registerLazySingleton(() => HandleNotificationUseCase(sl()));
  sl.registerLazySingleton(
    () => NotificationsCubit(
      initializeNotificationsUseCase: sl(),
      registerDeviceTokenUseCase: sl(),
      handleNotificationUseCase: sl(),
    ),
  );
}
