class ApiConfig {
  // ⚠️ IMPORTANTE: Cambia esta URL según tu dispositivo
  // 
  // Para Emulador Android: http://10.0.2.2:8000
  // Para iPhone Simulator: http://localhost:8000
  // Para dispositivo físico: http://TU_IP_LOCAL:8000
  // Para producción: https://tu-dominio.com
  
  static const String baseUrl = 'http://localhost:8000';
  
  // Endpoints base
  static const String apiPath = '/api';
  static const String usuariosPath = '$apiPath/usuarios';
  static const String maestrosPath = '$apiPath/maestros';
  static const String reservasPath = '$apiPath/reservas';
  
  // URLs completas
  static String get apiUrl => '$baseUrl$apiPath';
  static String get usuariosUrl => '$baseUrl$usuariosPath';
  static String get maestrosUrl => '$baseUrl$maestrosPath';
  static String get reservasUrl => '$baseUrl$reservasPath';
  
  // Endpoints de autenticación
  static String get tokenUrl => '$usuariosUrl/token/';
  static String get refreshTokenUrl => '$usuariosUrl/token/refresh/';
  static String get registerUrl => '$usuariosUrl/register/';
  static String get meUrl => '$usuariosUrl/me/';
  
  // Endpoints de usuarios
  static String get usuariosListUrl => '$usuariosUrl/usuarios/';
  static String usuarioDetailUrl(int id) => '$usuariosUrl/usuarios/$id/';
  
  // Endpoints de programas
  static String get usuariosProgramasUrl => '$usuariosUrl/usuarios-programas/';
  static String usuariosProgramasDetailUrl(int id) => '$usuariosUrl/usuarios-programas/$id/';
  
  // Configuración de timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers comunes
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  static Map<String, String> headersWithToken(String token) => {
    ...headers,
    'Authorization': 'Bearer $token',
  };
  
  // Configuración de desarrollo/producción
  static bool get isDevelopment => true;
  static bool get enableLogging => isDevelopment;
  
  // Función helper para construir URLs con query parameters
  static String buildUrl(String baseUrl, Map<String, dynamic>? queryParams) {
    if (queryParams == null || queryParams.isEmpty) {
      return baseUrl;
    }
    
    final uri = Uri.parse(baseUrl);
    final newUri = uri.replace(
      queryParameters: queryParams.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
    
    return newUri.toString();
  }
}