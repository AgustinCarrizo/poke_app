import 'package:poke_app/core/result.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_summary.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';
import 'package:poke_app/features/pokedex/domain/repositories/pokemon_repository.dart';

class FakePokemonRepository implements PokemonRepository {
  FakePokemonRepository({
    Map<int, PokemonPage>? pages,
    Map<int, PokemonDetail>? details,
    this.pageFailure,
    this.detailFailure,
  })  : pages = pages ?? <int, PokemonPage>{},
        details = details ?? <int, PokemonDetail>{};

  final Map<int, PokemonPage> pages;
  final Map<int, PokemonDetail> details;
  PokedexFailure? pageFailure;
  PokedexFailure? detailFailure;
  Duration nextPageDelay = Duration.zero;
  final List<int> requestedOffsets = <int>[];

  @override
  Future<Result<PokemonPage, PokedexFailure>> getPokemonPage({
    required int offset,
    int limit = 20,
  }) async {
    requestedOffsets.add(offset);
    if (offset > 0 && nextPageDelay > Duration.zero) {
      await Future<void>.delayed(nextPageDelay);
    }
    final failure = pageFailure;
    if (failure != null) {
      return Err(failure);
    }
    final page = pages[offset];
    if (page == null) {
      return const Err(CacheMissFailure());
    }
    return Ok(page);
  }

  @override
  Future<Result<PokemonDetail, PokedexFailure>> getPokemonDetail(int id) async {
    final failure = detailFailure;
    if (failure != null) {
      return Err(failure);
    }
    final detail = details[id];
    if (detail == null) {
      return Err(NotFoundFailure(id));
    }
    return Ok(detail);
  }
}

PokemonSummary bulbasaurSummary() {
  return const PokemonSummary(
    id: 1,
    name: 'bulbasaur',
    imageUrl: 'https://example.com/1.png',
  );
}

PokemonSummary ivysaurSummary() {
  return const PokemonSummary(
    id: 2,
    name: 'ivysaur',
    imageUrl: 'https://example.com/2.png',
  );
}

PokemonDetail ivysaurDetail() {
  return const PokemonDetail(
    id: 2,
    name: 'ivysaur',
    heightDecimetres: 10,
    weightHectograms: 130,
    baseExperience: 142,
    types: <String>['grass', 'poison'],
    abilities: <PokemonAbility>[
      PokemonAbility(name: 'overgrow', isHidden: false),
    ],
    stats: <PokemonStat>[
      PokemonStat(name: 'hp', value: 60),
    ],
    artworkUrl: 'https://example.com/2.png',
  );
}

PokemonDetail bulbasaurDetail() {
  return const PokemonDetail(
    id: 1,
    name: 'bulbasaur',
    heightDecimetres: 7,
    weightHectograms: 69,
    baseExperience: 64,
    types: <String>['grass', 'poison'],
    abilities: <PokemonAbility>[
      PokemonAbility(name: 'overgrow', isHidden: false),
    ],
    stats: <PokemonStat>[
      PokemonStat(name: 'hp', value: 45),
    ],
    artworkUrl: 'https://example.com/1.png',
  );
}
