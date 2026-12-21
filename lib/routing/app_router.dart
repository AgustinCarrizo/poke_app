import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:poke_app/features/pokedex/presentation/pages/pokedex_page.dart';
import 'package:poke_app/routing/routes.dart';

GoRouter createAppRouter() {
  return GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: Routes.pokedex,
        builder: (context, state) => const PokedexPage(),
        routes: <RouteBase>[
          GoRoute(
            path: 'pokemon/:id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              if (id == null) {
                return const Scaffold(
                  body: Center(child: Text('Invalid Pokémon id.')),
                );
              }
              return PokedexPage(selectedId: id);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not found')),
        body: const Center(child: Text('This page does not exist.')),
      );
    },
  );
}
