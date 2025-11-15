import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:login/config/api_config.dart'; 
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
Future<List<Objeto>> getObjetos(String token) async {
    final url = ApiConfig.getFullUrl(ApiConfig.objetosEndpoint);

    final response = await http.get(
      Uri.parse(url),
      headers: ApiConfig.getAuthHeaders(token),
    ).timeout(ApiConfig.connectionTimeout);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Objeto.fromJson(e)).toList();
    } else {
      throw ApiException(
        message: 'Error al obtener objetos',
        statusCode: response.statusCode,
        data: response.body,
      );
    }
  }

  // ✅ Crear un nuevo objeto
  Future<bool> createObjeto(String token, Map<String, dynamic> data) async {
    final url = ApiConfig.getFullUrl(ApiConfig.objetosEndpoint);

    final response = await http.post(
      Uri.parse(url),
      headers: ApiConfig.getAuthHeaders(token),
      body: json.encode(data),
    );

    if (response.statusCode == 201) {
      print('✅ Objeto creado correctamente');
      return true;
    } else {
      print('❌ Error al crear objeto: ${response.statusCode}');
      print(response.body);
      return false;
    }
  }

  // ✅ Actualizar objeto existente
  Future<Objeto> updateObjeto(String token, int id, Map<String, dynamic> data) async {
    final url = ApiConfig.getDetailUrl(ApiConfig.objetosEndpoint, id);

    final response = await http.patch(
      Uri.parse(url),
      headers: ApiConfig.getAuthHeaders(token),
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return Objeto.fromJson(json.decode(response.body));
    } else {
      throw ApiException(
        message: 'Error al actualizar objeto',
        statusCode: response.statusCode,
        data: response.body,
      );
    }
  }

  // ✅ Eliminar objeto
  Future<bool> deleteObjeto(String token, int id) async {
    final url = ApiConfig.getDetailUrl(ApiConfig.objetosEndpoint, id);

    final response = await http.delete(
      Uri.parse(url),
      headers: ApiConfig.getAuthHeaders(token),
    );

    if (response.statusCode == 204) {
      print('✅ Objeto eliminado correctamente');
      return true;
    } else {
      print('❌ Error al eliminar objeto: ${response.statusCode}');
      print(response.body);
      return false;
    }
  }

  // ============================================
  // LABORATORIOS
  // ============================================
    /// Obtener todos los laboratorios
  Future<List<Laboratorio>> getLaboratorios(String token, {Map<String, dynamic>? filters}) async {
    try {
      final url = filters != null 
          ? ApiConfig.getUrlWithFilters(ApiConfig.laboratoriosEndpoint, filters)
          : ApiConfig.getFullUrl(ApiConfig.laboratoriosEndpoint);
      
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

  /// Obtener laboratorio por ID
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

  /// Crear nuevo laboratorio
  Future<bool> createLaboratorio(String token, Map<String, dynamic> data) async {
  final url = Uri.parse(ApiConfig.getFullUrl(ApiConfig.laboratoriosEndpoint));
  
  final response = await http.post(
    url,
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode(data),
  );

  if (response.statusCode == 201) {
    print('✅ Laboratorio creado correctamente');
    return true;
  } else {
    print('❌ Error al crear laboratorio: ${response.statusCode}');
    print(response.body);
    return false;
  }
}


  /// Actualizar laboratorio
  Future<Laboratorio> updateLaboratorio(String token, int id, Map<String, dynamic> data) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.laboratoriosEndpoint, id);
      
      ApiConfig.logUrl('PATCH', url);
      
      final response = await http.patch(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
        body: json.encode(data),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        return Laboratorio.fromJson(json.decode(response.body));
      } else {
        throw ApiException(
          message: 'Error al actualizar laboratorio',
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

  /// Eliminar laboratorio
  Future<void> deleteLaboratorio(String token, int id) async {
    try {
      final url = ApiConfig.getDetailUrl(ApiConfig.laboratoriosEndpoint, id);
      
      ApiConfig.logUrl('DELETE', url);
      
      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.getAuthHeaders(token),
      ).timeout(ApiConfig.connectionTimeout);

      ApiConfig.logResponse(response.statusCode, response.body);

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw ApiException(
          message: 'Error al eliminar laboratorio',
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
  Future<HorarioLaboratorio> createHorarioLaboratorio(String token, Map<String, dynamic> data) async {
  try {
    final url = ApiConfig.getFullUrl(ApiConfig.horariosLaboratorioEndpoint);
    
    ApiConfig.logUrl('POST', url);
    
    final response = await http.post(
      Uri.parse(url),
      headers: ApiConfig.getAuthHeaders(token),
      body: json.encode(data),
    ).timeout(ApiConfig.connectionTimeout);

    ApiConfig.logResponse(response.statusCode, response.body);

    if (response.statusCode == 201) {
      return HorarioLaboratorio.fromJson(json.decode(response.body));
    } else {
      throw ApiException(
        message: 'Error al crear horario de laboratorio',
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