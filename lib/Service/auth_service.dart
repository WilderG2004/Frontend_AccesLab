import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../core/errors/exceptions.dart';
import '../models/auth_model.dart';
import '../models/usuario_model.dart';

class AuthService {
  // Claves para SharedPreferences
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userDataKey = 'user_data';

  // ============================================
  // LOGIN
  // ============================================
  Future<SessionData> login(LoginRequest request) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.authLoginEndpoint);
      ApiConfig.logUrl('POST', url);

      final response = await http
          .post(
            Uri.parse(url),
            headers: ApiConfig.getBasicHeaders(),
            body: json.encode(request.toJson()),
          )
          .timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final authResponse = AuthResponse.fromJson(data);

        // Obtener datos del usuario con el token
        final usuario = await getMe(authResponse.accessToken);

        // Guardar sesión
        final sessionData = SessionData(
          accessToken: authResponse.accessToken,
          refreshToken: authResponse.refreshToken,
          usuario: usuario,
        );

        await _saveSession(sessionData);

        return sessionData;
      } else if (response.statusCode == 401) {
        throw AuthException('Credenciales inválidas');
      } else {
        final errorData = json.decode(response.body);
        throw ApiException(
          message: errorData['detail'] ?? 'Error al iniciar sesión',
          statusCode: response.statusCode,
          data: errorData,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is AuthException || e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // OBTENER PERFIL DEL USUARIO ACTUAL
  // ============================================
  Future<Usuario> getMe(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.authMeEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http
          .get(
            Uri.parse(url),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        return Usuario.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al obtener datos del usuario',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // ACTUALIZAR PERFIL PROPIO
  // ============================================
  Future<Usuario> updateMe(UpdateUsuarioRequest request, String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.authMeEndpoint);
      ApiConfig.logUrl('PATCH', url);

      final response = await http
          .patch(
            Uri.parse(url),
            headers: ApiConfig.getAuthHeaders(token),
            body: json.encode(request.toJson()),
          )
          .timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final usuario = Usuario.fromJson(json.decode(response.body));
        
        // Actualizar datos del usuario en SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userDataKey, json.encode(usuario.toJson()));
        
        return usuario;
      } else {
        final errorData = json.decode(response.body);
        throw ApiException(
          message: 'Error al actualizar perfil',
          statusCode: response.statusCode,
          data: errorData,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // REFRESCAR TOKEN
  // ============================================
  Future<String> refreshToken(String refreshToken) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.authRefreshTokenEndpoint);
      ApiConfig.logUrl('POST', url);

      final response = await http
          .post(
            Uri.parse(url),
            headers: ApiConfig.getBasicHeaders(),
            body: json.encode({'refresh': refreshToken}),
          )
          .timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final newAccessToken = data['access'];

        // Actualizar token en SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_accessTokenKey, newAccessToken);

        return newAccessToken;
      } else {
        throw AuthException('Token expirado. Por favor, inicie sesión nuevamente');
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is AuthException) rethrow;
      throw NetworkException('Error al refrescar token: $e');
    }
  }

  // ============================================
  // LOGOUT
  // ============================================
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_accessTokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_userDataKey);
    } catch (e) {
      ApiConfig.logError('Error al cerrar sesión: $e');
    }
  }

  // ============================================
  // VERIFICAR SI HAY SESIÓN ACTIVA
  // ============================================
  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_accessTokenKey);
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // ============================================
  // OBTENER SESIÓN GUARDADA
  // ============================================
  Future<SessionData?> getSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString(_accessTokenKey);
      final refreshToken = prefs.getString(_refreshTokenKey);
      final userDataString = prefs.getString(_userDataKey);

      if (accessToken != null && refreshToken != null && userDataString != null) {
        final userData = json.decode(userDataString);
        return SessionData(
          accessToken: accessToken,
          refreshToken: refreshToken,
          usuario: Usuario.fromJson(userData),
        );
      }
      return null;
    } catch (e) {
      ApiConfig.logError('Error al obtener sesión guardada: $e');
      return null;
    }
  }

  // ============================================
  // GUARDAR SESIÓN
  // ============================================
  Future<void> _saveSession(SessionData sessionData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_accessTokenKey, sessionData.accessToken);
      await prefs.setString(_refreshTokenKey, sessionData.refreshToken);
      await prefs.setString(_userDataKey, json.encode(sessionData.usuario.toJson()));
    } catch (e) {
      ApiConfig.logError('Error al guardar sesión: $e');
    }
  }

  // ============================================
  // OBTENER TOKEN ACTUAL
  // ============================================
  Future<String?> getAccessToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_accessTokenKey);
    } catch (e) {
      return null;
    }
  }
}