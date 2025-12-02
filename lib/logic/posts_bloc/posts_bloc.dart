import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/post_model.dart';

import '../../data/repositories/posts_repository.dart';
part 'posts_event.dart';
part 'posts_state.dart';

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  final PostsRepository repository;

  PostsBloc({required this.repository}) : super(PostsInitial()) {
    on<LoadInitialPosts>(_onLoadInitial);
    on<LoadMorePosts>(_onLoadMore);
    on<RefreshPosts>(_onRefresh);
  }

  int _page = 1;
  bool _isFetching = false;
  bool _hasMore = true;
  final List<Post> _posts = [];

  Future<void> _onLoadInitial(
    LoadInitialPosts event,
    Emitter<PostsState> emit,
  ) async {
    emit(PostsLoading());
    _page = 1;
    _hasMore = true;
    _posts.clear();

    try {
      _isFetching = true;
      final fetched = await repository.fetchPosts(page: _page);
      _posts.addAll(fetched);
      _hasMore = fetched.length == PostsRepository.limit;
      emit(PostsLoaded(posts: List.unmodifiable(_posts), hasMore: _hasMore));
    } catch (e) {
      emit(PostsError('Failed to load posts. ${e.toString()}'));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _onLoadMore(
    LoadMorePosts event,
    Emitter<PostsState> emit,
  ) async {
    if (_isFetching || !_hasMore) return;
    _isFetching = true;
    _page += 1;
    try {
      final fetched = await repository.fetchPosts(page: _page);
      _posts.addAll(fetched);
      _hasMore = fetched.length == PostsRepository.limit;
      emit(PostsLoaded(posts: List.unmodifiable(_posts), hasMore: _hasMore));
    } catch (e) {
      emit(PostsError('Failed to load more posts. ${e.toString()}'));
      _page -= 1;
      emit(PostsLoaded(posts: List.unmodifiable(_posts), hasMore: _hasMore));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _onRefresh(RefreshPosts event, Emitter<PostsState> emit) async {
    _page = 1;
    _hasMore = true;
    _posts.clear();
    emit(PostsLoading());
    try {
      _isFetching = true;
      final fetched = await repository.fetchPosts(page: _page);
      _posts.addAll(fetched);
      _hasMore = fetched.length == PostsRepository.limit;
      emit(PostsLoaded(posts: List.unmodifiable(_posts), hasMore: _hasMore));
    } catch (e) {
      emit(PostsError('Failed to refresh posts. ${e.toString()}'));
    } finally {
      _isFetching = false;
    }
  }
}
