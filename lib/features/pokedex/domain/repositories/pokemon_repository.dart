import 'package:poke_app/core/result.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';

abstract class PokemonRepository {
  Future<Result<PokemonPage, PokedexFailure>> getPokemonPage({
    required int offset,
    int limit = 20,
  });

  Future<Result<PokemonDetail, PokedexFailure>> getPokemonDetail(int id);
}
