import 'package:bloc_test/bloc_test.dart';
import 'package:poke_app/features/pokedex/cubit/pokedex_cubit.dart';
import 'package:poke_app/features/pokedex/cubit/pokedex_state.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_local_data_source.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_remote_data_source.dart';
import 'package:poke_app/features/pokedex/data/repositories/pokemon_repository_impl.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_summary.dart';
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

class _CachedLocal implements PokemonLocalDataSource {
  _CachedLocal(this.page);

  final PokemonPage page;

  @override
  Future<void> ensureSchema() async {}

  @override
  Future<PokemonPage?> readPage(int offset) async {
    return offset == page.offset ? page : null;
  }

  @override
  Future<PokemonDetail?> readDetail(int id) async => null;

  @override
  Future<void> saveDetail(PokemonDetail detail) async {}

  @override
  Future<void> savePage(PokemonPage page) async {}
}

void main() {
  final firstPage = PokemonPage(
    items: [bulbasaurSummary()],
    offset: 0,
    hasMore: true,
  );
  final secondPage = PokemonPage(
    items: const [
      PokemonSummary(
        id: 2,
        name: 'ivysaur',
        imageUrl: 'https://example.com/2.png',
      ),
    ],
    offset: 1,
    hasMore: false,
  );

  blocTest<PokedexCubit, PokedexState>(
    'loads the first page',
    build: () => PokedexCubit(
      FakePokemonRepository(pages: <int, PokemonPage>{0: firstPage}),
    ),
    act: (cubit) => cubit.loadInitial(),
    expect: () => <PokedexState>[
      const PokedexLoading(),
      PokedexReady(
        items: firstPage.items,
        hasMore: true,
        nextOffset: 1,
      ),
    ],
  );

  blocTest<PokedexCubit, PokedexState>(
    'appends the next page on infinite scroll',
    build: () => PokedexCubit(
      FakePokemonRepository(
        pages: <int, PokemonPage>{
          0: firstPage,
          1: secondPage,
        },
      ),
    ),
    act: (cubit) async {
      await cubit.loadInitial();
      await cubit.loadMore();
    },
    expect: () => <PokedexState>[
      const PokedexLoading(),
      PokedexReady(
        items: firstPage.items,
        hasMore: true,
        nextOffset: 1,
      ),
      PokedexReady(
        items: firstPage.items,
        hasMore: true,
        nextOffset: 1,
        isLoadingMore: true,
      ),
      PokedexReady(
        items: [...firstPage.items, ...secondPage.items],
        hasMore: false,
        nextOffset: 2,
      ),
    ],
  );

  blocTest<PokedexCubit, PokedexState>(
    'emits empty when the first page has no items',
    build: () => PokedexCubit(
      FakePokemonRepository(
        pages: <int, PokemonPage>{
          0: const PokemonPage(items: [], offset: 0, hasMore: false),
        },
      ),
    ),
    act: (cubit) => cubit.loadInitial(),
    expect: () => const <PokedexState>[
      PokedexLoading(),
      PokedexEmpty(),
    ],
  );

  blocTest<PokedexCubit, PokedexState>(
    'shows cached items when the remote request fails',
    build: () => PokedexCubit(
      PokemonRepositoryImpl(
        remoteDataSource: _OfflineRemote(),
        localDataSource: _CachedLocal(firstPage),
      ),
    ),
    act: (cubit) => cubit.loadInitial(),
    expect: () => <PokedexState>[
      const PokedexLoading(),
      PokedexReady(
        items: firstPage.items,
        hasMore: true,
        nextOffset: 1,
      ),
    ],
  );

  blocTest<PokedexCubit, PokedexState>(
    'emits failure when the repository cannot load',
    build: () => PokedexCubit(
      FakePokemonRepository(pageFailure: const CacheMissFailure()),
    ),
    act: (cubit) => cubit.loadInitial(),
    expect: () => const <PokedexState>[
      PokedexLoading(),
      PokedexFailureState('cache.miss'),
    ],
  );
}
