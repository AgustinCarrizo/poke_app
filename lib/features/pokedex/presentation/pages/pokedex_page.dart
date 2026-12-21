import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:poke_app/features/pokedex/cubit/pokedex_cubit.dart';
import 'package:poke_app/features/pokedex/cubit/pokedex_state.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_summary.dart';
import 'package:poke_app/features/pokedex/presentation/pages/pokemon_detail_page.dart';
import 'package:poke_app/features/pokedex/presentation/widgets/pokemon_card.dart';
import 'package:poke_app/features/pokedex/presentation/widgets/status_views.dart';
import 'package:poke_app/routing/routes.dart';

class PokedexPage extends StatelessWidget {
  const PokedexPage({this.selectedId, super.key});

  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 840;
        if (!isWide && selectedId != null) {
          return PokemonDetailPage(pokemonId: selectedId!);
        }

        final list = const PokedexListPane();
        if (!isWide) {
          return Scaffold(
            appBar: AppBar(title: const Text('Pokédex'), centerTitle: true),
            body: list,
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Pokédex'), centerTitle: true),
          body: Row(
            children: [
              Expanded(flex: 3, child: list),
              const VerticalDivider(width: 1),
              Expanded(
                flex: 4,
                child: selectedId == null
                    ? const DetailPlaceholder()
                    : PokemonDetailPage(pokemonId: selectedId!, embedded: true),
              ),
            ],
          ),
        );
      },
    );
  }
}

class PokedexListPane extends StatefulWidget {
  const PokedexListPane({super.key});

  @override
  State<PokedexListPane> createState() => _PokedexListPaneState();
}

class _PokedexListPaneState extends State<PokedexListPane> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      context.read<PokedexCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PokedexCubit, PokedexState>(
      buildWhen: _shouldRebuildList,
      builder: (context, state) {
        return switch (state) {
          PokedexLoading() => const LoadingView(),
          PokedexEmpty() => const EmptyView(),
          PokedexFailureState(:final code) => ErrorView(
            code: code,
            onRetry: () => context.read<PokedexCubit>().loadInitial(),
          ),
          PokedexReady(:final items) => PokemonGrid(
            items: items,
            controller: _scrollController,
          ),
        };
      },
    );
  }
}

bool _shouldRebuildList(PokedexState previous, PokedexState current) {
  if (previous is PokedexReady && current is PokedexReady) {
    return !listEquals(previous.items, current.items);
  }
  return previous != current;
}

class PokemonGrid extends StatelessWidget {
  const PokemonGrid({
    required this.items,
    required this.controller,
    super.key,
  });

  final List<PokemonSummary> items;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 160).floor().clamp(2, 6);
        return CustomScrollView(
          controller: controller,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final pokemon = items[index];
                  return PokemonCard(
                    key: ValueKey<int>(pokemon.id),
                    pokemon: pokemon,
                    onTap: () => _openDetail(context, pokemon),
                  );
                }, childCount: items.length),
              ),
            ),
            const SliverToBoxAdapter(child: PokemonGridFooter()),
          ],
        );
      },
    );
  }

  void _openDetail(BuildContext context, PokemonSummary pokemon) {
    final location = Routes.pokemon(pokemon.id);
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    if (isWide) {
      context.go(location);
      return;
    }
    context.push(location);
  }
}

class PokemonGridFooter extends StatelessWidget {
  const PokemonGridFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PokedexCubit, PokedexState>(
      buildWhen: _shouldRebuildFooter,
      builder: (context, state) {
        if (state is! PokedexReady) {
          return const SizedBox.shrink();
        }
        if (state.isLoadingMore) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final errorCode = state.loadMoreErrorCode;
        if (errorCode != null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: ErrorView(
              code: errorCode,
              onRetry: () => context.read<PokedexCubit>().loadMore(),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

bool _shouldRebuildFooter(PokedexState previous, PokedexState current) {
  final previousReady = previous is PokedexReady ? previous : null;
  final currentReady = current is PokedexReady ? current : null;
  return previousReady?.isLoadingMore != currentReady?.isLoadingMore ||
      previousReady?.loadMoreErrorCode != currentReady?.loadMoreErrorCode;
}
