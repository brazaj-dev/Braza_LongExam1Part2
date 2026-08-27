import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/comment.dart';

class CommentService {
  /// Fetch all comments for a given post from DummyJSON.
  static Future<List<Comment>> getCommentsByPostId(int postId) async {
    final uri = Uri.parse('$host/posts/$postId/comments');
    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List commentsJson = data['comments'] ?? [];
      return commentsJson.map((c) => Comment.fromJson(c)).toList();
    } else {
      throw Exception('Failed to load comments: ${response.statusCode}');
    }
  }

  /// Add a new comment to a post via DummyJSON API.
  /// Returns the created comment (DummyJSON returns a fake persisted comment).
  static Future<Comment> addComment({
    required int postId,
    required String body,
    required int userId,
  }) async {
    final uri = Uri.parse('$host/comments/add');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'body': body,
        'postId': postId,
        'userId': userId,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Comment.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add comment: ${response.statusCode}');
    }
  }
}
