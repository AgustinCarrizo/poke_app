sealed class PokedexFailure {
  const PokedexFailure();

  String get code;
}

final class NetworkFailure extends PokedexFailure {
  const NetworkFailure();

  @override
  String get code => 'network.unavailable';
}

final class CacheMissFailure extends PokedexFailure {
  const CacheMissFailure();

  @override
  String get code => 'cache.miss';
}

final class ParseFailure extends PokedexFailure {
  const ParseFailure();

  @override
  String get code => 'parse.invalid';
}

final class NotFoundFailure extends PokedexFailure {
  const NotFoundFailure(this.id);

  final int id;

  @override
  String get code => 'pokemon.not_found';
}
