class Comment {
  final String userName;
  final String content;
  final String createdAt;

  Comment({required this.userName, required this.content, required this.createdAt});

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      userName: json['user_name'] ?? 'Unknown',
      content: json['content'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}