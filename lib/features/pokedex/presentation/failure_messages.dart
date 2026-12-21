String messageForFailure(String code) {
  return switch (code) {
    'network.unavailable' => 'Could not reach PokéAPI. Check your connection.',
    'cache.miss' => 'No saved Pokédex data is available offline.',
    'parse.invalid' => 'PokéAPI returned data this app could not read.',
    'pokemon.not_found' => 'That Pokémon could not be found.',
    _ => 'Something went wrong. Try again.',
  };
}
