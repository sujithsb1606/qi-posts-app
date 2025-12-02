import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qi_machine_round_app/presentation/screens/post_details_screen.dart';
import 'package:qi_machine_round_app/presentation/widgets/post_shimmer.dart';
import '../../data/repositories/posts_repository.dart';
import '../../logic/posts_bloc/posts_bloc.dart';
import '../widgets/post_item.dart';
import '../widgets/loading_indicator.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final ScrollController _scrollController = ScrollController();
  late PostsBloc _postsBloc;

  @override
  void initState() {
    super.initState();
    final repo = PostsRepository();
    _postsBloc = PostsBloc(repository: repo);
    _postsBloc.add(LoadInitialPosts());

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final thresholdPixels = 200.0;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (maxScroll - current <= thresholdPixels) {
      _postsBloc.add(LoadMorePosts());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _postsBloc.close();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    _postsBloc.add(RefreshPosts());
    await _postsBloc.stream.firstWhere((state) => state is! PostsLoading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _postsBloc,
      child: Scaffold(
        appBar: AppBar(title: const Text('Posts')),
        body: BlocBuilder<PostsBloc, PostsState>(
          builder: (context, state) {
            if (state is PostsInitial || state is PostsLoading) {
              return ListView.builder(
                itemCount: 12,
                itemBuilder: (context, index) =>
                    Column(children: [PostShimmer(), Divider(height: 1)]),
              );
            } else if (state is PostsError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => _postsBloc.add(LoadInitialPosts()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            } else if (state is PostsLoaded) {
              final posts = state.posts;
              final hasMore = state.hasMore;

              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: posts.length + (hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index < posts.length) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PostDetailsScreen(post: posts[index]),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            PostItem(post: posts[index]),
                            const Divider(height: 1),
                          ],
                        ),
                      );
                    } else {
                      return const LoadingIndicator(
                        text: 'Loading more posts...',
                      );
                    }
                  },
                ),
              );
            } else {
              return const SizedBox.shrink();
            }
          },
        ),
      ),
    );
  }
}
