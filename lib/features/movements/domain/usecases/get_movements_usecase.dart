import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/core/usecase/usecase.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movements_page_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/repositories/movements_repository.dart';

/// Returns a paginated list of movements.
class GetMovementsUseCase implements UseCase<MovementsPageEntity, GetMovementsParams> {
  const GetMovementsUseCase(this.repository);

  final MovementsRepository repository;

  @override
  Future<Either<Failure, MovementsPageEntity>> call(GetMovementsParams params) {
    return repository.getMovements(
      search: params.search,
      type: params.type,
      status: params.status,
      page: params.page,
      limit: params.limit,
    );
  }
}

class GetMovementsParams extends Equatable {
  const GetMovementsParams({this.search, this.type, this.status, this.page = 1, this.limit = 20});

  final String? search;
  final String? type;
  final String? status;
  final int page;
  final int? limit;

  @override
  List<Object?> get props => [search, type, status, page, limit];
}
