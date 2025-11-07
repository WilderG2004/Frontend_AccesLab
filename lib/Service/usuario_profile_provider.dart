import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// Asegúrate de que este path sea correcto para importar la clase Usuario
import '../models/usuarios.dart'; 
// Importa tu servicio de autenticación para obtener/refrescar tokens
import 'auth_service.dart'; 
// 💡 IMPORTANTE: Importa tu configuración de API
import '/CONFIG/api_config.dart'; 

// Esta clase gestiona el estado (Provider) y la lógica de red (Service)
class UsuarioProfileProvider with ChangeNotifier {
 
 // ====================================================================
 // === A. CONFIGURACIÓN Y ESTADO ===
 // ====================================================================
 
  // 💡 CORRECCIÓN: Eliminamos _baseUrl y usamos ApiConfig directamente.
 // final String _baseUrl = 'TU_BASE_URL_AQUI/api/usuarios'; 
 final AuthService _authService = AuthService(); 

 // --- Estado ---
 Usuario? _usuario; // El estado del perfil (usa la clase Usuario importada)
 bool _isLoading = false;
 String? _errorMessage;

 // --- Getters para acceder al estado ---
 Usuario? get usuario => _usuario;
 bool get isLoading => _isLoading;
 String? get errorMessage => _errorMessage;
 // ====================================================================
 // === B. LÓGICA DE RED Y AUTENTICACIÓN (SERVICE) ===
 // ====================================================================

 Future<String?> _getAccessToken() async {
 return await _authService.getToken(); 
 }

 // Función que maneja la lógica de reintento de 401 (refresco de token)
 Future<http.Response> _authorizedRequest(
  Future<http.Response> Function(String? token) requestBuilder,
 ) async {
  String? accessToken = await _getAccessToken();
 http.Response response = await requestBuilder(accessToken);

 if (response.statusCode == 401) {
 print('Token expirado (401). Intentando refrescar token.');
 final refreshed = await _authService.refreshToken();
 if (refreshed) {
 accessToken = await _getAccessToken();
 print('Token refrescado. Reintentando petición.');
 response = await requestBuilder(accessToken);
 if (response.statusCode == 401) {
throw Exception('Fallo de autenticación después del refresco.');
 }
 } else {
 throw Exception('Fallo al refrescar el token. Se requiere re-login.');
 }
 }
 
 if (response.statusCode >= 400) {
 String errorMsg = 'Error HTTP: ${response.statusCode}.';
 try {
final errorBody = json.decode(response.body);
errorMsg = errorBody['detail'] ?? errorBody.toString(); 
 } catch (_) {}
 throw Exception(errorMsg);
 }

 return response;
 }
 
 // --- 1. Cargar Perfil del Usuario Actual (GET) ---
 Future<void> cargarPerfil() async {
 _isLoading = true;
 _errorMessage = null;
 notifyListeners();

 try {
 final response = await _authorizedRequest(
 (token) {
            // 💡 CORRECCIÓN: Usamos la URL completa ApiConfig.meUrl
            final url = Uri.parse(ApiConfig.meUrl); 
            return http.get(
   url, 
   // 💡 CORRECCIÓN: Usamos el helper de headersWithToken de ApiConfig
   headers: ApiConfig.headersWithToken(token!),


  );
        },
 );

 final Map<String, dynamic> jsonResponse = json.decode(response.body);
 // Usa el método fromJson de la clase Usuario que importaste
 _usuario = Usuario.fromJson(jsonResponse); 

 } catch (e) {
 _errorMessage = e.toString().replaceFirst('Exception: ', '');
 _usuario = null;
 } finally {
 _isLoading = false;
 notifyListeners();
 }
 }

 // --- 2. Actualizar Perfil del Usuario (PATCH) ---
 Future<bool> actualizarPerfil(Usuario usuarioActualizado) async {
 _isLoading = true;
 _errorMessage = null;
 notifyListeners();

 try {
 final response = await _authorizedRequest(
 (token) {
            // 💡 CORRECCIÓN: Usamos la función helper de ApiConfig para el detalle
            final url = Uri.parse(ApiConfig.usuarioDetailUrl(usuarioActualizado.usuarioId!));
            return http.patch(
   url,
  // 💡 CORRECCIÓN: Usamos el helper de headersWithToken de ApiConfig
   headers: ApiConfig.headersWithToken(token!),
   // Usa el método toJson de la clase Usuario
   body: json.encode(usuarioActualizado.toJson()), 
   );
        },
);

 if (response.statusCode == 200) {
final Map<String, dynamic> jsonResponse = json.decode(response.body);
 _usuario = Usuario.fromJson(jsonResponse); // Actualiza el estado
 return true;
 }
 return false;

 } catch (e) {
 _errorMessage = e.toString().replaceFirst('Exception: ', '');
return false;
 } finally {
 _isLoading = false;
 notifyListeners();
 }
 }

 // --- C. LÓGICA DE CIERRE DE SESIÓN ---

 /// 🔓 Limpia el estado local y elimina el token de forma segura.
Future<void> logout() async {
 // 1. Eliminar el token del almacenamiento seguro
 await _authService.logout(); 
 // 2. Limpiar el estado local del perfil
 _usuario = null;
 _errorMessage = null;
 _isLoading = false;
 
// 3. Notificar a los widgets para que AuthWrapper redirija
 notifyListeners();
 }
}