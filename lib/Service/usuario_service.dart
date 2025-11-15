import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../core/errors/exceptions.dart';
import '../models/usuario_model.dart';

/// Servicio para gestión CRUD de usuarios (Admin)
/// Diferente de AuthService que maneja login/perfil propio
class UsuarioService {
  
  // ============================================
  // LISTAR TODOS LOS USUARIOS
  // ============================================
  Future<List<Usuario>> getUsuarios(String token, {Map<String, dynamic>? filters}) async {
    try {
      final url = filters != null 
          ? ApiConfig.getUrlWithFilters(ApiConfig.usuariosEndpoint, filters)
          : ApiConfig.getFullUrl(ApiConfig.usuariosEndpoint);
      
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Usuario.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener usuarios',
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
  // OBTENER USUARIO POR ID
  // ============================================
  Future<Usuario> getUsuarioById(String token, int id) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.usuariosEndpoint, id);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        return Usuario.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al obtener usuario',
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
  // CREAR NUEVO USUARIO (Admin)
  // ============================================
  Future<Usuario> createUsuario(String token, CreateUsuarioRequest request) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.usuariosEndpoint);
      ApiConfig.logUrl('POST', url);

      // 🔥 USAR rol_id_input e is_admin_input para crear
      final requestData = request.toJson();
      
      // Mapear campos para el backend
      final backendData = {
        ...requestData,
        'rol_id_input': requestData['rol_id'], // Backend espera rol_id_input
        'is_admin_input': requestData['is_admin'], // Backend espera is_admin_input
      };
      // Remover los campos originales
      backendData.remove('rol_id');
      backendData.remove('is_admin');

      debugPrint('🔥 Datos enviados al backend: ${json.encode(backendData)}');

      final response = await http.post(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
        body: json.encode(backendData),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 201) {
        debugPrint('✅ Usuario creado exitosamente');
        return Usuario.fromJson(json.decode(response.body));
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        debugPrint('❌ Error 400: $errorData');
        
        // Extraer mensajes de error específicos
        String errorMessage = 'Error al crear usuario';
        if (errorData is Map) {
          final errors = <String>[];
          errorData.forEach((key, value) {
            if (value is List) {
              errors.add('$key: ${value.join(", ")}');
            } else {
              errors.add('$key: $value');
            }
          });
          errorMessage = errors.join('\n');
        }
        
        throw ApiException(
          message: errorMessage,
          statusCode: response.statusCode,
          data: errorData,
        );
      } else {
        throw ApiException(
          message: 'Error al crear usuario',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      debugPrint('❌ Error en createUsuario: $e');
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // ACTUALIZAR USUARIO (Admin)
  // ============================================
  Future<Usuario> updateUsuario(String token, int id, UpdateUsuarioRequest request) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.usuariosEndpoint, id);
      ApiConfig.logUrl('PATCH', url);

      // 🔥 USAR rol_id_input e is_admin_input para actualizar
      final requestData = request.toJson();
      
      // Mapear campos para el backend
      final backendData = <String, dynamic>{};
      requestData.forEach((key, value) {
        if (key == 'rol_id' && value != null) {
          backendData['rol_id_input'] = value;
        } else if (key == 'is_admin' && value != null) {
          backendData['is_admin_input'] = value;
        } else {
          backendData[key] = value;
        }
      });

      debugPrint('🔥 Datos enviados al backend para actualizar: ${json.encode(backendData)}');

      final response = await http.patch(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
        body: json.encode(backendData),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        debugPrint('✅ Usuario actualizado exitosamente');
        return Usuario.fromJson(json.decode(response.body));
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        debugPrint('❌ Error 400: $errorData');
        
        String errorMessage = 'Error al actualizar usuario';
        if (errorData is Map) {
          final errors = <String>[];
          errorData.forEach((key, value) {
            if (value is List) {
              errors.add('$key: ${value.join(", ")}');
            } else {
              errors.add('$key: $value');
            }
          });
          errorMessage = errors.join('\n');
        }
        
        throw ApiException(
          message: errorMessage,
          statusCode: response.statusCode,
          data: errorData,
        );
      } else {
        throw ApiException(
          message: 'Error al actualizar usuario',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      debugPrint('❌ Error en updateUsuario: $e');
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // ELIMINAR USUARIO (Admin)
  // ============================================
  Future<void> deleteUsuario(String token, int id) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.usuariosEndpoint, id);
      ApiConfig.logUrl('DELETE', url);

      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw ApiException(
          message: 'Error al eliminar usuario',
          statusCode: response.statusCode,
        );
      }
      
      debugPrint('✅ Usuario eliminado exitosamente');
    } catch (e) {
      debugPrint('❌ Error en deleteUsuario: $e');
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // GESTIÓN DE USUARIOS-PROGRAMAS
  // ============================================
  
  /// Obtener programas de un usuario
  Future<List<UsuarioPrograma>> getUsuarioProgramas(String token, int usuarioId) async {
    try {
      final url = ApiConfig.getUrlWithFilters(
        ApiConfig.usuariosProgramasEndpoint, 
        {'usuario_id': usuarioId}
      );
      
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => UsuarioPrograma.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener programas del usuario',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  /// Asignar programa a usuario
  Future<UsuarioPrograma> asignarPrograma(String token, int usuarioId, int programaId) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.usuariosProgramasEndpoint);
      ApiConfig.logUrl('POST', url);

      final response = await http.post(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
        body: json.encode({
          'usuario_id': usuarioId,
          'programa_id': programaId,
        }),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 201) {
        return UsuarioPrograma.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al asignar programa',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  /// Eliminar programa de usuario
  Future<void> eliminarPrograma(String token, int usuarioId, int programaId) async {
    try {
      final url = '${ApiConfig.getFullUrl(ApiConfig.usuariosProgramasEndpoint)}$usuarioId/$programaId/';
      ApiConfig.logUrl('DELETE', url);

      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw ApiException(
          message: 'Error al eliminar programa',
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
  // BÚSQUEDA Y FILTROS
  // ============================================
  
  /// Buscar usuarios por término
  Future<List<Usuario>> searchUsuarios(String token, String searchTerm) async {
    try {
      final url = ApiConfig.getUrlWithSearch(ApiConfig.usuariosEndpoint, searchTerm);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Usuario.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al buscar usuarios',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  /// Obtener usuarios por rol
  Future<List<Usuario>> getUsuariosPorRol(String token, int rolId) async {
    return getUsuarios(token, filters: {'rol_id': rolId});
  }

  /// Obtener solo administradores
  Future<List<Usuario>> getAdministradores(String token) async {
    return getUsuariosPorRol(token, 1);
  }

  /// Obtener solo docentes
  Future<List<Usuario>> getDocentes(String token) async {
    return getUsuariosPorRol(token, 2);
  }

  /// Obtener solo estudiantes
  Future<List<Usuario>> getEstudiantes(String token) async {
    return getUsuariosPorRol(token, 3);
  }
}