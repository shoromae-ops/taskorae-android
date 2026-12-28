import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TaskoraeApi {
  TaskoraeApi._();
  static final TaskoraeApi instance = TaskoraeApi._();
  final _storage = const FlutterSecureStorage();
  late Dio _dio;
  late Dio _commsDio;
  String baseUrl = '';

  Future<void> configure(String url) async {
    baseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    _dio = Dio(BaseOptions(baseUrl: '$baseUrl/wp-json/taskorae-mobile/v1', connectTimeout: const Duration(seconds: 20), receiveTimeout: const Duration(seconds: 25), headers: {'Accept': 'application/json'}));
    _commsDio = Dio(BaseOptions(baseUrl: '$baseUrl/wp-json/taskorae-mobile-app/v1', connectTimeout: const Duration(seconds: 20), receiveTimeout: const Duration(seconds: 25), headers: {'Accept': 'application/json'}));
    final token = await _storage.read(key: 'tk_access_token');
    if (token != null) { _dio.options.headers['Authorization'] = 'Bearer $token'; _commsDio.options.headers['Authorization'] = 'Bearer $token'; }
  }
  Future<Map<String,dynamic>> login(String url, String username, String password) async {
    await configure(url);
    final r = await _dio.post('/auth/login', data: {'username': username, 'password': password, 'device_name': 'Taskorae Android'});
    final token = r.data['token'] as String;
    await _storage.write(key: 'tk_access_token', value: token);
    _dio.options.headers['Authorization'] = 'Bearer $token';
    _commsDio.options.headers['Authorization'] = 'Bearer $token';
    return Map<String,dynamic>.from(r.data);
  }
  Future<void> logout() async { try { await _dio.post('/auth/logout'); } catch (_) {} await _storage.delete(key: 'tk_access_token'); _dio.options.headers.remove('Authorization'); _commsDio.options.headers.remove('Authorization'); }
  Future<bool> hasToken() async => (await _storage.read(key: 'tk_access_token')) != null;
  Future<Map<String,dynamic>> getMap(String path, [Map<String,dynamic>? query]) async => Map<String,dynamic>.from((await _dio.get(path, queryParameters: query)).data);
  Future<List<dynamic>> getItems(String path, [Map<String,dynamic>? query]) async => (await getMap(path, query))['items'] as List<dynamic>? ?? [];
  Future<Map<String,dynamic>> postMap(String path, Map<String,dynamic> data) async => Map<String,dynamic>.from((await _dio.post(path, data: data)).data);
  Future<List<dynamic>> _commsItems(String path) async => (await _commsDio.get(path)).data['items'] as List<dynamic>? ?? [];
  Future<Map<String,dynamic>> _commsPost(String path, Map<String,dynamic> data) async => Map<String,dynamic>.from((await _commsDio.post(path, data: data)).data);
  Future<List<dynamic>> getStaff() => _commsItems('/staff');
  Future<List<dynamic>> getStaffThreads() => _commsItems('/staff/threads');
  Future<List<dynamic>> getStaffMessages(int threadId) => _commsItems('/staff/threads/$threadId/messages');
  Future<Map<String,dynamic>> createStaffThread({required String type, required List<int> memberIds, String title = ''}) => _commsPost('/staff/threads', {'thread_type':type,'member_ids':memberIds,'title':title});
  Future<Map<String,dynamic>> sendStaffMessage(int threadId, String body) => _commsPost('/staff/threads/$threadId/messages', {'body':body});
  Future<Map<String,dynamic>> updatePresence(String availability, {bool sipRegistered = false}) => _commsPost('/staff/presence', {'availability':availability,'sip_registered':sipRegistered});
}
