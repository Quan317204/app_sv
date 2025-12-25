import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:postgres/postgres.dart';
import '../config/database.dart';
//import '../models/user.dart';
import 'jwt_service.dart';

class AuthService {
  // Hash password bằng SHA256
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Đăng ký người dùng mới
  static Future<Map<String, dynamic>> register({
    required String account,
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      // Kiểm tra account hoặc email đã tồn tại
      final checkResult = await Database.connection.execute(
        Sql.named(
          'SELECT id FROM users WHERE account = @account OR email = @email',
        ),
        parameters: {'account': account, 'email': email},
      );

      if (checkResult.isNotEmpty) {
        return {'success': false, 'message': 'Tài khoản hoặc email đã tồn tại'};
      }

      // Hash password
      final hashedPassword = hashPassword(password);

      // Thêm user mới
      final result = await Database.connection.execute(
        Sql.named('''
          INSERT INTO users (account, email, password, full_name)
          VALUES (@account, @email, @password, @fullName)
          RETURNING id, account, email, full_name, created_at, updated_at
          '''),
        parameters: {
          'account': account,
          'email': email,
          'password': hashedPassword,
          'fullName': fullName,
        },
      );

      final row = result.first;
      final userId = row[0] as int;

      // Tạo JWT token
      final token = JwtService.generateToken(userId, account);

      return {
        'success': true,
        'message': 'Đăng ký thành công',
        'data': {
          'user': {
            'id': row[0],
            'account': row[1],
            'email': row[2],
            'fullName': row[3],
          },
          'token': token,
        },
      };
    } catch (e) {
      print('Register error: $e');
      return {'success': false, 'message': 'Lỗi khi đăng ký: ${e.toString()}'};
    }
  }

  // Đăng nhập bằng account hoặc email
  static Future<Map<String, dynamic>> login({
    required String identifier, // account hoặc email
    required String password,
  }) async {
    try {
      // Hash password để so sánh
      final hashedPassword = hashPassword(password);

      // Tìm user theo account hoặc email
      final result = await Database.connection.execute(
        Sql.named('''
          SELECT id, account, email, password, full_name
          FROM users
          WHERE (account = @identifier OR email = @identifier)
          AND password = @password
          '''),
        parameters: {'identifier': identifier, 'password': hashedPassword},
      );

      if (result.isEmpty) {
        return {
          'success': false,
          'message': 'Tài khoản hoặc mật khẩu không đúng',
        };
      }

      final row = result.first;
      final userId = row[0] as int;
      final account = row[1] as String;

      // Tạo JWT token
      final token = JwtService.generateToken(userId, account);

      return {
        'success': true,
        'message': 'Đăng nhập thành công',
        'data': {
          'user': {
            'id': row[0],
            'account': row[1],
            'email': row[2],
            'fullName': row[4],
          },
          'token': token,
        },
      };
    } catch (e) {
      print('Login error: $e');
      return {
        'success': false,
        'message': 'Lỗi khi đăng nhập: ${e.toString()}',
      };
    }
  }

  // Lấy thông tin user từ token
  static Future<Map<String, dynamic>> getUserInfo(String token) async {
    try {
      final payload = JwtService.verifyToken(token);
      if (payload == null) {
        return {
          'success': false,
          'message': 'Token không hợp lệ hoặc đã hết hạn',
        };
      }

      final userId = payload['userId'] as int;

      final result = await Database.connection.execute(
        Sql.named(
          'SELECT id, account, email, full_name FROM users WHERE id = @id',
        ),
        parameters: {'id': userId},
      );

      if (result.isEmpty) {
        return {'success': false, 'message': 'Không tìm thấy người dùng'};
      }

      final row = result.first;
      return {
        'success': true,
        'data': {
          'id': row[0],
          'account': row[1],
          'email': row[2],
          'fullName': row[3],
        },
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi khi lấy thông tin: ${e.toString()}',
      };
    }
  }
}
