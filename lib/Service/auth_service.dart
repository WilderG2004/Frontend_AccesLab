import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // Reemplazar con flutter_secure_storage en producción

// Importa tu archivo de configuración donde se encuentra ApiConfig
// import 'ruta/a/tu/api_config.dart'; // Asegúrate de tener esta línea si es un archivo diferente

// Usamos la clase ApiConfig directamente
import '/config/api_config.dart'; 

class AuthService {
  // Configuración de la API: Ya no es necesaria la URL base, 
  // ¡usamos ApiConfig directamente!
  
  // Claves de almacenamiento local
  static const String _accessTokenKey = 'accessToken';
  static const String _refreshTokenKey = 'refreshToken';

  // --- Funciones de Almacenamiento Local (Simulación de Secure Storage) ---

  /// Guarda los tokens de acceso y refresco localmente.
  Future<void> _saveTokens({required String access, required String refresh}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, access);
    await prefs.setString(_refreshTokenKey, refresh);
  }

  /// Obtiene el token de acceso.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  /// Obtiene el token de refresco.
  Future<String?> _getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  /// Elimina todos los tokens al cerrar sesión.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  // --- Lógica de Autenticación HTTP ---

  /**
   * Intenta iniciar sesión y guarda los tokens.
   * Utiliza ApiConfig.tokenUrl
   */
  Future<bool> login(String username, String password) async {
    // 💡 CORRECCIÓN: Usamos la URL completa ApiConfig.tokenUrl
    final url = Uri.parse(ApiConfig.tokenUrl); 
    
    try {
      final response = await http.post(
        url,
        // 💡 CORRECCIÓN: Usamos los headers de ApiConfig
        headers: ApiConfig.headers, 
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        
        // Asumo que tu backend devuelve 'access' y 'refresh'
        final String accessToken = body['access'] ?? body['token']; 
        final String refreshToken = body['refresh'] ?? body['refreshToken'];

        await _saveTokens(access: accessToken, refresh: refreshToken);
        return true;
      } else {
        print('Fallo de login. Estado: ${response.statusCode}, Error: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error de conexión en login: $e');
      return false;
    }
  }


  Future<bool> refreshToken() async {
    final refreshToken = await _getRefreshToken();
    if (refreshToken == null) {
      print('No hay token de refresco disponible.');
      return false;
    }

    // 💡 CORRECCIÓN: Usamos la URL completa ApiConfig.refreshTokenUrl
    final url = Uri.parse(ApiConfig.refreshTokenUrl); 
    
    try {
      final response = await http.post(
        url,
        // 💡 CORRECCIÓN: Usamos los headers de ApiConfig
        headers: ApiConfig.headers, 
        body: json.encode({'refresh': refreshToken}),
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        // El refresco usualmente solo devuelve un nuevo 'access' token
        final String newAccessToken = body['access']; 
        
        // El refresh token podría también ser actualizado, dependiendo del backend
        final String newRefreshToken = body['refresh'] ?? refreshToken; 

        await _saveTokens(access: newAccessToken, refresh: newRefreshToken);
        return true;
      } else {
        // Si falla el refresh (ej: token de refresco expirado), se borran los tokens
        print('Fallo al refrescar token. Código: ${response.statusCode}');
        await logout(); 
        return false;
      }
    } catch (e) {
      print('Error de conexión en refreshToken: $e');
      return false;
    }
  }
}