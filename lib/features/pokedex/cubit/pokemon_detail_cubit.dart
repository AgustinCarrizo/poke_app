import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:poke_app/core/result.dart';
import 'package:poke_app/features/pokedex/cubit/pokemon_detail_state.dart';
import 'package:poke_app/features/pokedex/domain/repositories/pokemon_repository.dart';

class PokemonDetailCubit extends Cubit<PokemonDetailState> {
  PokemonDetailCubit({
    required this.repository,
    required this.pokemonId,
  }) : super(const PokemonDetailLoading());

  final PokemonRepository repository;
  final int pokemonId;

  Future<void> load() async {
    emit(const PokemonDetailLoading());
    final result = await repository.getPokemonDetail(pokemonId);
    if (isClosed) {
      return;
    }
    switch (result) {
      case Ok(:final value):
        emit(PokemonDetailReady(value));
      case Err(:final failure):
        emit(PokemonDetailFailureState(failure.code));
    }
  }
}
