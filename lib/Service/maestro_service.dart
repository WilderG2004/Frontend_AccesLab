import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../core/errors/exceptions.dart';
import '../models/maestro_model.dart';

class MaestrosService {
  // ============================================
  // TIPO DE IDENTIFICACIÓN
  // ============================================
  Future<List<TipoIdentificacion>> getTiposIdentificacion(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.tiposIdentificacionEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => TipoIdentificacion.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener tipos de identificación',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  Future<TipoIdentificacion> getTipoIdentificacionById(String token, int id) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.tiposIdentificacionEndpoint, id);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        return TipoIdentificacion.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al obtener tipo de identificación',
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
  // TIPO DE SOLICITANTE
  // ============================================
  Future<List<TipoSolicitante>> getTiposSolicitantes(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.tiposSolicitantesEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => TipoSolicitante.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener tipos de solicitantes',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  Future<TipoSolicitante> getTipoSolicitanteById(String token, int id) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.tiposSolicitantesEndpoint, id);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        return TipoSolicitante.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al obtener tipo de solicitante',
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
  // ROLES
  // ============================================
  Future<List<Rol>> getRoles(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.rolesEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Rol.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener roles',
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
  // FACULTADES
  // ============================================
  Future<List<Facultad>> getFacultades(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.facultadesEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Facultad.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener facultades',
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
  // PROGRAMAS
  // ============================================
  Future<List<Programa>> getProgramas(String token, {int? facultadId}) async {
    try {
      final url = facultadId != null
          ? ApiConfig.getProgramasPorFacultadUrl(facultadId)
          : ApiConfig.getFullUrl(ApiConfig.programasEndpoint);
      
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Programa.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener programas',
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
  // ESTADOS
  // ============================================
  Future<List<Estado>> getEstados(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.estadosEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Estado.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener estados',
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
  // CATEGORÍAS
  // ============================================
  Future<List<Categoria>> getCategorias(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.categoriasEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Categoria.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener categorías',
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
  // OBJETOS
  // ============================================
  Future<List<Objeto>> getObjetos(String token, {bool? activo, int? categoriaId}) async {
    try {
      Map<String, dynamic> filters = {};
      if (activo != null) filters['activo'] = activo;
      if (categoriaId != null) filters['Categoria_Id'] = categoriaId;

      final url = filters.isNotEmpty
          ? ApiConfig.getUrlWithFilters(ApiConfig.objetosEndpoint, filters)
          : ApiConfig.getFullUrl(ApiConfig.objetosEndpoint);
      
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Objeto.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener objetos',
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
  // LABORATORIOS
  // ============================================
  Future<List<Laboratorio>> getLaboratorios(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.laboratoriosEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Laboratorio.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener laboratorios',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }

  Future<Laboratorio> getLaboratorioById(String token, int id) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.laboratoriosEndpoint, id);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        return Laboratorio.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al obtener laboratorio',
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
  // HORARIOS DE LABORATORIO
  // ============================================
  Future<List<HorarioLaboratorio>> getHorariosLaboratorio(String token, {int? laboratorioId}) async {
    try {
      final url = laboratorioId != null
          ? ApiConfig.getHorariosPorLaboratorioUrl(laboratorioId)
          : ApiConfig.getFullUrl(ApiConfig.horariosLaboratorioEndpoint);
      
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => HorarioLaboratorio.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener horarios de laboratorio',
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
  // TIPO DE SERVICIO
  // ============================================
  Future<List<TipoServicio>> getTiposServicio(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.tiposServicioEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => TipoServicio.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener tipos de servicio',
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
  // FRECUENCIA DE SERVICIO
  // ============================================
  Future<List<FrecuenciaServicio>> getFrecuenciasServicio(String token) async {
    try {
      final url = ApiConfig.getFullUrl(ApiConfig.frecuenciasServicioEndpoint);
      ApiConfig.logUrl('GET', url);

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => FrecuenciaServicio.fromJson(json)).toList();
      } else {
        throw ApiException(
          message: 'Error al obtener frecuencias de servicio',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      ApiConfig.logError(e.toString());
      if (e is ApiException) rethrow;
      throw NetworkException('Error de conexión: $e');
    }
  }
}