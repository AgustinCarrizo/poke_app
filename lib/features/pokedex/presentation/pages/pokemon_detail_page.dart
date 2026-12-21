import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:poke_app/features/pokedex/cubit/pokemon_detail_cubit.dart';
import 'package:poke_app/features/pokedex/cubit/pokemon_detail_state.dart';
import 'package:poke_app/features/pokedex/domain/repositories/pokemon_repository.dart';
import 'package:poke_app/features/pokedex/presentation/widgets/pokemon_detail_body.dart';
import 'package:poke_app/features/pokedex/presentation/widgets/status_views.dart';

class PokemonDetailPage extends StatelessWidget {
  const PokemonDetailPage({
    required this.pokemonId,
    this.embedded = false,
    super.key,
  });

  final int pokemonId;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey<int>(pokemonId),
      create: (context) => PokemonDetailCubit(
        repository: context.read<PokemonRepository>(),
        pokemonId: pokemonId,
      )..load(),
      child: PokemonDetailView(embedded: embedded),
    );
  }
}

class PokemonDetailView extends StatelessWidget {
  const PokemonDetailView({
    required this.embedded,
    super.key,
  });

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final body = BlocBuilder<PokemonDetailCubit, PokemonDetailState>(
      builder: (context, state) {
        return switch (state) {
          PokemonDetailLoading() => const LoadingView(),
          PokemonDetailFailureState(:final code) => ErrorView(
              code: code,
              onRetry: () => context.read<PokemonDetailCubit>().load(),
            ),
          PokemonDetailReady(:final detail) => PokemonDetailBody(detail: detail),
        };
      },
    );

    if (embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pokémon detail') ,centerTitle: true,),
      body: body,
    );
  }
}
