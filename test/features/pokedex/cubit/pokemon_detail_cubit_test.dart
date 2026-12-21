import 'package:bloc_test/bloc_test.dart';
import 'package:poke_app/features/pokedex/cubit/pokemon_detail_cubit.dart';
import 'package:poke_app/features/pokedex/cubit/pokemon_detail_state.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_local_data_source.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_remote_data_source.dart';
import 'package:poke_app/features/pokedex/data/repositories/pokemon_repository_impl.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';

import '../../../fakes/fake_pokemon_repository.dart';

class _OfflineRemote implements PokemonRemoteDataSource {
  @override
  Future<PokemonPage> fetchPage({
    required int offset,
    required int limit,
  }) {
    throw const NetworkFailure();
  }

  @override
  Future<PokemonDetail> fetchDetail(int id) {
    throw const NetworkFailure();
  }
}

class _CachedDetailLocal implements PokemonLocalDataSource {
  _CachedDetailLocal(this.detail);

  final PokemonDetail detail;

  @override
  Future<void> ensureSchema() async {}

  @override
  Future<PokemonPage?> readPage(int offset) async => null;

  @override
  Future<PokemonDetail?> readDetail(int id) async {
    return id == detail.id ? detail : null;
  }

  @override
  Future<void> saveDetail(PokemonDetail detail) async {}

  @override
  Future<void> savePage(PokemonPage page) async {}
}

void main() {
  blocTest<PokemonDetailCubit, PokemonDetailState>(
    'loads detail by id',
    build: () => PokemonDetailCubit(
      repository: FakePokemonRepository(
        details: <int, PokemonDetail>{1: bulbasaurDetail()},
      ),
      pokemonId: 1,
    ),
    act: (cubit) => cubit.load(),
    expect: () => <PokemonDetailState>[
      const PokemonDetailLoading(),
      PokemonDetailReady(bulbasaurDetail()),
    ],
  );

  blocTest<PokemonDetailCubit, PokemonDetailState>(
    'emits failure when detail cannot be loaded',
    build: () => PokemonDetailCubit(
      repository: FakePokemonRepository(
        detailFailure: const CacheMissFailure(),
      ),
      pokemonId: 1,
    ),
    act: (cubit) => cubit.load(),
    expect: () => const <PokemonDetailState>[
      PokemonDetailLoading(),
      PokemonDetailFailureState('cache.miss'),
    ],
  );

  blocTest<PokemonDetailCubit, PokemonDetailState>(
    'shows cached detail when the remote request fails',
    build: () => PokemonDetailCubit(
      repository: PokemonRepositoryImpl(
        remoteDataSource: _OfflineRemote(),
        localDataSource: _CachedDetailLocal(bulbasaurDetail()),
      ),
      pokemonId: 1,
    ),
    act: (cubit) => cubit.load(),
    expect: () => <PokemonDetailState>[
      const PokemonDetailLoading(),
      PokemonDetailReady(bulbasaurDetail()),
    ],
  );
}
