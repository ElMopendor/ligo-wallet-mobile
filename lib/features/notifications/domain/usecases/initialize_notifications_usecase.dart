import 'package:dartz/dartz.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/notifications/domain/repositories/notifications_repository.dart';

/// Initializes push notification permissions and platform configuration.
class InitializeNotificationsUseCase implements UseCase<Unit, NoParams> {
  const InitializeNotificationsUseCase(this.repository);

  final NotificationsRepository repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return repository.initialize();
  }
}
