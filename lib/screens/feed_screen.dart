import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/post_widget.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PushupKing', // Or "InstaClone" but sticking to repo name or maybe "Instagram AI"
          style: TextStyle(fontFamily: 'Cursive', fontSize: 24), // Mocking the logo
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.feed.isEmpty) {
            return const Center(child: Text('No posts yet.'));
          }
          return ListView.builder(
            itemCount: provider.feed.length,
            itemBuilder: (context, index) {
              return PostWidget(post: provider.feed[index]);
            },
          );
        },
      ),
    );
  }
}
