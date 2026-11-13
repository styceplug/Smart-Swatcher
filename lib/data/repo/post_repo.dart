import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_swatcher/data/api/api_client.dart';

import '../../models/post_model.dart';
import '../../utils/app_constants.dart';
import '../../helpers/multipart_file_helper.dart';

class PostRepo {
  static const String _draftsKey = 'post_drafts';
  final ApiClient apiClient;

  PostRepo({required this.apiClient});

  Future<Response> recordPostImpression(String postId) async {
    return await apiClient.postData('/api/posts/impressions', {
      "postId": postId,
    });
  }

  Future<Response> recordPostImpressions(List<String> postIds) async {
    return await apiClient.postData('/api/posts/impressions', {
      "postIds": postIds,
    });
  }

  Future<Response> getPosts({
    int limit = 20,
    int offset = 0,
    String? authorId,
    String? authorType,
    String? targetAudience,
  }) async {
    final uri =
        Uri(
          path: '/api/posts',
          queryParameters: <String, String>{
            'limit': '$limit',
            'offset': '$offset',
            if (targetAudience != null && targetAudience.trim().isNotEmpty)
              'targetAudience': targetAudience,
            if (authorId != null && authorId.trim().isNotEmpty)
              'authorId': authorId,
            if (authorType != null && authorType.trim().isNotEmpty)
              'authorType': authorType,
          },
        ).toString();

    return await apiClient.getData(uri);
  }

  Future<Response> createPost(
    Map<String, String> fields,
    List<File> files,
  ) async {
    final uri = Uri.parse('${AppConstants.UPLOAD_BASE_URL}/api/posts');
    var request = http.MultipartRequest('POST', uri);

    request.fields.addAll(fields);

    for (var file in files) {
      var multipartFile = await multipartFileFromPath(
        'mediaFiles', // exact key from Swagger
        file.path,
      );
      request.files.add(multipartFile);
    }

    // 4. Send via ApiClient
    return await apiClient.postMultipartData('/api/posts', request);
  }

  Future<Response> getPostDetails(String postId) async {
    return await apiClient.getData('/api/posts/$postId?includeComments=true');
  }

  Future<Response> likePost(String postId) async {
    return await apiClient.postData('/api/posts/$postId/like', {});
  }

  Future<Response> savePost(String postId) async {
    return await apiClient.postData('/api/posts/$postId/save', {});
  }

  Future<Response> addComment(String postId, String body) async {
    return await apiClient.postData('/api/posts/$postId/comments', {
      "body": body,
    });
  }

  Future<Response> deletePost(String postId) async {
    return await apiClient.deleteData('/api/posts/$postId');
  }

  Future<List<PostDraft>> getDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final draftsJson = prefs.getString(_draftsKey);

    if (draftsJson == null) return [];

    final List<dynamic> draftsList = json.decode(draftsJson);
    return draftsList.map((draft) => PostDraft.fromJson(draft)).toList();
  }

  Future<void> saveDraft(PostDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    final drafts = await getDrafts();

    final existingIndex = drafts.indexWhere((d) => d.id == draft.id);
    if (existingIndex != -1) {
      drafts[existingIndex] = draft;
    } else {
      drafts.add(draft);
    }

    final draftsJson = json.encode(drafts.map((d) => d.toJson()).toList());
    await prefs.setString(_draftsKey, draftsJson);
  }

  Future<void> deleteDraft(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final drafts = await getDrafts();

    drafts.removeWhere((draft) => draft.id == id);

    final draftsJson = json.encode(drafts.map((d) => d.toJson()).toList());
    await prefs.setString(_draftsKey, draftsJson);
  }

  Future<void> clearAllDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftsKey);
  }
}
