import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/post_model.dart';
import '../../repositories/feed_repository.dart';

abstract class FeedEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchFeed extends FeedEvent {
  final bool isRefresh;
  FetchFeed({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}

class LoadMoreFeed extends FeedEvent {}

abstract class FeedState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FeedInitial extends FeedState {}

class FeedLoading extends FeedState {}

class FeedLoaded extends FeedState {
  final List<Post> posts;
  final bool hasReachedMax;

  FeedLoaded({required this.posts, required this.hasReachedMax});

  FeedLoaded copyWith({List<Post>? posts, bool? hasReachedMax}) {
    return FeedLoaded(
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [posts, hasReachedMax];
}

class FeedError extends FeedState {
  final String message;
  FeedError(this.message);

  @override
  List<Object?> get props => [message];
}

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  final FeedRepository repository;
  int _currentPage = 1;
  final int _limit = 10;

  FeedBloc({required this.repository}) : super(FeedInitial()) {
    on<FetchFeed>((event, emit) async {
      if (event.isRefresh) {
        _currentPage = 1;
      } else {
        emit(FeedLoading());
      }

      try {
        final posts = await repository.fetchPosts(_currentPage, _limit);
        emit(FeedLoaded(posts: posts, hasReachedMax: posts.length < _limit));
      } catch (e) {
        emit(FeedError(e.toString()));
      }
    });

    on<LoadMoreFeed>((event, emit) async {
      final currentState = state;
      if (currentState is FeedLoaded && !currentState.hasReachedMax) {
        try {
          _currentPage++;
          final posts = await repository.fetchPosts(_currentPage, _limit);
          if (posts.isEmpty) {
            emit(currentState.copyWith(hasReachedMax: true));
          } else {
            emit(
              FeedLoaded(
                posts: currentState.posts + posts,
                hasReachedMax: posts.length < _limit,
              ),
            );
          }
        } catch (e) {
          emit(FeedError(e.toString()));
        }
      }
    });
  }
}
