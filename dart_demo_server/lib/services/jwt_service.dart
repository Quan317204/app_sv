import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:dotenv/dotenv.dart';

class JwtService {
  static late String _secretKey;

  static void initialize() {
    final env = DotEnv()..load();
    _secretKey = env['JWT_SECRET'] ?? 'default_secret_key';
  }

  // Tạo JWT token
  static String generateToken(int userId, String account) {
    final jwt = JWT({
      'userId': userId,
      'account': account,
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    }, issuer: 'dart_auth_server');

    // Token có hiệu lực 7 ngày
    final token = jwt.sign(SecretKey(_secretKey), expiresIn: Duration(days: 7));

    return token;
  }

  // Xác thực và decode token
  static Map<String, dynamic>? verifyToken(String token) {
    try {
      final jwt = JWT.verify(token, SecretKey(_secretKey));
      return jwt.payload as Map<String, dynamic>;
    } on JWTExpiredException {
      print('Token expired');
      return null;
    } on JWTException catch (e) {
      print('JWT error: $e');
      return null;
    }
  }

  // Refresh token (tạo token mới)
  static String refreshToken(String oldToken) {
    final payload = verifyToken(oldToken);
    if (payload == null) {
      throw Exception('Invalid token');
    }

    return generateToken(
      payload['userId'] as int,
      payload['account'] as String,
    );
  }
}
