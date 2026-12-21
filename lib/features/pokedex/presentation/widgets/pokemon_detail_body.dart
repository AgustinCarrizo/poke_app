import 'package:flutter/material.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/presentation/widgets/pokemon_image.dart';

class PokemonDetailBody extends StatelessWidget {
  const PokemonDetailBody({
    required this.detail,
    super.key,
  });

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: PokemonImage(url: detail.artworkUrl, size: 180),
        ),
        const SizedBox(height: 16),
        Text(
          detail.formattedId,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge,
        ),
        Text(
          detail.displayName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            for (final type in detail.types) Chip(label: Text(type)),
          ],
        ),
        const SizedBox(height: 24),
        _InfoRow(label: 'Height', value: detail.heightLabel),
        _InfoRow(label: 'Weight', value: detail.weightLabel),
        _InfoRow(
          label: 'Base experience',
          value: detail.baseExperience?.toString() ?? 'Unknown',
        ),
        const SizedBox(height: 16),
        Text('Abilities', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final ability in detail.abilities)
          Text(
            ability.isHidden ? '${ability.name} (hidden)' : ability.name,
          ),
        const SizedBox(height: 16),
        Text('Stats', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final stat in detail.stats)
          _InfoRow(label: stat.name, value: '${stat.value}'),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value),
        ],
      ),
    );
  }
}
