class User {
  final String name;
  final String email;
  final String password;
  final String? photoUrl;
  final bool isGuest;

  User({
    required this.name,
    required this.email,
    required this.password,
    this.photoUrl,
    this.isGuest = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'password': password,
        'photo_url': photoUrl,
        'is_guest': isGuest,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        name: json['name'] as String,
        email: json['email'] as String,
        password: json['password'] as String,
        photoUrl: json['photo_url'] as String?,
        isGuest: json['is_guest'] as bool? ?? false,
      );
}

enum MediaType { image, video, reel }

class Recipe {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String category;
  final int durationMinutes;
  final List<String> ingredients;
  final List<String> steps;
  final String author;
  final MediaType mediaType;
  final String? videoUrl;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.durationMinutes,
    required this.ingredients,
    required this.steps,
    required this.author,
    this.mediaType = MediaType.image,
    this.videoUrl,
  });

  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? category,
    int? durationMinutes,
    List<String>? ingredients,
    List<String>? steps,
    String? author,
    MediaType? mediaType,
    String? videoUrl,
  }) =>
      Recipe(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        imageUrl: imageUrl ?? this.imageUrl,
        category: category ?? this.category,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        ingredients: ingredients ?? this.ingredients,
        steps: steps ?? this.steps,
        author: author ?? this.author,
        mediaType: mediaType ?? this.mediaType,
        videoUrl: videoUrl ?? this.videoUrl,
      );
}

class ReelComment {
  final String id;
  final String author;
  final String text;
  final DateTime createdAt;

  ReelComment({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'author': author,
        'text': text,
        'created_at': createdAt.toIso8601String(),
      };

  factory ReelComment.fromJson(Map<String, dynamic> json) => ReelComment(
        id: json['id'] as String,
        author: json['author'] as String,
        text: json['text'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class Reel {
  final String id;
  final String videoUrl;
  final String title;
  final String author;
  final String caption;
  final List<String> likedBy;
  final List<ReelComment> comments;

  Reel({
    required this.id,
    required this.videoUrl,
    required this.title,
    required this.author,
    required this.caption,
    this.likedBy = const [],
    this.comments = const [],
  });

  Reel copyWith({
    String? id,
    String? videoUrl,
    String? title,
    String? author,
    String? caption,
    List<String>? likedBy,
    List<ReelComment>? comments,
  }) =>
      Reel(
        id: id ?? this.id,
        videoUrl: videoUrl ?? this.videoUrl,
        title: title ?? this.title,
        author: author ?? this.author,
        caption: caption ?? this.caption,
        likedBy: likedBy ?? this.likedBy,
        comments: comments ?? this.comments,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'video_url': videoUrl,
        'title': title,
        'author': author,
        'caption': caption,
        'liked_by': likedBy,
        'comments': comments.map((c) => c.toJson()).toList(),
      };

  factory Reel.fromJson(Map<String, dynamic> json) => Reel(
        id: json['id'] as String,
        videoUrl: json['video_url'] as String,
        title: json['title'] as String,
        author: json['author'] as String,
        caption: json['caption'] as String,
        likedBy: (json['liked_by'] as List?)?.map((e) => e as String).toList() ?? [],
        comments: (json['comments'] as List?)
                ?.map((e) => ReelComment.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
