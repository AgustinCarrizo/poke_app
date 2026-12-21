import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:poke_app/features/pokedex/cubit/pokedex_cubit.dart';
import 'package:poke_app/features/pokedex/domain/repositories/pokemon_repository.dart';
import 'package:poke_app/routing/app_router.dart';

class PokedexApp extends StatefulWidget {
  const PokedexApp({
    required this.repository,
    super.key,
  });

  final PokemonRepository repository;

  @override
  State<PokedexApp> createState() => _PokedexAppState();
}

class _PokedexAppState extends State<PokedexApp> {
  late final _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PokemonRepository>.value(
      value: widget.repository,
      child: BlocProvider(
        create: (_) => PokedexCubit(widget.repository)..loadInitial(),
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Pokédex',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFCC0000)),
            useMaterial3: true,
          ),
          routerConfig: _router,
        ),
      ),
    );
  }
}
