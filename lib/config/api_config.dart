class ApiConfig {
  // ============================================
  // CONFIGURACIÓN DEL SERVIDOR
  // ============================================
  static const String baseUrl = 'http://localhost:8000'; // Android Emulator
  // static const String baseUrl = 'http://localhost:8000'; // iOS Simulator
  // static const String baseUrl = 'http://192.168.1.X:8000'; // Dispositivo físico (reemplaza X con tu IP)
  
  // ============================================
  // ENDPOINTS DE AUTENTICACIÓN (/api/auth/)
  // ============================================
  static const String authLoginEndpoint = '/api/auth/token/';
  static const String authRefreshTokenEndpoint = '/api/auth/token/refresh/';
  static const String authRegisterEndpoint = '/api/auth/register/';
  static const String authMeEndpoint = '/api/auth/me/';
  
  // ============================================
  // ENDPOINTS DE USUARIOS (/api/auth/usuarios/)
  // ============================================
  static const String usuariosEndpoint = '/api/auth/usuarios/';
  static const String usuariosProgramasEndpoint = '/api/auth/usuarios-programas/';
  
  // ============================================
  // ENDPOINTS DE MAESTROS (/api/maestros/)
  // ============================================
  
  // Roles
  static const String rolesEndpoint = '/api/maestros/roles/';
  
  // Tipos de Identificación
  static const String tiposIdentificacionEndpoint = '/api/maestros/tipos-identificacion/';
  
  // Tipos de Solicitantes
  static const String tiposSolicitantesEndpoint = '/api/maestros/tipos-solicitantes/';
  
  // Facultades
  static const String facultadesEndpoint = '/api/maestros/facultades/';
  
  // Programas
  static const String programasEndpoint = '/api/maestros/programas/';
  
  // Estados
  static const String estadosEndpoint = '/api/maestros/estados/';
  
  // Categorías
  static const String categoriasEndpoint = '/api/maestros/categorias/';
  
  // Objetos
  static const String objetosEndpoint = '/api/maestros/objetos/';
  
  // Laboratorios
  static const String laboratoriosEndpoint = '/api/maestros/laboratorios/';
  
  // Horarios de Laboratorio
  static const String horariosLaboratorioEndpoint = '/api/maestros/horarios-laboratorio/';
  
  // Tipos de Servicio
  static const String tiposServicioEndpoint = '/api/maestros/tipos-servicio/';
  
  // Frecuencias de Servicio
  static const String frecuenciasServicioEndpoint = '/api/maestros/frecuencias-servicio/';
  
  // Entregas
  static const String entregasEndpoint = '/api/maestros/entregas/';
  
  // Devoluciones
  static const String devolucionesEndpoint = '/api/maestros/devoluciones/';
  
  // ============================================
  // ENDPOINTS DE RESERVAS (/api/reservas/)
  // ============================================
  
  // Solicitudes
  static const String solicitudesEndpoint = '/api/reservas/solicitudes/';
  
  // Participantes (Integrantes de Solicitud)
  static const String participantesEndpoint = '/api/reservas/participantes/';
  
  // ============================================
  // DOCUMENTACIÓN API
  // ============================================
  static const String apiDocsEndpoint = '/api/docs/';
  static const String apiSchemaEndpoint = '/api/schema/';
  
  // ============================================
  // MÉTODOS HELPER PARA CONSTRUIR URLs COMPLETAS
  // ============================================
  
  /// Construye la URL completa para un endpoint
  static String getFullUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }
  
  /// Construye la URL para obtener un recurso por ID
  static String getDetailUrl(String endpoint, dynamic id) {
    return '$baseUrl$endpoint$id/';
  }
  
  /// Construye la URL con query parameters
  static String getUrlWithParams(String endpoint, Map<String, dynamic> params) {
    if (params.isEmpty) return '$baseUrl$endpoint';
    
    final queryString = params.entries
        .where((entry) => entry.value != null)
        .map((entry) => '${entry.key}=${Uri.encodeComponent(entry.value.toString())}')
        .join('&');
    
    return '$baseUrl$endpoint?$queryString';
  }
  
  // ============================================
  // HEADERS PARA PETICIONES HTTP
  // ============================================
  
  /// Headers básicos sin autenticación
  static Map<String, String> getBasicHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }
  
  /// Headers con token de autenticación
  static Map<String, String> getAuthHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
  
  /// Headers para multipart/form-data (subida de archivos)
  static Map<String, String> getMultipartHeaders(String token) {
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      // Content-Type se establece automáticamente con MultipartRequest
    };
  }
  
  // ============================================
  // CONFIGURACIÓN DE TIMEOUTS
  // ============================================
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // ============================================
  // PAGINACIÓN
  // ============================================
  static const int defaultPageSize = 10;
  
  /// Construye URL con paginación
  static String getUrlWithPagination(String endpoint, {int page = 1, int? pageSize}) {
    final size = pageSize ?? defaultPageSize;
    return getUrlWithParams(endpoint, {
      'page': page,
      'page_size': size,
    });
  }
  
  // ============================================
  // FILTROS Y BÚSQUEDA
  // ============================================
  
  /// Construye URL con filtro de búsqueda
  static String getUrlWithSearch(String endpoint, String searchTerm) {
    return getUrlWithParams(endpoint, {'search': searchTerm});
  }
  
  /// Construye URL con múltiples filtros
  static String getUrlWithFilters(String endpoint, Map<String, dynamic> filters) {
    return getUrlWithParams(endpoint, filters);
  }
  
  // ============================================
  // ORDENAMIENTO
  // ============================================
  
  /// Construye URL con ordenamiento
  /// ordering: campo por el que ordenar (ej: 'nombre', '-fecha_creacion')
  static String getUrlWithOrdering(String endpoint, String ordering) {
    return getUrlWithParams(endpoint, {'ordering': ordering});
  }
  
  // ============================================
  // URLs ESPECÍFICAS PARA ACCIONES PERSONALIZADAS
  // ============================================
  
  // Para Objetos
  static String getObjetosDisponiblesUrl() {
    return getUrlWithParams(objetosEndpoint, {'activo': true});
  }
  
  static String getObjetosPorCategoriaUrl(int categoriaId) {
    return getUrlWithParams(objetosEndpoint, {'Categoria_Id': categoriaId});
  }
  
  // Para Laboratorios
  static String getHorariosPorLaboratorioUrl(int laboratorioId) {
    return getUrlWithParams(horariosLaboratorioEndpoint, {'Laboratorio_Id': laboratorioId});
  }
  
  // Para Programas
  static String getProgramasPorFacultadUrl(int facultadId) {
    return getUrlWithParams(programasEndpoint, {'Facultad_Id': facultadId});
  }
  
  // Para Solicitudes
  static String getSolicitudesPorUsuarioUrl(int usuarioId) {
    return getUrlWithParams(solicitudesEndpoint, {'Usuario_Id': usuarioId});
  }
  
  static String getSolicitudesPorEstadoUrl(int estadoId) {
    return getUrlWithParams(solicitudesEndpoint, {'Estado_Id': estadoId});
  }
  
  static String getSolicitudesPorLaboratorioUrl(int laboratorioId) {
    return getUrlWithParams(solicitudesEndpoint, {'Laboratorio_Id': laboratorioId});
  }
  
  // ============================================
  // VALIDACIÓN DE CONEXIÓN
  // ============================================
  
  /// URL para probar la conexión con el servidor
  static String getPingUrl() {
    return '$baseUrl/api/maestros/'; // Root de la API
  }
  
  // ============================================
  // MODO DEBUG
  // ============================================
  static const bool isDebugMode = true; // Cambiar a false en producción
  
  /// Log de URLs (solo en modo debug)
  static void logUrl(String method, String url) {
    if (isDebugMode) {
      print('[$method] $url');
    }
  }
  
  /// Log de respuesta (solo en modo debug)
  static void logResponse(int statusCode, dynamic body) {
    if (isDebugMode) {
      print('Response [$statusCode]: ${body.toString().substring(0, body.toString().length > 200 ? 200 : body.toString().length)}...');
    }
  }
  
  /// Log de error (solo en modo debug)
  static void logError(String error) {
    if (isDebugMode) {
      print('❌ ERROR: $error');
    }
  }
}