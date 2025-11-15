// lib/Services/reporte_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/reporte_model.dart';

class ReporteService {
  // ============================================
  // CONFIGURACIÓN BASE
  // ============================================
  final String baseUrl;
  final String Function() getToken;

  // 🆕 Configuración de timeouts
  static const Duration _defaultTimeout = Duration(seconds: 30);
  static const Duration _exportTimeout = Duration(minutes: 2); // Más tiempo para exportar

  ReporteService({
    required this.baseUrl,
    required this.getToken,
  });

  // ============================================
  // HEADERS PRIVADOS
  // ============================================
  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${getToken()}',
    };
  }

  // ============================================
  // 1. OBTENER KPIs
  // ============================================
  Future<ReporteKPIs> obtenerKPIs() async {
    try {
      print('📊 Obteniendo KPIs...');
      
      final response = await http
          .get(
            Uri.parse('$baseUrl/reportes/kpis/'),
            headers: _getHeaders(),
          )
          .timeout(_defaultTimeout);

      print('📊 KPIs Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        print('✅ KPIs obtenidos exitosamente');
        return ReporteKPIs.fromJson(data);
      } else {
        throw Exception('Error al obtener KPIs: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error en obtenerKPIs: $e');
      throw Exception('Error al obtener KPIs: $e');
    }
  }

  // ============================================
  // 2. OBTENER ACTIVIDAD MENSUAL
  // ============================================
  Future<List<ActividadMensual>> obtenerActividadMensual({int meses = 6}) async {
    try {
      print('📈 Obteniendo actividad mensual (últimos $meses meses)...');
      
      final response = await http
          .get(
            Uri.parse('$baseUrl/reportes/actividad-mensual/?meses=$meses'),
            headers: _getHeaders(),
          )
          .timeout(_defaultTimeout);

      print('📈 Actividad Mensual Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        final actividades = data.map((item) => ActividadMensual.fromJson(item)).toList();
        print('✅ Actividad mensual obtenida: ${actividades.length} meses');
        return actividades;
      } else {
        throw Exception('Error al obtener actividad mensual: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en obtenerActividadMensual: $e');
      throw Exception('Error al obtener actividad mensual: $e');
    }
  }

  // ============================================
  // 3. OBTENER DISTRIBUCIÓN POR PROGRAMAS
  // ============================================
  Future<List<DistribucionPrograma>> obtenerDistribucionProgramas({
    FiltroReporte? filtros,
  }) async {
    try {
      print('🎓 Obteniendo distribución por programas...');
      
      // Construir query params
      final queryParams = filtros?.toQueryParams() ?? {};
      final uri = Uri.parse('$baseUrl/reportes/distribucion-programas/')
          .replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: _getHeaders())
          .timeout(_defaultTimeout);

      print('🎓 Distribución Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        final programas = data.map((item) => DistribucionPrograma.fromJson(item)).toList();
        print('✅ Distribución obtenida: ${programas.length} programas');
        return programas;
      } else {
        throw Exception('Error al obtener distribución: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en obtenerDistribucionProgramas: $e');
      throw Exception('Error al obtener distribución por programas: $e');
    }
  }

  // ============================================
  // 4. OBTENER EQUIPOS MÁS USADOS
  // ============================================
  Future<List<EquipoMasUsado>> obtenerEquiposMasUsados({
    int limite = 10,
    FiltroReporte? filtros,
  }) async {
    try {
      print('🔧 Obteniendo equipos más usados (límite: $limite)...');
      
      // Construir query params
      final queryParams = filtros?.toQueryParams() ?? {};
      queryParams['limite'] = limite.toString();
      
      final uri = Uri.parse('$baseUrl/reportes/equipos-mas-usados/')
          .replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: _getHeaders())
          .timeout(_defaultTimeout);

      print('🔧 Equipos Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        final equipos = data.map((item) => EquipoMasUsado.fromJson(item)).toList();
        print('✅ Equipos obtenidos: ${equipos.length} equipos');
        return equipos;
      } else {
        throw Exception('Error al obtener equipos: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en obtenerEquiposMasUsados: $e');
      throw Exception('Error al obtener equipos más usados: $e');
    }
  }

  // ============================================
  // 5. OBTENER HISTORIAL
  // ============================================
  Future<List<HistorialActividad>> obtenerHistorial({
    FiltroReporte? filtros,
    int limite = 50,
  }) async {
    try {
      print('📜 Obteniendo historial (límite: $limite)...');
      
      // Construir query params
      final queryParams = filtros?.toQueryParams() ?? {};
      queryParams['limite'] = limite.toString();
      
      final uri = Uri.parse('$baseUrl/reportes/historial/')
          .replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: _getHeaders())
          .timeout(_defaultTimeout);

      print('📜 Historial Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        final historial = data.map((item) => HistorialActividad.fromJson(item)).toList();
        print('✅ Historial obtenido: ${historial.length} actividades');
        return historial;
      } else {
        throw Exception('Error al obtener historial: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en obtenerHistorial: $e');
      throw Exception('Error al obtener historial: $e');
    }
  }

  // ============================================
  // 6. 🆕 OBTENER RESUMEN DE ENTREGAS Y DEVOLUCIONES
  // ============================================
 // ============================================
  // 6. 🆕 OBTENER RESUMEN DE ENTREGAS Y DEVOLUCIONES
  // ============================================
  Future<ReporteEntregasData> obtenerEntregasDevoluciones({
    FiltroReporte? filtros,
  }) async {
    try {
      print('🚚 Obteniendo resumen de entregas/devoluciones...');
      
      final queryParams = filtros?.toQueryParams() ?? {};
      final uri = Uri.parse('$baseUrl/reportes/entregas-devoluciones/')
          .replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: _getHeaders())
          .timeout(_defaultTimeout);

      print('🚚 Entregas Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        print('✅ Resumen de entregas obtenido exitosamente');
        return ReporteEntregasData.fromJson(data);
      } else {
        throw Exception('Error al obtener resumen de entregas: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error en obtenerEntregasDevolVuciones: $e');
      throw Exception('Error al obtener resumen de entregas: $e');
    }
  }

  // ============================================
  // 7. EXPORTAR REPORTE (CORREGIDO ⭐)
  // ============================================
  Future<String> exportarReporte({
    required String formato, // 'pdf', 'excel', 'csv'
    FiltroReporte? filtros,
  }) async {
    try {
      print('📥 Iniciando exportación de reporte...');
      print('   Formato: ${formato.toUpperCase()}');
      
      // Preparar body
      Map<String, dynamic> body = {'formato': formato.toLowerCase()};
      if (filtros != null) {
        body.addAll(filtros.toQueryParams());
      }

      print('   Body: ${json.encode(body)}');

      // Hacer POST al endpoint de exportar
      final response = await http
          .post(
            Uri.parse('$baseUrl/reportes/exportar/'),
            headers: _getHeaders(),
            body: json.encode(body),
          )
          .timeout(_exportTimeout);

      print('📥 Exportar Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        print('📥 Response data: $data');
        
        final relativeUrl = data['url'] ?? data['file_url'];
        
        if (relativeUrl == null || relativeUrl.isEmpty) {
          throw Exception('URL del archivo no encontrada en la respuesta');
        }

        // ⭐⭐⭐ CORRECCIÓN CRÍTICA DEL BUG 404 ⭐⭐⭐
        if (relativeUrl.startsWith('http://') || relativeUrl.startsWith('https://')) {
          print('✅ URL absoluta detectada: $relativeUrl');
          return relativeUrl;
        }
        
        final cleanBaseUrl = baseUrl.replaceAll('/api', '');
        final fullUrl = '$cleanBaseUrl$relativeUrl'; // SIN doble slash
        
        print('✅ Reporte exportado exitosamente');
        print('   Base URL limpia: $cleanBaseUrl');
        print('   Relative URL: $relativeUrl');
        print('   Full URL: $fullUrl');
        
        return fullUrl;
      } else {
        final errorBody = utf8.decode(response.bodyBytes);
        print('❌ Error en respuesta: $errorBody');
        throw Exception('Error al exportar reporte: ${response.statusCode} - $errorBody');
      }
    } catch (e) {
      print('❌ Error en exportarReporte: $e');
      throw Exception('Error al exportar reporte: $e');
    }
  }

  // ============================================
  // 8. 🆕 VERIFICAR DISPONIBILIDAD DEL ARCHIVO
  // ============================================
  Future<bool> verificarArchivoDisponible(String url) async {
    try {
      print('🔍 Verificando disponibilidad del archivo: $url');
      
      final response = await http
          .head(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      final disponible = response.statusCode == 200;
      print(disponible ? '✅ Archivo disponible' : '❌ Archivo no disponible (${response.statusCode})');
      
      return disponible;
    } catch (e) {
      print('❌ Error al verificar archivo: $e');
      return false;
    }
  }

  // ============================================
  // 9. 🆕 DESCARGAR ARCHIVO (para guardar localmente)
  // ============================================
  Future<List<int>> descargarArchivo(String url) async {
    try {
      print('⬇️ Descargando archivo: $url');
      
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(minutes: 5));

      if (response.statusCode == 200) {
        print('✅ Archivo descargado: ${response.bodyBytes.length} bytes');
        return response.bodyBytes;
      } else {
        throw Exception('Error al descargar archivo: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error al descargar archivo: $e');
      throw Exception('Error al descargar archivo: $e');
    }
  }

  // ============================================
  // 10. 🆕 OBTENER RESUMEN RÁPIDO (para dashboard)
  // ============================================
  // ============================================
  // 10. 🆕 OBTENER RESUMEN RÁPIDO (para dashboard)
  // ============================================
  Future<Map<String, dynamic>> obtenerResumenRapido() async {
    try {
      print('⚡ Obteniendo resumen rápido...');
      
      final kpis = await obtenerKPIs();
      
      return {
        'usuarios_activos': kpis.usuariosActivos,
        'prestamos_activos': kpis.prestamosActivos,
        'reservas_semana': kpis.reservasSemana,
        'equipos_fuera_servicio': kpis.equiposFueraServicio,
        'comparacion': kpis.comparacionMesAnterior,
        'timestamp': DateTime.now().toIso8601String(), 
      };
    } catch (e) {
      print('❌ Error en obtenerResumenRapido: $e');
      throw Exception('Error al obtener resumen rápido: $e');
    }
  }

  // ============================================
  // 11. 🆕 LIMPIAR CACHÉ (si implementas caché local)
  // ============================================
  Future<void> limpiarCache() async {
    print('🧹 Limpiando caché de reportes...');
    // Lógica de limpieza...
    print('✅ Caché limpiado');
  }
}