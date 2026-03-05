import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' hide Category;
import '../models/models.dart';

class ApiService {
  late Dio _dio;
  String _baseUrl = '';
  String _email = '';
  String _password = '';
  int _companyId = 1;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  bool get isConfigured => _baseUrl.isNotEmpty && _email.isNotEmpty;

  void configure({
    required String baseUrl,
    required String email,
    required String password,
    int companyId = 1,
  }) {
    _baseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    _email = email;
    _password = password;
    _companyId = companyId;

    _dio = Dio(
      BaseOptions(
        baseUrl: '$_baseUrl/api',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-Company': _companyId.toString(),
          'Authorization':
              'Basic ${base64Encode(utf8.encode('$_email:$_password'))}',
        },
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
  }

  String get baseUrl => _baseUrl;
  String get email => _email;
  int get companyId => _companyId;

  // ─── Authentication ───
  Future<bool> testConnection() async {
    try {
      final response = await _dio.get('/ping');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ─── Generic Helpers ───
  Future<PaginatedResponse<T>> _getPaginated<T>(
    String endpoint,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? queryParams,
  }) async {
    final response = await _dio.get(endpoint, queryParameters: queryParams);
    final body = response.data;

    final List<T> items = (body['data'] as List)
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();

    final meta = body['meta'] ?? {};
    return PaginatedResponse(
      data: items,
      currentPage: meta['current_page'] ?? 1,
      lastPage: meta['last_page'] ?? 1,
      total: meta['total'] ?? items.length,
      perPage: meta['per_page'] ?? 25,
    );
  }

  Future<T> _getOne<T>(
    String endpoint,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final response = await _dio.get(endpoint);
    final body = response.data;
    return fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<T> _post<T>(
    String endpoint,
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final response = await _dio.post(endpoint, data: data);
    final body = response.data;
    return fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<T> _put<T>(
    String endpoint,
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final response = await _dio.patch(endpoint, data: data);
    final body = response.data;
    return fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> _delete(String endpoint) async {
    await _dio.delete(endpoint);
  }

  // ─── Contacts ───
  Future<PaginatedResponse<Contact>> getContacts({
    String? type,
    String? search,
    int page = 1,
    int limit = 25,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    final searchParts = <String>[];
    if (type != null) searchParts.add('type:$type');
    if (search != null) searchParts.add(search);
    if (searchParts.isNotEmpty) params['search'] = searchParts.join(' ');

    return _getPaginated('/contacts', Contact.fromJson, queryParams: params);
  }

  Future<Contact> getContact(int id) =>
      _getOne('/contacts/$id', Contact.fromJson);

  Future<Contact> createContact(Map<String, dynamic> data) =>
      _post('/contacts', data, Contact.fromJson);

  Future<Contact> updateContact(int id, Map<String, dynamic> data) =>
      _put('/contacts/$id', data, Contact.fromJson);

  Future<void> deleteContact(int id) => _delete('/contacts/$id');

  // ─── Items ───
  Future<PaginatedResponse<Item>> getItems({
    String? search,
    int page = 1,
    int limit = 25,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (search != null) params['search'] = search;
    return _getPaginated('/items', Item.fromJson, queryParams: params);
  }

  Future<Item> getItem(int id) => _getOne('/items/$id', Item.fromJson);

  Future<Item> createItem(Map<String, dynamic> data) =>
      _post('/items', data, Item.fromJson);

  // ─── Documents (Invoices, Bills) ───
  Future<PaginatedResponse<Document>> getDocuments({
    String type = 'invoice',
    String? search,
    int page = 1,
    int limit = 25,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    final searchParts = <String>['type:$type'];
    if (search != null) searchParts.add(search);
    params['search'] = searchParts.join(' ');

    return _getPaginated('/documents', Document.fromJson, queryParams: params);
  }

  Future<Document> getDocument(int id) =>
      _getOne('/documents/$id', Document.fromJson);

  Future<Document> createDocument(Map<String, dynamic> data) =>
      _post('/documents', data, Document.fromJson);

  Future<Document> updateDocument(int id, Map<String, dynamic> data) =>
      _put('/documents/$id', data, Document.fromJson);

  Future<void> deleteDocument(int id) => _delete('/documents/$id');

  // ─── Categories ───
  Future<PaginatedResponse<Category>> getCategories({
    String? type,
    int page = 1,
    int limit = 25,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (type != null) params['search'] = 'type:$type';
    return _getPaginated('/categories', Category.fromJson, queryParams: params);
  }

  // ─── Currencies ───
  Future<PaginatedResponse<Currency>> getCurrencies({int page = 1}) async {
    return _getPaginated(
      '/currencies',
      Currency.fromJson,
      queryParams: {'page': page},
    );
  }

  // ─── Taxes ───
  Future<PaginatedResponse<Tax>> getTaxes({int page = 1}) async {
    return _getPaginated('/taxes', Tax.fromJson, queryParams: {'page': page});
  }

  // ─── Accounts ───
  Future<PaginatedResponse<Account>> getAccounts({int page = 1}) async {
    return _getPaginated(
      '/accounts',
      Account.fromJson,
      queryParams: {'page': page},
    );
  }

  Future<Account> getAccount(int id) =>
      _getOne('/accounts/$id', Account.fromJson);

  // ─── Transactions ───
  Future<PaginatedResponse<Transaction>> getTransactions({
    String? type,
    int page = 1,
    int limit = 25,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (type != null) params['search'] = 'type:$type';
    return _getPaginated(
      '/transactions',
      Transaction.fromJson,
      queryParams: params,
    );
  }

  Future<Transaction> createTransaction(Map<String, dynamic> data) =>
      _post('/transactions', data, Transaction.fromJson);

  // ─── Dashboard Summary ───
  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      // Fetch summary data in parallel
      final results = await Future.wait([
        getDocuments(type: 'invoice', limit: 5),
        getDocuments(type: 'bill', limit: 5),
        getAccounts(),
        getContacts(type: 'customer', limit: 100),
        getContacts(type: 'vendor', limit: 100),
      ]);

      final invoices = results[0] as PaginatedResponse<Document>;
      final bills = results[1] as PaginatedResponse<Document>;
      final accounts = results[2] as PaginatedResponse<Account>;
      final customers = results[3] as PaginatedResponse<Contact>;
      final vendors = results[4] as PaginatedResponse<Contact>;

      return {
        'invoices': invoices,
        'bills': bills,
        'accounts': accounts,
        'customers': customers,
        'vendors': vendors,
        'total_invoices': invoices.total,
        'total_bills': bills.total,
        'total_customers': customers.total,
        'total_vendors': vendors.total,
      };
    } catch (e) {
      rethrow;
    }
  }
}
