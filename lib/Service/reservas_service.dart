import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/reservas_model.dart';
import '../core/errors/exceptions.dart';

class ReservasService {
  // ============================================
  // OBTENER SOLICITUDES
  // ============================================
  
  /// Obtener todas las solicitudes
  Future<List<Solicitud>> getSolicitudes(String token, {Map<String, dynamic>? filters}) async {
    try {
      final url = filters != null 
          ? ApiConfig.getUrlWithFilters(ApiConfig.solicitudesEndpoint, filters)
          : ApiConfig.getFullUrl(ApiConfig.solicitudesEndpoint);
      
      ApiConfig.logUrl('GET', url);
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Solicitud.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener solicitudes',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  /// Obtener solicitudes por usuario
  Future<List<Solicitud>> getSolicitudesByUsuario(String token, int usuarioId) async {
    return getSolicitudes(token, filters: {'Usuario_Id': usuarioId});
  }

  /// Obtener solicitudes por estado
  Future<List<Solicitud>> getSolicitudesByEstado(String token, int estadoId) async {
    return getSolicitudes(token, filters: {'Estado_Id': estadoId});
  }

  /// Obtener solicitudes por laboratorio
  Future<List<Solicitud>> getSolicitudesByLaboratorio(String token, int laboratorioId) async {
    return getSolicitudes(token, filters: {'Laboratorio_Id': laboratorioId});
  }

  /// Obtener solicitudes activas (aprobadas o pendientes)
  Future<List<Solicitud>> getSolicitudesActivas(String token, int usuarioId) async {
    try {
      final allSolicitudes = await getSolicitudesByUsuario(token, usuarioId);
      return allSolicitudes.where((s) {
        final estadoId = s.estado?.estadoId;
        return estadoId == 1 || estadoId == 2;
      }).toList();
    } catch (e) {
      ApiConfig.logError(e.toString());
      rethrow;
    }
  }

  // ============================================
  // OBTENER SOLICITUD POR ID
  // ============================================
  
  Future<Solicitud> getSolicitudById(String token, int id) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.solicitudesEndpoint, id);
      
      ApiConfig.logUrl('GET', url);
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        return Solicitud.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al obtener solicitud',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // CREAR SOLICITUD
  // ============================================
  
  Future<Solicitud> createSolicitud(String token, Map<String, dynamic> solicitudData) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.solicitudesEndpoint);
      
      ApiConfig.logUrl('POST', url);
      
      final response = await http.post(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
        body: json.encode(solicitudData),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 201) {
        return Solicitud.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al crear solicitud',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // ACTUALIZAR SOLICITUD
  // ============================================
  
  Future<Solicitud> updateSolicitud(String token, int id, Map<String, dynamic> solicitudData) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.solicitudesEndpoint, id);
      
      ApiConfig.logUrl('PATCH', url);
      
      final response = await http.patch(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
        body: json.encode(solicitudData),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        return Solicitud.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al actualizar solicitud',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // ELIMINAR SOLICITUD
  // ============================================
  
  Future<void> deleteSolicitud(String token, int id) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.solicitudesEndpoint, id);
      
      ApiConfig.logUrl('DELETE', url);
      
      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw ApiException(
          message: 'Error al eliminar solicitud',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // MÉTODOS DE BÚSQUEDA Y FILTRADO
  // ============================================
  
  /// Buscar solicitudes
  Future<List<Solicitud>> searchSolicitudes(String token, String searchTerm) async {
    try {
      final url = ApiConfig.getUrlWithSearch(ApiConfig.solicitudesEndpoint, searchTerm);
      
      ApiConfig.logUrl('GET', url);
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Solicitud.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al buscar solicitudes',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  /// Obtener solicitudes con paginación
  Future<Map<String, dynamic>> getSolicitudesWithPagination(
    String token, {
    int page = 1,
    int? pageSize,
    Map<String, dynamic>? filters,
  }) async {
    try {
      var url = ApiConfig.getUrlWithPagination(
        ApiConfig.solicitudesEndpoint,
        page: page,
        pageSize: pageSize,
      );

      if (filters != null && filters.isNotEmpty) {
        final queryParams = Uri.parse(url).queryParameters;
        final allParams = {...queryParams, ...filters.map((k, v) => MapEntry(k, v.toString()))};
        url = ApiConfig.getUrlWithParams(ApiConfig.solicitudesEndpoint, allParams);
      }
      
      ApiConfig.logUrl('GET', url);
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'count': data['count'],
          'next': data['next'],
          'previous': data['previous'],
          'results': (data['results'] as List)
              .map((json) => Solicitud.fromJson(json))
              .toList(),
        };
      } else {
        throw ApiException(
          message: 'Error al obtener solicitudes paginadas',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  // ============================================
  // ESTADÍSTICAS Y REPORTES
  // ============================================
  
  /// Obtener resumen de solicitudes por estado
  Future<Map<String, int>> getSolicitudesCountByEstado(String token, int usuarioId) async {
    try {
      final solicitudes = await getSolicitudesByUsuario(token, usuarioId);
      
      Map<String, int> counts = {
        'pendientes': 0,
        'aprobadas': 0,
        'rechazadas': 0,
        'total': solicitudes.length,
      };

      for (var solicitud in solicitudes) {
        final estadoId = solicitud.estado?.estadoId;
        switch (estadoId) {
          case 1:
            counts['pendientes'] = (counts['pendientes'] ?? 0) + 1;
            break;
          case 2:
            counts['aprobadas'] = (counts['aprobadas'] ?? 0) + 1;
            break;
          case 3:
            counts['rechazadas'] = (counts['rechazadas'] ?? 0) + 1;
            break;
        }
      }

      return counts;
    } catch (e) {
      ApiConfig.logError(e.toString());
      rethrow;
    }
  }

  /// Verificar disponibilidad de laboratorio
  Future<bool> checkLabDisponibilidad(
    String token,
    int laboratorioId,
    DateTime fecha,
    String horaInicio,
    String horaFin,
  ) async {
    try {
      final solicitudes = await getSolicitudesByLaboratorio(token, laboratorioId);
      
      // Filtrar por fecha y verificar solapamiento de horarios
      for (var solicitud in solicitudes) {
        final estadoId = solicitud.estado?.estadoId;
        if (estadoId == 2) { // Solo aprobadas
          if (solicitud.fechaSolicitud.year == fecha.year &&
              solicitud.fechaSolicitud.month == fecha.month &&
              solicitud.fechaSolicitud.day == fecha.day) {
            // Verificar solapamiento de horarios
            return false;
          }
        }
      }
      
      return true;
    } catch (e) {
      ApiConfig.logError(e.toString());
      return false;
    }
  }
}