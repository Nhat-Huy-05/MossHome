import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

/// Ngoại lệ riêng khi Server trả về mã 401 Unauthorized (token hết hạn/không hợp lệ).
class SessionExpiredException implements Exception {
  const SessionExpiredException([
    this.message = 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// Service gọi REST API từ DummyJSON (https://dummyjson.com) kèm lưu phiên đăng nhập.
class ApiService {
  ApiService._internal() {
    dio.options.baseUrl = 'https://dummyjson.com';
    dio.options.connectTimeout = const Duration(seconds: 10);
    dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  static final ApiService instance = ApiService._internal();

  static const _keyAccessToken = 'moss_access_token';
  static const _keyCurrentUser = 'moss_current_user';

  /// 3 danh mục thuộc chủ đề Nhà cửa & Đời sống (Home & Living) trên DummyJSON.
  static const List<String> homeCategories = [
    'furniture',
    'home-decoration',
    'kitchen-accessories',
  ];

  final Dio dio = Dio();

  String? _accessToken;
  Map<String, dynamic>? _currentUser;

  String? get accessToken => _accessToken;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoggedIn => _accessToken != null && _accessToken!.isNotEmpty;

  /// Khôi phục accessToken và thông tin user từ SharedPreferences khi mở lại app.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString(_keyAccessToken);
    final rawUser = prefs.getString(_keyCurrentUser);
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUser);
        if (decoded is Map<String, dynamic>) {
          _currentUser = decoded;
        }
      } catch (_) {
        _currentUser = null;
      }
    }

    if (_accessToken != null && _accessToken!.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $_accessToken';
    }
  }

  /// 1. POST /auth/login: Đăng nhập, nhận Bearer Token và lưu bền vững xuống máy.
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await dio.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );

    final data = response.data as Map<String, dynamic>;
    _accessToken = data['accessToken'] as String?;
    _currentUser = data;

    if (_accessToken != null && _accessToken!.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $_accessToken';
    }

    final prefs = await SharedPreferences.getInstance();
    if (_accessToken != null) {
      await prefs.setString(_keyAccessToken, _accessToken!);
    }
    await prefs.setString(_keyCurrentUser, jsonEncode(data));

    return data;
  }

  /// 2. GET /auth/me: Lấy lại hồ sơ user hiện tại bằng Bearer Token.
  /// Nếu server trả mã 401 Unauthorized -> tự xóa phiên và ném SessionExpiredException.
  Future<Map<String, dynamic>> layThongTinMe() async {
    try {
      final response = await dio.get('/auth/me');
      final data = response.data as Map<String, dynamic>;
      _currentUser = data;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyCurrentUser, jsonEncode(data));
      return data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await logout();
        throw const SessionExpiredException();
      }
      rethrow;
    }
  }

  /// 3. Đăng xuất: Xóa token, header Authorization và dữ liệu phiên đã lưu.
  Future<void> logout() async {
    _accessToken = null;
    _currentUser = null;
    dio.options.headers.remove('Authorization');

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyCurrentUser);
  }

  /// 4. Lấy danh sách sản phẩm thuộc chủ đề Nhà cửa & Đời sống (40 sản phẩm).
  Future<List<Product>> layDanhSachSanPham({
    int limit = 30,
    String? query,
    String? category,
  }) async {
    final trimmedQuery = query?.trim() ?? '';

    if (trimmedQuery.isNotEmpty) {
      final response = await dio.get(
        '/products/search',
        queryParameters: {'q': trimmedQuery, 'limit': 100},
      );
      final items = _parseProducts(response.data);
      return items.where((p) {
        final inTheme = homeCategories.contains(p.category);
        final matchCategory =
            category == null || category == 'Tất cả' || p.category == category;
        return inTheme && matchCategory;
      }).toList();
    }

    if (category != null && category != 'Tất cả' && category.isNotEmpty) {
      final response = await dio.get(
        '/products/category/$category',
        queryParameters: {'limit': limit},
      );
      return _parseProducts(response.data);
    }

    final responses = await Future.wait(
      homeCategories.map(
        (slug) => dio.get(
          '/products/category/$slug',
          queryParameters: {'limit': limit},
        ),
      ),
    );
    return responses.expand((res) => _parseProducts(res.data)).toList();
  }

  /// 5. GET /products/{id}: Lấy chi tiết 1 sản phẩm.
  Future<Product> layMotSanPham(int id) async {
    final response = await dio.get('/products/$id');
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  List<Product> _parseProducts(dynamic data) {
    if (data is Map<String, dynamic> && data['products'] is List) {
      final List productsJson = data['products'] as List;
      return productsJson
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();
    }
    return [];
  }
}
