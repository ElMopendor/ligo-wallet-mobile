import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/notifications/domain/repositories/notifications_repository.dart';

/// Registers the current device token in the backend.
class RegisterDeviceTokenUseCase implements UseCase<Unit, RegisterDeviceTokenParams> {
  const RegisterDeviceTokenUseCase(this.repository);

  final NotificationsRepository repository;

  @override
  Future<Either<Failure, Unit>> call(RegisterDeviceTokenParams params) async {
    String? token = params.token;

    if (token == null || token.trim().isEmpty) {
      final tokenResult = await repository.getDeviceToken();

      final failure = tokenResult.fold<Failure?>((failure) => failure, (_) => null);

      if (failure != null) {
        return Left(failure);
      }

      token = tokenResult.getOrElse(() => null);
    }

    if (token == null || token.trim().isEmpty) {
      return const Left(Failure(message: 'No se pudo obtener el token de notificaciones.'));
    }

    return repository.registerDeviceToken(token: token.trim(), platform: params.platform);
  }
}

class RegisterDeviceTokenParams extends Equatable {
  const RegisterDeviceTokenParams({required this.platform, this.token});

  final String platform;
  final String? token;

  @override
  List<Object?> get props => [platform, token];
}
