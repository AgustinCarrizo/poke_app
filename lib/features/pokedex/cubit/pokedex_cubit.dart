import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:poke_app/core/result.dart';
import 'package:poke_app/features/pokedex/cubit/pokedex_state.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_summary.dart';
import 'package:poke_app/features/pokedex/domain/repositories/pokemon_repository.dart';

class PokedexCubit extends Cubit<PokedexState> {
  PokedexCubit(this._repository) : super(const PokedexLoading());

  final PokemonRepository _repository;

  Future<void> loadInitial() async {
    emit(const PokedexLoading());
    final result = await _repository.getPokemonPage(offset: 0);
    if (isClosed) {
      return;
    }
    switch (result) {
      case Ok(:final value):
        if (value.items.isEmpty) {
          emit(const PokedexEmpty());
          return;
        }
        emit(
          PokedexReady(
            items: value.items,
            hasMore: value.hasMore,
            nextOffset: value.nextOffset,
          ),
        );
      case Err(:final failure):
        emit(PokedexFailureState(failure.code));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PokedexReady) {
      return;
    }
    if (!current.hasMore || current.isLoadingMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));
    final result = await _repository.getPokemonPage(offset: current.nextOffset);
    if (isClosed) {
      return;
    }

    final latest = state;
    if (latest is! PokedexReady) {
      return;
    }

    switch (result) {
      case Ok(:final value):
        final merged = <PokemonSummary>[
          ...latest.items,
          ...value.items,
        ];
        emit(
          PokedexReady(
            items: merged,
            hasMore: value.hasMore,
            nextOffset: value.nextOffset,
          ),
        );
      case Err(:final failure):
        emit(
          latest.copyWith(
            isLoadingMore: false,
            loadMoreErrorCode: failure.code,
          ),
        );
    }
  }
}
