import 'package:equatable/equatable.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';

sealed class PokemonDetailState extends Equatable {
  const PokemonDetailState();
}

final class PokemonDetailLoading extends PokemonDetailState {
  const PokemonDetailLoading();

  @override
  List<Object?> get props => [];
}

final class PokemonDetailFailureState extends PokemonDetailState {
  const PokemonDetailFailureState(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class PokemonDetailReady extends PokemonDetailState {
  const PokemonDetailReady(this.detail);

  final PokemonDetail detail;

  @override
  List<Object?> get props => [detail.id, detail.name];
}
