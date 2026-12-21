import 'package:equatable/equatable.dart';

class PokemonSummary extends Equatable {
  const PokemonSummary({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final String imageUrl;

  String get displayName {
    if (name.isEmpty) {
      return name;
    }
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }

  String get formattedId => '#${id.toString().padLeft(3, '0')}';

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
    };
  }

  factory PokemonSummary.fromJson(Map<String, dynamic> json) {
    return PokemonSummary(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }

  @override
  List<Object?> get props => [id, name, imageUrl];
}
