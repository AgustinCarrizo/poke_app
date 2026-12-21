class PokemonAbility {
  const PokemonAbility({
    required this.name,
    required this.isHidden,
  });

  final String name;
  final bool isHidden;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'isHidden': isHidden,
    };
  }

  factory PokemonAbility.fromJson(Map<String, dynamic> json) {
    return PokemonAbility(
      name: json['name'] as String,
      isHidden: json['isHidden'] as bool,
    );
  }
}

class PokemonStat {
  const PokemonStat({
    required this.name,
    required this.value,
  });

  final String name;
  final int value;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'value': value,
    };
  }

  factory PokemonStat.fromJson(Map<String, dynamic> json) {
    return PokemonStat(
      name: json['name'] as String,
      value: json['value'] as int,
    );
  }
}

class PokemonDetail {
  const PokemonDetail({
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

  String get displayName {
    if (name.isEmpty) {
      return name;
    }
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }

  String get formattedId => '#${id.toString().padLeft(3, '0')}';

  String get heightLabel {
    final height = heightDecimetres;
    if (height == null) {
      return 'Unknown';
    }
    return '${(height / 10).toStringAsFixed(1)} m';
  }

  String get weightLabel {
    final weight = weightHectograms;
    if (weight == null) {
      return 'Unknown';
    }
    return '${(weight / 10).toStringAsFixed(1)} kg';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'heightDecimetres': heightDecimetres,
      'weightHectograms': weightHectograms,
      'baseExperience': baseExperience,
      'types': types,
      'abilities': abilities.map((ability) => ability.toJson()).toList(),
      'stats': stats.map((stat) => stat.toJson()).toList(),
      'artworkUrl': artworkUrl,
    };
  }

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    return PokemonDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      heightDecimetres: json['heightDecimetres'] as int?,
      weightHectograms: json['weightHectograms'] as int?,
      baseExperience: json['baseExperience'] as int?,
      types: (json['types'] as List<dynamic>).cast<String>(),
      abilities: (json['abilities'] as List<dynamic>)
          .map((item) => PokemonAbility.fromJson(item as Map<String, dynamic>))
          .toList(),
      stats: (json['stats'] as List<dynamic>)
          .map((item) => PokemonStat.fromJson(item as Map<String, dynamic>))
          .toList(),
      artworkUrl: json['artworkUrl'] as String?,
    );
  }
}
