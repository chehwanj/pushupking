import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../providers/app_provider.dart';

class PostWidget extends StatelessWidget {
  final Post post;

  const PostWidget({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final User author = provider.getUserById(post.authorId);
    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(author.profileImageUrl),
                radius: 20,
              ),
              const SizedBox(width: 8),
              Text(
                author.username,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              const Icon(Icons.more_horiz),
            ],
          ),
        ),
        // Image
        GestureDetector(
          onDoubleTap: () {
            // TODO: Implement like on double tap
          },
          child: SizedBox(
            width: double.infinity,
            height: 400,
            child: post.imagePath.startsWith('http')
                ? Image.network(
                    post.imagePath,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(child: Icon(Icons.error));
                    },
                  )
                : Image.file(
                    File(post.imagePath),
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        // Actions
        Row(
          children: [
            IconButton(
              icon: Icon(
                post.likes.contains(provider.currentUser.id) ? Icons.favorite : Icons.favorite_border,
                color: post.likes.contains(provider.currentUser.id) ? Colors.red : null,
              ),
              onPressed: () {
                // TODO: Implement like toggle
              },
            ),
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: () {},
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.bookmark_border),
              onPressed: () {},
            ),
          ],
        ),
        // Likes
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(
            '${post.likes.length} likes',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        // Caption
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
          child: RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [
                TextSpan(
                  text: '${author.username} ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: post.caption),
              ],
            ),
          ),
        ),
        // Comments
        if (post.comments.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.comments.length > 2)
                  Text(
                    'View all ${post.comments.length} comments',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ...post.comments.take(2).map((comment) {
                  final commentAuthor = provider.getUserById(comment.authorId);
                  return Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: RichText(
                      text: TextSpan(
                        style: DefaultTextStyle.of(context).style,
                        children: [
                          TextSpan(
                            text: '${commentAuthor.username} ',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: comment.text),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        // Timestamp
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
          child: Text(
            formatter.format(post.timestamp),
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
