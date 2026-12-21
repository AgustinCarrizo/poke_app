import 'package:poke_app/features/pokedex/domain/entities/pokemon_detail.dart';
import 'package:poke_app/features/pokedex/domain/failures/pokedex_failure.dart';

class PokemonDetailDto {
  const PokemonDetailDto({
    required this.id,
    required this.name,
    required this.heightDecimetres,
    required this.weightHectograms,
    required this.baseExperience,
    required this.types,
    required this.abilities,
    required this.stats,
    required this.artworkUrl,
  });

  final int id;
  final String name;
  final int? heightDecimetres;
  final int? weightHectograms;
  final int? baseExperience;
  final List<String> types;
  final List<PokemonAbility> abilities;
  final List<PokemonStat> stats;
  final String? artworkUrl;

  factory PokemonDetailDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! int || name is! String || name.isEmpty) {
      throw const ParseFailure();
    }

    return PokemonDetailDto(
      id: id,
      name: name,
      heightDecimetres: json['height'] as int?,
      weightHectograms: json['weight'] as int?,
      baseExperience: json['base_experience'] as int?,
      types: _readTypes(json['types']),
      abilities: _readAbilities(json['abilities']),
      stats: _readStats(json['stats']),
      artworkUrl: _readArtworkUrl(json['sprites']),
    );
  }

  PokemonDetail toEntity() {
    return PokemonDetail(
      id: id,
      name: name,
      heightDecimetres: heightDecimetres,
      weightHectograms: weightHectograms,
      baseExperience: baseExperience,
      types: types,
      abilities: abilities,
      stats: stats,
      artworkUrl: artworkUrl,
    );
  }
}

List<String> _readTypes(Object? raw) {
  if (raw is! List<dynamic>) {
    return const <String>[];
  }
  final types = <String>[];
  for (final item in raw) {
    if (item is! Map<String, dynamic>) {
      continue;
    }
    final type = item['type'];
    if (type is Map<String, dynamic> && type['name'] is String) {
      types.add(type['name'] as String);
    }
  }
  return types;
}

List<PokemonAbility> _readAbilities(Object? raw) {
  if (raw is! List<dynamic>) {
    return const <PokemonAbility>[];
  }
  final abilities = <PokemonAbility>[];
  for (final item in raw) {
    if (item is! Map<String, dynamic>) {
      continue;
    }
    final ability = item['ability'];
    if (ability is Map<String, dynamic> && ability['name'] is String) {
      abilities.add(
        PokemonAbility(
          name: ability['name'] as String,
          isHidden: item['is_hidden'] == true,
        ),
      );
    }
  }
  return abilities;
}

List<PokemonStat> _readStats(Object? raw) {
  if (raw is! List<dynamic>) {
    return const <PokemonStat>[];
  }
  final stats = <PokemonStat>[];
  for (final item in raw) {
    if (item is! Map<String, dynamic>) {
      continue;
    }
    final stat = item['stat'];
    final value = item['base_stat'];
    if (stat is Map<String, dynamic> &&
        stat['name'] is String &&
        value is int) {
      stats.add(PokemonStat(name: stat['name'] as String, value: value));
    }
  }
  return stats;
}

String? _readArtworkUrl(Object? rawSprites) {
  if (rawSprites is! Map<String, dynamic>) {
    return null;
  }
  final other = rawSprites['other'];
  if (other is Map<String, dynamic>) {
    final artwork = other['official-artwork'];
    if (artwork is Map<String, dynamic> && artwork['front_default'] is String) {
      return artwork['front_default'] as String;
    }
  }
  final fallback = rawSprites['front_default'];
  return fallback is String ? fallback : null;
}
