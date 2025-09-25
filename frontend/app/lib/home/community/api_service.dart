import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class CommunityApiService {
  final String baseUrl;
  CommunityApiService({required this.baseUrl});

  Uri _u(String path, [Map<String, dynamic>? qp]) {
    return Uri.parse('$baseUrl$path').replace(queryParameters: qp?.map((k, v) => MapEntry(k, '$v')));
  }

  Future<List<CommunitySummary>> fetchCommunities() async {
    final res = await http.get(_u('/communities'));
    if (res.statusCode != 200) throw Exception('Failed to load communities');
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => CommunitySummary.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CommunitySummary> createCommunity({required String name, String? description}) async {
    final res = await http.post(
      _u('/communities'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'description': description}),
    );
    if (res.statusCode != 201) {
      throw Exception('Failed to create community: ${res.body}');
    }
    return CommunitySummary.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<CommunityMember>> fetchMembers(int communityId) async {
    final res = await http.get(_u('/communities/$communityId/members'));
    if (res.statusCode != 200) throw Exception('Failed to load members');
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => CommunityMember.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> joinCommunity({required int communityId, required String email, String? displayName}) async {
    final res = await http.post(
      _u('/communities/$communityId/members'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'displayName': displayName}),
    );
    if (res.statusCode != 200) throw Exception('Join failed: ${res.body}');
  }

  Future<List<CommunityMessage>> fetchMessages(int communityId) async {
    final res = await http.get(_u('/communities/$communityId/messages'));
    if (res.statusCode != 200) throw Exception('Failed to load messages');
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => CommunityMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> sendMessage({
    required int communityId,
    required String email,
    String? displayName,
    required String content,
  }) async {
    final res = await http.post(
      _u('/communities/$communityId/messages'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'displayName': displayName,
        'content': content,
      }),
    );
    if (res.statusCode != 200) throw Exception('Send failed: ${res.body}');
  }

  Future<Map<String, dynamic>> chat({required String prompt, String? userEmail, String? userName}) async {
    final res = await http.post(
      _u('/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'prompt': prompt, 'userEmail': userEmail, 'userName': userName}),
    );
    if (res.statusCode != 200) {
      throw Exception('Chat failed: ${res.body}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> fetchTnFunds() async {
    final res = await http.get(_u('/funds/tn-startup'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load funds: ${res.body}');
    }
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return decoded.cast<Map<String, dynamic>>();
    }
    if (decoded is Map<String, dynamic> && decoded['message'] != null) {
      return [];
    }
    return [];
  }
}


