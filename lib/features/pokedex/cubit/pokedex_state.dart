import 'package:equatable/equatable.dart';
import 'package:poke_app/features/pokedex/domain/entities/pokemon_summary.dart';

sealed class PokedexState extends Equatable {
  const PokedexState();
}

final class PokedexLoading extends PokedexState {
  const PokedexLoading();

  @override
  List<Object?> get props => [];
}

final class PokedexEmpty extends PokedexState {
  const PokedexEmpty();

  @override
  List<Object?> get props => [];
}

final class PokedexFailureState extends PokedexState {
  const PokedexFailureState(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class PokedexReady extends PokedexState {
  const PokedexReady({
    required this.items,
    required this.hasMore,
    required this.nextOffset,
    this.isLoadingMore = false,
    this.loadMoreErrorCode,
  });

  final List<PokemonSummary> items;
  final bool hasMore;
  final int nextOffset;
  final bool isLoadingMore;
  final String? loadMoreErrorCode;

  PokedexReady copyWith({
    List<PokemonSummary>? items,
    bool? hasMore,
    int? nextOffset,
    bool? isLoadingMore,
    String? loadMoreErrorCode,
    bool clearLoadMoreError = false,
  }) {
    return PokedexReady(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      nextOffset: nextOffset ?? this.nextOffset,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreErrorCode:
          clearLoadMoreError ? null : loadMoreErrorCode ?? this.loadMoreErrorCode,
    );
  }

  @override
  List<Object?> get props => [
        items,
        hasMore,
        nextOffset,
        isLoadingMore,
        loadMoreErrorCode,
      ];
}
