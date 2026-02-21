import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final user = provider.currentUser;
    final myPosts = provider.feed.where((post) => post.authorId == user.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(user.username),
        actions: [
          IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  CircleAvatar(
                    backgroundImage: NetworkImage(user.profileImageUrl),
                    radius: 50,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.username,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn('Posts', myPosts.length.toString()),
                      _buildStatColumn('Followers', '12.5K'),
                      _buildStatColumn('Following', '42'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Edit Profile Button (Mock)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('Edit Profile'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (myPosts.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Text('No posts yet'),
              ),
            )
          else
            SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final post = myPosts[index];
                  return GestureDetector(
                    onTap: () {
                      // Navigate to post detail?
                      // For now just show image
                    },
                    child: post.imagePath.startsWith('http')
                        ? Image.network(
                            post.imagePath,
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            File(post.imagePath),
                            fit: BoxFit.cover,
                          ),
                  );
                },
                childCount: myPosts.length,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String count) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}
