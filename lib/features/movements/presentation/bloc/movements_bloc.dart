import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ligo_wallet_app/core/error/failure.dart';
import 'package:ligo_wallet_app/features/movements/domain/entities/movement_entity.dart';
import 'package:ligo_wallet_app/features/movements/domain/usecases/get_movements_usecase.dart';

part 'movements_event.dart';
part 'movements_state.dart';

class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc({required this.getMovementsUseCase})
    : super(const MovementsInitial()) {
    on<RecentMovementsRequested>(_onRecentRequested);
    on<MovementsRequested>(_onRequested);
    on<MovementsRefreshed>(_onRefreshed);
    on<MovementsSearchChanged>(_onSearchChanged);
    on<MovementsTypeChanged>(_onTypeChanged);
  }

  final GetMovementsUseCase getMovementsUseCase;

  String? _search;
  String? _type;
  bool _recentOnly = false;

  Future<void> _onRecentRequested(
    RecentMovementsRequested event,
    Emitter<MovementsState> emit,
  ) async {
    _recentOnly = true;
    _search = null;
    _type = null;

    emit(const MovementsLoading());

    await _load(emit);
  }

  Future<void> _onRequested(
    MovementsRequested event,
    Emitter<MovementsState> emit,
  ) async {
    _recentOnly = false;
    emit(const MovementsLoading());
    await _load(emit);
  }

  Future<void> _onRefreshed(
    MovementsRefreshed event,
    Emitter<MovementsState> emit,
  ) async {
    await _load(emit, isRefresh: true);
  }

  Future<void> _onSearchChanged(
    MovementsSearchChanged event,
    Emitter<MovementsState> emit,
  ) async {
    _search = event.search;
    emit(const MovementsLoading());
    await _load(emit);
  }

  Future<void> _onTypeChanged(
    MovementsTypeChanged event,
    Emitter<MovementsState> emit,
  ) async {
    _type = event.type;
    emit(const MovementsLoading());
    await _load(emit);
  }

  Future<void> _load(
    Emitter<MovementsState> emit, {
    bool isRefresh = false,
  }) async {
    final result = await getMovementsUseCase(
      GetMovementsParams(
        search: _search,
        type: _type,
        limit: _recentOnly ? 3 : null,
      ),
    );

    result.fold(
      (failure) => emit(MovementsFailure(failure)),
      (page) => emit(
        MovementsSuccess(
          items: page.items,
          total: page.total,
          selectedType: _type,
          search: _search,
        ),
      ),
    );
  }
}
