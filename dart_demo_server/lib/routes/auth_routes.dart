import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/auth_service.dart';

class AuthRoutes {
  Router get router {
    final router = Router();

    // Route đăng ký
    router.post('/register', _registerHandler);

    // Route đăng nhập
    router.post('/login', _loginHandler);

    // Route lấy thông tin user (cần token)
    router.get('/me', _getMeHandler);

    return router;
  }

  // Handler đăng ký
  Future<Response> _registerHandler(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload) as Map<String, dynamic>;

      // Validate input
      if (!data.containsKey('account') ||
          !data.containsKey('email') ||
          !data.containsKey('password')) {
        return Response.badRequest(
          body: jsonEncode({
            'success': false,
            'message': 'Thiếu thông tin account, email hoặc password',
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final result = await AuthService.register(
        account: data['account'] as String,
        email: data['email'] as String,
        password: data['password'] as String,
        fullName: data['fullName'] as String?,
      );

      return Response(
        result['success'] ? 200 : 400,
        body: jsonEncode(result),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({
          'success': false,
          'message': 'Lỗi server: ${e.toString()}',
        }),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  // Handler đăng nhập
  Future<Response> _loginHandler(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload) as Map<String, dynamic>;

      // Validate input
      if (!data.containsKey('identifier') || !data.containsKey('password')) {
        return Response.badRequest(
          body: jsonEncode({
            'success': false,
            'message': 'Thiếu thông tin tài khoản/email hoặc mật khẩu',
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final result = await AuthService.login(
        identifier: data['identifier'] as String,
        password: data['password'] as String,
      );

      return Response(
        result['success'] ? 200 : 401,
        body: jsonEncode(result),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({
          'success': false,
          'message': 'Lỗi server: ${e.toString()}',
        }),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  // Handler lấy thông tin user hiện tại
  Future<Response> _getMeHandler(Request request) async {
    try {
      final authHeader = request.headers['authorization'];

      if (authHeader == null || !authHeader.startsWith('Bearer ')) {
        return Response.unauthorized(
          jsonEncode({
            'success': false,
            'message': 'Không tìm thấy token xác thực',
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final token = authHeader.substring(7);
      final result = await AuthService.getUserInfo(token);

      return Response(
        result['success'] ? 200 : 401,
        body: jsonEncode(result),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({
          'success': false,
          'message': 'Lỗi server: ${e.toString()}',
        }),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }
}
