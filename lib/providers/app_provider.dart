import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../models/post.dart';
import '../models/comment.dart';

class AppProvider with ChangeNotifier {
  final Uuid _uuid = const Uuid();
  final Random _random = Random();

  late User _currentUser;
  final List<User> _aiUsers = [];
  final List<Post> _feed = [];

  User get currentUser => _currentUser;
  List<Post> get feed => List.unmodifiable(_feed);
  List<User> get allUsers => [_currentUser, ..._aiUsers];

  AppProvider() {
    _initializeData();
  }

  void _initializeData() {
    // Create Current User
    _currentUser = User(
      id: 'current_user',
      username: 'me_myself',
      profileImageUrl: 'https://i.pravatar.cc/150?u=me_myself',
      isCurrentUser: true,
    );

    // Create AI Users
    final aiNames = [
      'alice_wonder',
      'bob_builder',
      'charlie_chap',
      'dave_dev',
      'eve_hacker',
      'frank_tank',
      'grace_hopper',
      'heidi_high',
    ];

    for (var name in aiNames) {
      _aiUsers.add(User(
        id: _uuid.v4(),
        username: name,
        profileImageUrl: 'https://i.pravatar.cc/150?u=$name',
      ));
    }

    // Create Initial Feed
    for (var user in _aiUsers) {
      // Each AI user posts 1-3 times
      int postCount = _random.nextInt(3) + 1;
      for (int i = 0; i < postCount; i++) {
        _feed.add(Post(
          id: _uuid.v4(),
          authorId: user.id,
          caption: 'Just a random moment from ${user.username} #ai #life',
          imagePath: 'https://picsum.photos/seed/${_uuid.v4()}/400/400',
          timestamp: DateTime.now().subtract(Duration(hours: _random.nextInt(48))),
          likes: _generateRandomLikes(),
          comments: _generateRandomComments(user.id),
        ));
      }
    }

    // Sort feed by date (newest first)
    _feed.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  List<String> _generateRandomLikes() {
    List<String> likes = [];
    for (var user in _aiUsers) {
      if (_random.nextBool()) {
        likes.add(user.id);
      }
    }
    return likes;
  }

  List<Comment> _generateRandomComments(String authorId) {
    List<Comment> comments = [];
    int commentCount = _random.nextInt(4);
    final phrases = [
      'Great shot!',
      'Love this!',
      'Amazing!',
      'So cool!',
      'Where is this?',
      'Looking good!',
    ];

    for (int i = 0; i < commentCount; i++) {
      User commenter = _aiUsers[_random.nextInt(_aiUsers.length)];
      // Don't comment on own post usually, but AI might
      comments.add(Comment(
        id: _uuid.v4(),
        authorId: commenter.id,
        text: phrases[_random.nextInt(phrases.length)],
        timestamp: DateTime.now().subtract(Duration(minutes: _random.nextInt(100))),
      ));
    }
    return comments;
  }

  User getUserById(String id) {
    if (id == _currentUser.id) return _currentUser;
    return _aiUsers.firstWhere((u) => u.id == id,
        orElse: () => User(id: 'unknown', username: 'Unknown', profileImageUrl: ''));
  }

  void addPost(String imagePath, String caption) {
    final newPost = Post(
      id: _uuid.v4(),
      authorId: _currentUser.id,
      caption: caption,
      imagePath: imagePath,
      timestamp: DateTime.now(),
    );

    _feed.insert(0, newPost);
    notifyListeners();

    // Simulate AI interactions
    _simulateAiInteractions(newPost.id);
  }

  Future<void> _simulateAiInteractions(String postId) async {
    // Wait a bit before reactions start coming in
    await Future.delayed(Duration(seconds: 2 + _random.nextInt(3)));

    int interactions = 5 + _random.nextInt(10);

    for (int i = 0; i < interactions; i++) {
      await Future.delayed(Duration(seconds: 1 + _random.nextInt(5)));

      // Find the post again (it might have been modified or removed in a real app, but here local state)
      int index = _feed.indexWhere((p) => p.id == postId);
      if (index == -1) return;

      Post post = _feed[index];
      User aiUser = _aiUsers[_random.nextInt(_aiUsers.length)];

      bool isLike = _random.nextDouble() > 0.3; // 70% chance of like, 30% comment

      if (isLike) {
        if (!post.likes.contains(aiUser.id)) {
           post.likes.add(aiUser.id);
        }
      } else {
        final phrases = [
          'Wow!',
          'Nice one!',
          'Beautiful!',
          'Awesome capture!',
          '🔥🔥🔥',
          '😍😍😍',
        ];
        post.comments.add(Comment(
          id: _uuid.v4(),
          authorId: aiUser.id,
          text: phrases[_random.nextInt(phrases.length)],
          timestamp: DateTime.now(),
        ));
      }

      // We modified the post object directly which is inside the list, so notify listeners
      notifyListeners();
    }
  }
}
