import 'dart:convert';
import 'package:http/http.dart' as http;
import '../common/constants.dart';
import 'models.dart';

class ApiClient {
  final http.Client _client;
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Uri _u(String path, [Map<String, dynamic>? query]) =>
      Uri.parse('${AppConst.baseUrl}$path').replace(queryParameters: query);

  Map<String, String> _authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  // ===== Auth =====
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _client
        .post(
      _u('/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    )
        .timeout(AppConst.networkTimeout);

    final data = _decode(res);
    if (res.statusCode != 201 && data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Register failed', code: res.statusCode);
    }
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final res = await _client
        .post(
      _u('/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    )
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 201 && data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Login failed', code: res.statusCode);
    }
    final token = data['data']?['accessToken']?.toString();
    if (token == null || token.isEmpty) {
      throw ApiException('Token tidak ditemukan', code: res.statusCode);
    }
    return token;
  }

  Future<UserMe> getMe(String token) async {
    final res = await _client
        .get(_u('/users/me'), headers: _authHeaders(token))
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 200 || data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Get me failed', code: res.statusCode);
    }
    return UserMe.fromJson(Map<String, dynamic>.from(data['data']));
  }

  // ===== Notes =====
  Future<List<Note>> getNotes(String token) async {
    final res = await _client
        .get(_u('/notes'), headers: _authHeaders(token))
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 200 || data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Fetch notes failed', code: res.statusCode);
    }
    final list = List<Map<String, dynamic>>.from(data['data'].cast<Map>());
    return list.map(Note.fromJson).toList();
  }

  Future<List<Note>> getArchivedNotes(String token) async {
    final res = await _client
        .get(_u('/notes/archived'), headers: _authHeaders(token))
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 200 || data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Fetch archived failed', code: res.statusCode);
    }
    final list = List<Map<String, dynamic>>.from(data['data'].cast<Map>());
    return list.map(Note.fromJson).toList();
  }

  Future<Note> getNoteById(String token, String id) async {
    final res = await _client
        .get(_u('/notes/$id'), headers: _authHeaders(token))
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 200 || data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Fetch note failed', code: res.statusCode);
    }
    return Note.fromJson(Map<String, dynamic>.from(data['data']));
  }

  Future<Note> createNote(String token, {required String title, required String body}) async {
    final res = await _client
        .post(
      _u('/notes'),
      headers: _authHeaders(token),
      body: jsonEncode({'title': title, 'body': body}),
    )
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 201 || data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Create note failed', code: res.statusCode);
    }
    return Note.fromJson(Map<String, dynamic>.from(data['data']));
  }

  Future<void> archive(String token, String id) async {
    final res = await _client
        .post(_u('/notes/$id/archive'), headers: _authHeaders(token))
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 200 || data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Archive failed', code: res.statusCode);
    }
  }

  Future<void> unarchive(String token, String id) async {
    final res = await _client
        .post(_u('/notes/$id/unarchive'), headers: _authHeaders(token))
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 200 || data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Unarchive failed', code: res.statusCode);
    }
  }

  Future<void> delete(String token, String id) async {
    final res = await _client
        .delete(_u('/notes/$id'), headers: _authHeaders(token))
        .timeout(AppConst.networkTimeout);
    final data = _decode(res);
    if (res.statusCode != 200 || data['status'] != 'success') {
      throw ApiException(data['message']?.toString() ?? 'Delete failed', code: res.statusCode);
    }
  }

  Map<String, dynamic> _decode(http.Response res) {
    try {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('Gagal membaca respons (${res.statusCode})', code: res.statusCode);
    }
  }
}
