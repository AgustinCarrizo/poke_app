import 'package:flutter/material.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_summary.dart';
import 'package:poke_app/features/pokedex/presentation/widgets/pokemon_image.dart';

class PokemonCard extends StatelessWidget {
  const PokemonCard({
    required this.pokemon,
    required this.onTap,
    super.key,
  });

  final PokemonSummary pokemon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: '${pokemon.displayName}, ${pokemon.formattedId}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: PokemonImage(url: pokemon.imageUrl, size: 72),
                ),
                const SizedBox(height: 8),
                Text(
                  pokemon.formattedId,
                  style: theme.textTheme.labelMedium,
                ),
                Text(
                  pokemon.displayName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
