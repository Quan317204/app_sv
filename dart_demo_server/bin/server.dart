import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:dotenv/dotenv.dart';
import '../lib/config/database.dart';
import '../lib/routes/auth_routes.dart';
import '../lib/services/jwt_service.dart';

void main() async {
  // Load environment variables
  final env = DotEnv()..load();

  // Initialize JWT Service
  JwtService.initialize();

  // Connect to database
  await Database.connect();

  // Create router
  final router = Router();

  // Health check endpoint
  router.get('/health', (Request request) {
    return Response.ok('Server is running! 🚀');
  });

  // Mount auth routes
  router.mount('/api/auth', AuthRoutes().router.call);

  // Add middleware
  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_corsHeaders())
      .addHandler(router.call);

  // Start server
  final port = int.parse(env['SERVER_PORT'] ?? '5432');
  final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);

  print('🚀 Server running on http://${server.address.host}:${server.port}');
  print('📍 API endpoints:');
  print('   - POST http://localhost:$port/api/auth/register');
  print('   - POST http://localhost:$port/api/auth/login');
  print('   - GET  http://localhost:$port/api/auth/me');

  // Graceful shutdown
  ProcessSignal.sigint.watch().listen((signal) async {
    print('\n⏳ Shutting down server...');
    await Database.close();
    await server.close(force: true);
    print('✅ Server stopped');
    exit(0);
  });
}

// CORS middleware
Middleware _corsHeaders() {
  return (Handler handler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _getCorsHeaders());
      }

      final response = await handler(request);
      return response.change(headers: _getCorsHeaders());
    };
  };
}

Map<String, String> _getCorsHeaders() {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
    'Access-Control-Allow-Credentials': 'true',
  };
}
