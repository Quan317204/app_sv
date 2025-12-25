import 'package:postgres/postgres.dart';
import 'package:dotenv/dotenv.dart';

class Database {
  static late Connection _connection;

  static Future<void> connect() async {
    final env = DotEnv()..load();

    _connection = await Connection.open(
      Endpoint(
        host: env['DB_HOST'] ?? 'localhost',
        port: int.parse(env['DB_PORT'] ?? '5432'),
        database: env['DB_NAME'] ?? 'auth_app',
        username: env['DB_USERNAME'] ?? 'postgres',
        password: env['DB_PASSWORD'] ?? '',
      ),
      settings: ConnectionSettings(sslMode: SslMode.disable),
    );

    print('✅ Database connected successfully');
  }

  static Connection get connection => _connection;

  static Future<void> close() async {
    await _connection.close();
    print('❌ Database connection closed');
  }
}
