// lib/providers/reporte_provider.dart

import 'package:flutter/material.dart';
import 'package:login/models/reporte_model.dart';
import 'package:login/Service/reporte_service.dart';


class ReporteProvider with ChangeNotifier {
  ReporteService _reporteService;

  ReporteProvider({required ReporteService reporteService}) : _reporteService = reporteService;

  void updateToken(String newToken) {
    _reporteService = ReporteService(baseUrl: _reporteService.baseUrl, getToken: () => newToken);
  }

  // ============================================
  // ESTADOS
  // ============================================
  bool _isLoading = false;
  bool _isExporting = false; 
  String? _error;
  double _exportProgress = 0.0; 

  // ============================================
  // DATOS
  // ============================================
  ReporteKPIs? _kpis;
  List<ActividadMensual> _actividadMensual = [];
  List<DistribucionPrograma> _distribucionProgramas = [];
  List<EquipoMasUsado> _equiposMasUsados = [];
  List<HistorialActividad> _historial = [];
  // === 🆕 NUEVO ESTADO ===
  ReporteEntregasData? _reporteEntregas;

  // ============================================
  // FILTROS ACTUALES
  // ============================================
  FiltroReporte _filtros = FiltroReporte(
    fechaDesde: DateTime.now().subtract(const Duration(days: 30)),
    fechaHasta: DateTime.now(),
  );

  // ============================================
  // GETTERS
  // ============================================
  bool get isLoading => _isLoading;
  bool get isExporting => _isExporting;
  String? get error => _error;
  double get exportProgress => _exportProgress;
  ReporteKPIs? get kpis => _kpis;
  List<ActividadMensual> get actividadMensual => _actividadMensual;
  List<DistribucionPrograma> get distribucionProgramas => _distribucionProgramas;
  List<EquipoMasUsado> get equiposMasUsados => _equiposMasUsados;
  List<HistorialActividad> get historial => _historial;
  // === 🆕 NUEVO GETTER ===
  ReporteEntregasData? get reporteEntregas => _reporteEntregas;
  
  FiltroReporte get filtros => _filtros;

  // === 🆕 hasDatos ACTUALIZADO ===
  bool get hasDatos {
    return _kpis != null ||
            _actividadMensual.isNotEmpty ||
            _distribucionProgramas.isNotEmpty ||
            _equiposMasUsados.isNotEmpty ||
            _historial.isNotEmpty ||
            _reporteEntregas != null; // <-- Añadido
  }

  // ============================================
  // CARGAR TODOS LOS DATOS (ACTUALIZADO)
  // ============================================
  Future<void> cargarTodosLosDatos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Ejecuta todas las cargas en paralelo
      await Future.wait([
        cargarKPIs(),
        cargarActividadMensual(),
        cargarDistribucionProgramas(),
        cargarEquiposMasUsados(),
        cargarHistorial(),
        cargarDatosEntregas(), // <-- 🆕 LLAMADA AÑADIDA
      ]);
    } catch (e) {
      // El error ya se maneja y notifica en los métodos individuales
      // Pero lo asignamos aquí para asegurar que el error general se muestre
      _error = 'Error al cargar datos: ${e.toString()}';
      print('❌ Error en cargarTodosLosDatos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================
  // CARGAR KPIs
  // ============================================
  Future<void> cargarKPIs() async {
    try {
      _kpis = await _reporteService.obtenerKPIs();
      print('✅ KPIs cargados: ${_kpis?.usuariosActivos} usuarios activos');
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar KPIs: $e';
      print('❌ Error al cargar KPIs: $e');
      notifyListeners();
      rethrow;
    }
  }

  // ============================================
  // CARGAR ACTIVIDAD MENSUAL
  // ============================================
  Future<void> cargarActividadMensual() async {
    try {
      _actividadMensual = await _reporteService.obtenerActividadMensual(meses: 6);
      print('✅ Actividad mensual cargada: ${_actividadMensual.length} meses');
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar actividad mensual: $e';
      print('❌ Error al cargar actividad mensual: $e');
      notifyListeners();
      rethrow;
    }
  }

  // ============================================
  // CARGAR DISTRIBUCIÓN POR PROGRAMAS
  // ============================================
  Future<void> cargarDistribucionProgramas() async {
    try {
      _distribucionProgramas = await _reporteService.obtenerDistribucionProgramas(
        filtros: _filtros,
      );
      print('✅ Distribución cargada: ${_distribucionProgramas.length} programas');
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar distribución: $e';
      print('❌ Error al cargar distribución: $e');
      notifyListeners();
      rethrow;
    }
  }

  // ============================================
  // CARGAR EQUIPOS MÁS USADOS
  // ============================================
  Future<void> cargarEquiposMasUsados() async {
    try {
      _equiposMasUsados = await _reporteService.obtenerEquiposMasUsados(
        limite: 10,
        filtros: _filtros,
      );
      print('✅ Equipos cargados: ${_equiposMasUsados.length} equipos');
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar equipos: $e';
      print('❌ Error al cargar equipos: $e');
      notifyListeners();
      rethrow;
    }
  }

  // ============================================
  // CARGAR HISTORIAL
  // ============================================
  Future<void> cargarHistorial() async {
    try {
      _historial = await _reporteService.obtenerHistorial(
        filtros: _filtros,
        limite: 50,
      );
      print('✅ Historial cargado: ${_historial.length} actividades');
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar historial: $e';
      print('❌ Error al cargar historial: $e');
      notifyListeners();
      rethrow;
    }
  }

  // ============================================
  // 🆕 CARGAR DATOS DE ENTREGAS Y DEVOLUCIONES
  // ============================================
  Future<void> cargarDatosEntregas() async {
    try {
      _reporteEntregas = await _reporteService.obtenerEntregasDevoluciones(
        filtros: _filtros,
      );
      print('✅ Entregas/Devoluciones cargadas');
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar entregas: $e';
      print('❌ Error al cargar entregas: $e');
      notifyListeners();
      rethrow; // Propaga el error a Future.wait
    }
  }

  // ============================================
  // ACTUALIZAR FILTROS
  // ============================================
  void actualizarFiltros(FiltroReporte nuevosFiltros) {
    _filtros = nuevosFiltros;
    print('📝 Filtros actualizados: ${_filtros.descripcion}');
    notifyListeners();
  }

  // ============================================
  // APLICAR FILTROS Y RECARGAR
  // ============================================
  Future<void> aplicarFiltros() async {
    print('🔄 Aplicando filtros y recargando datos...');
    await cargarTodosLosDatos();
  }

  // ============================================
  // RESTABLECER FILTROS
  // ============================================
  void restablecerFiltros() {
    _filtros = FiltroReporte(
      fechaDesde: DateTime.now().subtract(const Duration(days: 30)),
      fechaHasta: DateTime.now(),
    );
    print('🔄 Filtros restablecidos a últimos 30 días');
    notifyListeners();
  }

  // ============================================
  // EXPORTAR REPORTE (MEJORADO)
  // ============================================
  Future<String> exportarReporte(String formato) async {
    _isExporting = true;
    _exportProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      print('📥 Iniciando exportación en formato: ${formato.toUpperCase()}');
      
      _exportProgress = 0.3;
      notifyListeners();

      final url = await _reporteService.exportarReporte(
        formato: formato,
        filtros: _filtros,
      );

      _exportProgress = 1.0;
      notifyListeners();

      print('✅ Reporte exportado exitosamente: $url');
      return url;
    } catch (e) {
      _error = 'Error al exportar reporte: $e';
      _exportProgress = 0.0;
      print('❌ Error al exportar reporte: $e');
      notifyListeners();
      rethrow;
    } finally {
      _isExporting = false;
      notifyListeners();
    }
  }

  // ============================================
  // LIMPIAR ERROR
  // ============================================
  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  // ============================================
  // LIMPIAR TODOS LOS DATOS (ACTUALIZADO)
  // ============================================
  void limpiarDatos() {
    _kpis = null;
    _actividadMensual = [];
    _distribucionProgramas = [];
    _equiposMasUsados = [];
    _historial = [];
    _reporteEntregas = null; // <-- 🆕 AÑADIDO
    _error = null;
    print('🧹 Datos limpiados');
    notifyListeners();
  }

  // ============================================
  // REFRESCAR DATOS
  // ============================================
  Future<void> refrescar() async {
    print('🔄 Refrescando todos los datos...');
    await cargarTodosLosDatos();
  }
}