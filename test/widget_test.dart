import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poke_app/app.dart';
import 'package:poke_app/features/pokedex/cubit/pokedex_cubit.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_local_data_source.dart';
import 'package:poke_app/features/pokedex/data/datasources/pokemon_remote_data_source.dart';
import 'package:poke_app/features/pokedex/data/repositories/pokemon_repository_impl.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/presentation/pages/pokemon_detail_page.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_page.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';

import 'fakes/fake_pokemon_repository.dart';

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
  _CachedLocal({
    required this.page,
    required this.detail,
  });

  final PokemonPage page;
  final PokemonDetail detail;

  @override
  Future<void> ensureSchema() async {}

  @override
  Future<PokemonPage?> readPage(int offset) async {
    return offset == page.offset ? page : null;
  }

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
  Future<void> pumpApp(
    WidgetTester tester,
    FakePokemonRepository repository,
  ) async {
    await tester.pumpWidget(PokedexApp(repository: repository));
    await tester.pump();
  }

  testWidgets('shows loading then the first page', (tester) async {
    final repository = FakePokemonRepository(
      pages: <int, PokemonPage>{
        0: PokemonPage(
          items: [bulbasaurSummary()],
          offset: 0,
          hasMore: false,
        ),
      },
    );

    await tester.pumpWidget(PokedexApp(repository: repository));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump();
    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.text('#001'), findsOneWidget);
  });

  testWidgets('shows empty state', (tester) async {
    await pumpApp(
      tester,
      FakePokemonRepository(
        pages: <int, PokemonPage>{
          0: const PokemonPage(items: [], offset: 0, hasMore: false),
        },
      ),
    );

    expect(find.text('No Pokémon found.'), findsOneWidget);
  });

  testWidgets('shows error and retries', (tester) async {
    final repository = FakePokemonRepository(
      pageFailure: const CacheMissFailure(),
    );

    await pumpApp(tester, repository);
    expect(find.text('Retry'), findsOneWidget);

    repository.pageFailure = null;
    repository.pages[0] = PokemonPage(
      items: [bulbasaurSummary()],
      offset: 0,
      hasMore: false,
    );
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.text('Bulbasaur'), findsOneWidget);
  });

  testWidgets('keeps current items visible while the next page loads', (
    tester,
  ) async {
    final repository = FakePokemonRepository(
      pages: <int, PokemonPage>{
        0: PokemonPage(
          items: [bulbasaurSummary()],
          offset: 0,
          hasMore: true,
        ),
        1: PokemonPage(
          items: [ivysaurSummary()],
          offset: 1,
          hasMore: false,
        ),
      },
    )..nextPageDelay = const Duration(milliseconds: 50);

    await pumpApp(tester, repository);
    expect(find.text('Bulbasaur'), findsOneWidget);

    final context = tester.element(find.text('Bulbasaur'));
    context.read<PokedexCubit>().loadMore();
    await tester.pump();

    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.text('Ivysaur'), findsOneWidget);
  });

  testWidgets('shows cached list and detail when the remote request fails', (
    tester,
  ) async {
    final page = PokemonPage(
      items: [bulbasaurSummary()],
      offset: 0,
      hasMore: false,
    );

    await tester.pumpWidget(
      PokedexApp(
        repository: PokemonRepositoryImpl(
          remoteDataSource: _OfflineRemote(),
          localDataSource: _CachedLocal(
            page: page,
            detail: bulbasaurDetail(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.text('#001'), findsOneWidget);

    await tester.tap(find.text('Bulbasaur'));
    await tester.pumpAndSettle();

    expect(find.text('Abilities'), findsOneWidget);
    expect(find.text('overgrow'), findsOneWidget);
  });

  testWidgets('opens detail from the list', (tester) async {
    await pumpApp(
      tester,
      FakePokemonRepository(
        pages: <int, PokemonPage>{
          0: PokemonPage(
            items: [bulbasaurSummary()],
            offset: 0,
            hasMore: false,
          ),
        },
        details: <int, PokemonDetail>{1: bulbasaurDetail()},
      ),
    );

    await tester.tap(find.text('Bulbasaur'));
    await tester.pumpAndSettle();

    expect(find.text('Abilities'), findsOneWidget);
    expect(find.text('overgrow'), findsOneWidget);
  });

  testWidgets('wide layout replaces detail instead of stacking pages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(
      tester,
      FakePokemonRepository(
        pages: <int, PokemonPage>{
          0: PokemonPage(
            items: [bulbasaurSummary(), ivysaurSummary()],
            offset: 0,
            hasMore: false,
          ),
        },
        details: <int, PokemonDetail>{
          1: bulbasaurDetail(),
          2: ivysaurDetail(),
        },
      ),
    );

    await tester.tap(find.text('Bulbasaur'));
    await tester.pumpAndSettle();
    expect(find.text('Bulbasaur'), findsWidgets);

    await tester.tap(find.text('Ivysaur'));
    await tester.pumpAndSettle();

    expect(find.text('Ivysaur'), findsWidgets);
    expect(
      find.byType(PokemonDetailPage, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('compact landscape shows the list and opens detail', (
    tester,
  ) async {
    _setSurface(tester, const Size(667, 375));

    await pumpApp(
      tester,
      FakePokemonRepository(
        pages: <int, PokemonPage>{
          0: PokemonPage(
            items: [bulbasaurSummary(), ivysaurSummary()],
            offset: 0,
            hasMore: false,
          ),
        },
        details: <int, PokemonDetail>{1: bulbasaurDetail()},
      ),
    );

    expect(find.text('Pokédex'), findsOneWidget);
    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.text('Select a Pokémon to see its details.'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Bulbasaur'));
    await tester.pumpAndSettle();

    expect(find.text('Pokémon detail'), findsOneWidget);
    expect(find.text('Bulbasaur'), findsWidgets);
    await _revealDetailText(tester, 'overgrow');
    expect(find.text('Abilities'), findsOneWidget);
    expect(find.text('overgrow'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide landscape keeps list and detail side by side', (
    tester,
  ) async {
    _setSurface(tester, const Size(844, 390));

    await pumpApp(
      tester,
      FakePokemonRepository(
        pages: <int, PokemonPage>{
          0: PokemonPage(
            items: [bulbasaurSummary(), ivysaurSummary()],
            offset: 0,
            hasMore: false,
          ),
        },
        details: <int, PokemonDetail>{
          1: bulbasaurDetail(),
          2: ivysaurDetail(),
        },
      ),
    );

    expect(find.text('Pokédex'), findsOneWidget);
    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.text('Select a Pokémon to see its details.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Bulbasaur'));
    await tester.pumpAndSettle();

    expect(find.text('Bulbasaur'), findsWidgets);
    expect(find.text('Ivysaur'), findsOneWidget);
    await _revealDetailText(tester, 'Abilities');
    expect(find.text('Abilities'), findsOneWidget);
    expect(
      find.byType(PokemonDetailPage, skipOffstage: false),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

void _setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _revealDetailText(WidgetTester tester, String text) async {
  final detailScrollable = find.descendant(
    of: find.byType(PokemonDetailPage),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(
    find.text(text),
    80,
    scrollable: detailScrollable,
  );
}
