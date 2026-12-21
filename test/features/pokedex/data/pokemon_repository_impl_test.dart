import 'package:flutter_test/flutter_test.dart';
import 'package:poke_app/core/result.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_local_data_source.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_remote_data_source.dart';
import 'package:poke_app/features/pokedex/data/repositories/pokemon_repository_impl.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';

import '../../../fakes/fake_pokemon_repository.dart';

class _FakeRemote implements PokemonRemoteDataSource {
  _FakeRemote({this.page, this.detail});

  PokemonPage? page;
  PokemonDetail? detail;
  Object? error;

  @override
  Future<PokemonPage> fetchPage({
    required int offset,
    required int limit,
  }) async {
    final thrown = error;
    if (thrown != null) {
      throw thrown;
    }
    return page!;
  }

  @override
  Future<PokemonDetail> fetchDetail(int id) async {
    final thrown = error;
    if (thrown != null) {
      throw thrown;
    }
    return detail!;
  }
}

class _FakeLocal implements PokemonLocalDataSource {
  final Map<int, PokemonPage> pages = <int, PokemonPage>{};
  final Map<int, PokemonDetail> details = <int, PokemonDetail>{};

  @override
  Future<void> ensureSchema() async {}

  @override
  Future<PokemonPage?> readPage(int offset) async => pages[offset];

  @override
  Future<PokemonDetail?> readDetail(int id) async => details[id];

  @override
  Future<void> saveDetail(PokemonDetail detail) async {
    details[detail.id] = detail;
  }

  @override
  Future<void> savePage(PokemonPage page) async {
    pages[page.offset] = page;
  }
}

void main() {
  late _FakeRemote remote;
  late _FakeLocal local;
  late PokemonRepositoryImpl repository;

  final page = PokemonPage(
    items: [bulbasaurSummary()],
    offset: 0,
    hasMore: true,
  );

  setUp(() {
    remote = _FakeRemote(page: page, detail: bulbasaurDetail());
    local = _FakeLocal();
    repository = PokemonRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );
  });

  test('remote success writes the mapped page to cache', () async {
    final result = await repository.getPokemonPage(offset: 0);

    expect(result, isA<Ok<PokemonPage, PokedexFailure>>());
    expect(local.pages[0]?.items.first.name, 'bulbasaur');
  });

  test('remote failure reads the cached page', () async {
    local.pages[0] = page;
    remote.error = const NetworkFailure();

    final result = await repository.getPokemonPage(offset: 0);

    expect(result, isA<Ok<PokemonPage, PokedexFailure>>());
    final ok = result as Ok<PokemonPage, PokedexFailure>;
    expect(ok.value.items.first.id, 1);
  });

  test('remote failure with empty cache returns cache miss', () async {
    remote.error = const NetworkFailure();

    final result = await repository.getPokemonPage(offset: 0);

    expect(result, isA<Err<PokemonPage, PokedexFailure>>());
    final err = result as Err<PokemonPage, PokedexFailure>;
    expect(err.failure, isA<CacheMissFailure>());
  });

  test('remote detail success writes cache', () async {
    final result = await repository.getPokemonDetail(1);

    expect(result, isA<Ok<PokemonDetail, PokedexFailure>>());
    expect(local.details[1]?.name, 'bulbasaur');
  });

  test('remote detail failure reads the cached detail', () async {
    local.details[1] = bulbasaurDetail();
    remote.error = const NetworkFailure();

    final result = await repository.getPokemonDetail(1);

    expect(result, isA<Ok<PokemonDetail, PokedexFailure>>());
    final ok = result as Ok<PokemonDetail, PokedexFailure>;
    expect(ok.value.id, 1);
    expect(ok.value.name, 'bulbasaur');
  });

  test('remote detail failure with empty cache returns cache miss', () async {
    remote.error = const NetworkFailure();

    final result = await repository.getPokemonDetail(1);

    expect(result, isA<Err<PokemonDetail, PokedexFailure>>());
    final err = result as Err<PokemonDetail, PokedexFailure>;
    expect(err.failure, isA<CacheMissFailure>());
  });
}
