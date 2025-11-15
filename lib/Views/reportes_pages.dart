// lib/pages/reportes_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:login/Providers/reporte_provider.dart';
import '../models/reporte_model.dart';
import 'dart:math' as math;

class ReportesPage extends StatefulWidget {
  const ReportesPage({Key? key}) : super(key: key);

  @override
  State<ReportesPage> createState() => _ReportesPageState();
}

class _ReportesPageState extends State<ReportesPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ReporteProvider _reporteProvider;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this); // Cambiado de 4 a 5
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized) {
      _reporteProvider = Provider.of<ReporteProvider>(context, listen: false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _reporteProvider.cargarTodosLosDatos();
      });
      

      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF4FC3C3),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Consumer<ReporteProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.kpis == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF4FC3C3),
              ),
            );
          }

          if (provider.error != null && provider.kpis == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
                  const SizedBox(height: 16),
                  const Text(
                    'Error al cargar los datos',
                    style: TextStyle(fontSize: 18, color: Color(0xFF2C3E50)),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      provider.error ?? '',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => provider.cargarTodosLosDatos(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4FC3C3),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(provider),
                const SizedBox(height: 24),
                _buildFilters(provider),
                const SizedBox(height: 24),
                _buildKPIs(provider),
                const SizedBox(height: 24),
                Expanded(
                  child: _buildTabsContent(provider),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(ReporteProvider provider) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF4FC3C3).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.analytics_outlined,
            color: Color(0xFF4FC3C3),
            size: 32,
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Panel de Reportes',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              Text(
                'Analiza la actividad y rendimiento de los laboratorios AccesLab',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
        ),
        if (provider.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF4FC3C3),
              ),
            ),
          ),
        ElevatedButton.icon(
          onPressed: () => _showExportDialog(context, provider),
          icon: const Icon(Icons.download, size: 20),
          label: const Text('Exportar Reporte'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4FC3C3),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(ReporteProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_list, color: Color(0xFF4FC3C3)),
              const SizedBox(width: 8),
              const Text(
                'Filtros de Reporte',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  provider.restablecerFiltros();
                  provider.aplicarFiltros();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Restablecer'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildDateFilter(
                'Desde',
                provider.filtros.fechaDesde ?? DateTime.now().subtract(const Duration(days: 30)),
                (date) {
                  provider.actualizarFiltros(
                    FiltroReporte(
                      fechaDesde: date,
                      fechaHasta: provider.filtros.fechaHasta,
                      estadoId: provider.filtros.estadoId,
                      programaId: provider.filtros.programaId,
                    ),
                  );
                },
              ),
              _buildDateFilter(
                'Hasta',
                provider.filtros.fechaHasta ?? DateTime.now(),
                (date) {
                  provider.actualizarFiltros(
                    FiltroReporte(
                      fechaDesde: provider.filtros.fechaDesde,
                      fechaHasta: date,
                      estadoId: provider.filtros.estadoId,
                      programaId: provider.filtros.programaId,
                    ),
                  );
                },
              ),
              SizedBox(
                width: 150,
                child: ElevatedButton.icon(
                  onPressed: provider.isLoading ? null : () => provider.aplicarFiltros(),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Aplicar filtros'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C3E50),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilter(String label, DateTime date, Function(DateTime) onChanged) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: date,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) onChanged(picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[50],
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    '${date.day}/${date.month}/${date.year}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKPIs(ReporteProvider provider) {
    final kpis = provider.kpis;
    if (kpis == null) return const SizedBox();

    return Row(
      children: [
        _buildKPICard(
          'Usuarios Activos',
          kpis.usuariosActivos.toString(),
          Icons.people,
          Colors.green,
          kpis.comparacionMesAnterior ?? 'Últimos 30 días',
        ),
        const SizedBox(width: 16),
        _buildKPICard(
          'Préstamos Activos',
          kpis.prestamosActivos.toString(),
          Icons.loop,
          Colors.blue,
          'Estado: Aprobados',
        ),
        const SizedBox(width: 16),
        _buildKPICard(
          'Reservas esta Semana',
          kpis.reservasSemana.toString(),
          Icons.event,
          Colors.orange,
          'Esta semana',
        ),
        const SizedBox(width: 16),
        _buildKPICard(
          'Equipos Fuera de Servicio',
          kpis.equiposFueraServicio.toString(),
          Icons.warning,
          Colors.red,
          'Requieren atención',
        ),
      ],
    );
  }

  Widget _buildKPICard(String title, String value, IconData icon, Color color, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const Spacer(),
                Icon(Icons.trending_up, size: 16, color: Colors.grey[400]),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabsContent(ReporteProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF4FC3C3),
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: const Color(0xFF4FC3C3),
              isScrollable: true,
              tabs: const [
                Tab(icon: Icon(Icons.trending_up), text: 'Actividad General'),
                Tab(icon: Icon(Icons.pie_chart), text: 'Por Programas'),
                Tab(icon: Icon(Icons.bar_chart), text: 'Equipos'),
                Tab(icon: Icon(Icons.swap_horiz), text: 'Entregas y Devoluciones'), // Nueva pestaña
                Tab(icon: Icon(Icons.history), text: 'Historial'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildActividadTab(provider),
                _buildDistribucionTab(provider),
                _buildEquiposTab(provider),
                _buildEntregasDevolucionesTab(provider), // Nueva pestaña
                _buildHistorialTab(provider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // NUEVA PESTAÑA: Entregas y Devoluciones
 Widget _buildEntregasDevolucionesTab(ReporteProvider provider) {
    
    // 1. Manejo de estado de carga o error para esta pestaña
    if (provider.isLoading && provider.reporteEntregas == null) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF4FC3C3)),
      );
    }
    
    // Si no está cargando pero no hay datos, muestra error o "sin datos"
    if (provider.reporteEntregas == null || provider.historial.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.swap_horiz, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No hay datos de entregas disponibles',
              style: TextStyle(color: Colors.grey),
            ),
            if (provider.error != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Error: ${provider.error}',
                  style: const TextStyle(color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
              ),
            ]
          ],
        ),
      );
    }
    
    // 2. Datos reales del provider
    final data = provider.reporteEntregas!;
    final resumen = data.resumen;
    final proximas = data.proximas;
    // Reutilizamos el historial cargado por la pestaña 5
    final movimientos = provider.historial;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gestión de Entregas y Devoluciones',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 8),
          Text('Monitoreo del ciclo de préstamos', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          const SizedBox(height: 24),
          
          // 3. Tarjetas de métricas clave (CON DATOS REALES)
          Row(
            children: [
              Expanded(
                child: _buildMetricCard( // Usando el _buildMetricCard local de esta pestaña
                  'Entregas Pendientes',
                  resumen.entregasPendientes.toString(),
                  Icons.pending_actions,
                  Colors.orange,
                  'Préstamos aprobados por entregar',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard(
                  'Devoluciones a Tiempo',
                  '${resumen.porcentajeDevolucionesATiempo.toStringAsFixed(1)}%',
                  Icons.check_circle,
                  Colors.green,
                  'Cumplimiento óptimo',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard(
                  'Devoluciones Retrasadas',
                  resumen.devolucionesRetrasadas.toString(),
                  Icons.warning_amber,
                  Colors.red,
                  'Total de préstamos devueltos tarde',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard(
                  'Promedio Tiempo de Uso',
                  '${resumen.promedioTiempoUsoDias.toStringAsFixed(1)} días',
                  Icons.schedule,
                  Colors.blue,
                  'Promedio planificado por préstamo',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // 4. Gráfico de estado de devoluciones (CON DATOS REALES)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Columna izquierda - Estado de devoluciones
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[200]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estado de Devoluciones',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                      ),
                      const SizedBox(height: 24),
                      _buildDevolucionBar(
                        'A tiempo', 
                        resumen.porcentajeDevolucionesATiempo.toInt(), 
                        Colors.green
                      ),
                      const SizedBox(height: 16),
                      _buildDevolucionBar(
                        'Con retraso', 
                        (100 - resumen.porcentajeDevolucionesATiempo).round(), 
                        Colors.red
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(width: 24),
              
              // 5. Columna derecha - Próximas devoluciones (CON DATOS REALES)
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[200]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.event_note, size: 20, color: Color(0xFF4FC3C3)),
                          const SizedBox(width: 8),
                          const Text(
                            'Próximas Devoluciones',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildProximaDevolucion('Hoy', proximas.hoy, Colors.red),
                      _buildProximaDevolucion('Mañana', proximas.manana, Colors.orange),
                      _buildProximaDevolucion('Esta Semana', proximas.estaSemana, Colors.blue),
                      // Puedes añadir 'Próxima Semana' si lo agregas a la API
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // 6. Tabla de entregas y devoluciones recientes (CON DATOS REALES)
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[200]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.list_alt, size: 20, color: Color(0xFF2C3E50)),
                      const SizedBox(width: 8),
                      const Text(
                        'Movimientos Recientes',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                  ),
                  child: Row( // Mantenemos las columnas de la tabla
                    children: [
                      _buildTableHeader('Tipo', flex: 2),
                      _buildTableHeader('Usuario', flex: 3),
                      _buildTableHeader('Equipo', flex: 3),
                      _buildTableHeader('Fecha', flex: 2),
                      _buildTableHeader('Estado', flex: 2),
                      _buildTableHeader('Observaciones', flex: 3),
                    ],
                  ),
                ),
                const Divider(height: 1),
                
                // Construir la lista desde el provider
                if (movimientos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('No hay movimientos recientes.')),
                  )
                else
                  // Mostramos los últimos 10 movimientos del historial general
                  ...movimientos.take(10).map((item) {
                    return _buildMovimientoRow(
                      item.tipo,       // Tipo: 'Préstamo', 'Reserva'
                      item.usuario,    // Usuario
                      item.equipoOLaboratorio, // Equipo
                      item.fechaCorta, // Fecha (del modelo historial)
                      item.estado,     // Estado
                      item.tipo == 'Préstamo' ? 'Préstamo de equipo' : 'Reserva de lab', // Observación simulada
                    );
                  }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.grey[700]),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildDevolucionBar(String label, int percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Text('$percentage%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percentage / 100,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
        ),
      ],
    );
  }

  Widget _buildProximaDevolucion(String periodo, int cantidad, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(periodo, style: const TextStyle(fontSize: 14)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$cantidad',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovimientoRow(String tipo, String usuario, String equipo, String fecha, String estado, String observaciones) {
    Color estadoColor;
    switch (estado.toLowerCase()) {
      case 'completada':
      case 'a tiempo':
        estadoColor = Colors.green;
        break;
      case 'pendiente':
        estadoColor = Colors.orange;
        break;
      case 'retrasada':
        estadoColor = Colors.red;
        break;
      default:
        estadoColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(
                  tipo == 'Entrega' ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                  color: tipo == 'Entrega' ? Colors.blue : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(tipo, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Expanded(flex: 3, child: Text(usuario, style: const TextStyle(fontSize: 13))),
          Expanded(flex: 3, child: Text(equipo, style: const TextStyle(fontSize: 13))),
          Expanded(flex: 2, child: Text(fecha, style: const TextStyle(fontSize: 13))),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: estadoColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  estado,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: estadoColor,
                  ),
                ),
              ),
            ),
          ),
          Expanded(flex: 3, child: Text(observaciones, style: TextStyle(fontSize: 12, color: Colors.grey[600]))),
        ],
      ),
    );
  }

  // Métodos originales (sin cambios)
  Widget _buildActividadTab(ReporteProvider provider) {
    if (provider.actividadMensual.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay datos disponibles', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    // === INICIO DE LA CORRECCIÓN ===

    // 1. CÁLCULO CORRECTO DE MAXVALUE
    // El valor máximo es la suma MÁXIMA de (reservas + prestamos) en un mes
    final maxValue = provider.actividadMensual
        .map((e) => e.reservas + e.prestamos) // Suma de las barras apiladas
        .reduce(math.max);
    
    // Si el valor máximo es 0, usamos 1 para evitar división por cero
    final double maxForDiv = (maxValue == 0) ? 1.0 : maxValue.toDouble();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column( // Columna raíz de la pestaña
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Evolución de Reservas y Préstamos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 8),
          Text('Últimos ${provider.actividadMensual.length} meses', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          const SizedBox(height: 24),
          
          // 2. EXPANDED + LAYOUTBUILDER
          // El gráfico ocupa el espacio restante
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // 3. Altura de BARRAS = altura total - espacio para label
                // Damos 30px de espacio para el label 'Oct', 'Nov'
                final double chartHeight = (constraints.maxHeight - 30) > 0 ? (constraints.maxHeight - 30) : 0;
                
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: provider.actividadMensual.map((data) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // 4. BARRAS APILADAS
                            // Usamos un 'Expanded' para que las barras llenen el 'chartHeight'
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Tooltip(
                                    message: 'Reservas: ${data.reservas}',
                                    child: Container(
                                      // 5. Altura proporcional al TOTAL
                                      height: (data.reservas / maxForDiv) * chartHeight,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF4FC3C3),
                                        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                                      ),
                                    ),
                                  ),
                                  // Solo mostrar espacio si ambas barras tienen valor
                                  if (data.reservas > 0 && data.prestamos > 0)
                                    const SizedBox(height: 4),
                                    
                                  Tooltip(
                                    message: 'Préstamos: ${data.prestamos}',
                                    child: Container(
                                      // 6. Altura proporcional al TOTAL
                                      height: (data.prestamos / maxForDiv) * chartHeight,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2C3E50),
                                        // Redondear solo si la barra de arriba es 0
                                        borderRadius: data.reservas == 0
                                            ? const BorderRadius.vertical(top: Radius.circular(4))
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            // 7. LABEL (fuera del Expanded)
                            Container(
                              height: 30, // Altura fija para el label
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                data.mes, 
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }
            ),
          ),
          
          // 8. LEYENDA (fuera del Expanded)
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Reservas', const Color(0xFF4FC3C3)),
              const SizedBox(width: 24),
              _buildLegendItem('Préstamos', const Color(0xFF2C3E50)),
            ],
          ),
          // === FIN DE LA CORRECCIÓN ===
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _buildDistribucionTab(ReporteProvider provider) {
    if (provider.distribucionProgramas.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay datos disponibles', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Uso por Programa Académico',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 8),
          Text('Total de solicitudes realizadas', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          const SizedBox(height: 32),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Center(
                    child: SizedBox(
                      width: 250,
                      height: 250,
                      child: CustomPaint(
                        painter: PieChartPainter(provider.distribucionProgramas),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: provider.distribucionProgramas.map((data) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: _getColorForProgram(data.nombrePrograma),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                data.nombrePrograma,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                              ),
                            ),
                            Text(
                              '${data.cantidad}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${data.porcentaje.toStringAsFixed(1)}%)',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquiposTab(ReporteProvider provider) {
    if (provider.equiposMasUsados.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.devices_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay datos disponibles', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    final maxHoras = provider.equiposMasUsados.first.horasUso;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Equipos Más Utilizados',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 8),
          Text('Total de horas de uso acumuladas', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: provider.equiposMasUsados.length,
              itemBuilder: (context, index) {
                final equipo = provider.equiposMasUsados[index];
                final percentage = maxHoras > 0 ? (equipo.horasUso / maxHoras) * 100 : 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${index + 1}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4FC3C3)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(equipo.nombreEquipo, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                          ),
                          Text(
                            '${equipo.horasUso} hrs',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.grey[200],
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4FC3C3)),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorialTab(ReporteProvider provider) {
    if (provider.historial.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay datos disponibles', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                'Historial de Actividad',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    ),
                    child: Row(
                      children: [
                        _buildTableHeader('Fecha', flex: 2),
                        _buildTableHeader('Tipo', flex: 2),
                        _buildTableHeader('Usuario', flex: 3),
                        _buildTableHeader('Equipo/Laboratorio', flex: 4),
                        _buildTableHeader('Estado', flex: 2),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: provider.historial.length,
                      itemBuilder: (context, index) {
                        final item = provider.historial[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                          ),
                          child: Row(
                            children: [
                              Expanded(flex: 2, child: Text(item.fechaFormateada, style: const TextStyle(fontSize: 13))),
                              Expanded(flex: 2, child: Text(item.tipo, style: const TextStyle(fontSize: 13))),
                              Expanded(flex: 3, child: Text(item.usuario, style: const TextStyle(fontSize: 13))),
                              Expanded(flex: 4, child: Text(item.equipoOLaboratorio, style: const TextStyle(fontSize: 13))),
                              Expanded(
                                flex: 2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getEstadoColor(item.estado).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Center(
                                    child: Text(
                                      item.estado,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _getEstadoColor(item.estado),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String title, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'aprobada':
      case 'completada':
      case 'finalizada':
      case 'devuelto':
        return Colors.green;
      case 'en uso':
        return Colors.blue;
      case 'retrasado':
      case 'pendiente':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Color _getColorForProgram(String programa) {
    final colors = [
      const Color(0xFF4FC3C3),
      const Color(0xFF2C3E50),
      Colors.blue,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
    ];
    return colors[programa.hashCode.abs() % colors.length];
  }

  void _showExportDialog(BuildContext context, ReporteProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        String formato = 'pdf';
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Row(
                children: [
                  Icon(Icons.download, color: Color(0xFF4FC3C3)),
                  SizedBox(width: 12),
                  Text('Exportar Reporte'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Selecciona el formato de exportación:'),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButton<String>(
                      value: formato,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: [
                        DropdownMenuItem(
                          value: 'pdf',
                          child: Row(
                            children: [
                              Icon(Icons.picture_as_pdf, color: Colors.red[700], size: 20),
                              const SizedBox(width: 12),
                              const Text('PDF'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'excel',
                          child: Row(
                            children: [
                              Icon(Icons.table_chart, color: Colors.green[700], size: 20),
                              const SizedBox(width: 12),
                              const Text('Excel'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'csv',
                          child: Row(
                            children: [
                              Icon(Icons.grid_on, color: Colors.blue[700], size: 20),
                              const SizedBox(width: 12),
                              const Text('CSV'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() => formato = value!),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4FC3C3).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: Color(0xFF4FC3C3)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'El reporte incluirá todos los datos filtrados',
                            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 16),
                              Text('Generando reporte...'),
                            ],
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }

                    try {
                      final url = await provider.exportarReporte(formato);
                      
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).clearSnackBars();
                        
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            title: const Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green),
                                SizedBox(width: 12),
                                Text('Reporte Generado'),
                              ],
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Tu reporte en formato ${formato.toUpperCase()} está listo.'),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.link, size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          url,
                                          style: const TextStyle(fontSize: 12),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cerrar'),
                              ),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await _abrirURL(url, context);
                                },
                                icon: const Icon(Icons.open_in_browser, size: 18),
                                label: const Text('Abrir'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4FC3C3),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error al exportar: $e'),
                            backgroundColor: Colors.red,
                            duration: const Duration(seconds: 5),
                            action: SnackBarAction(
                              label: 'Reintentar',
                              textColor: Colors.white,
                              onPressed: () => _showExportDialog(context, provider),
                            ),
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Exportar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4FC3C3),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _abrirURL(String url, BuildContext context) async {
    try {
      debugPrint('🔗 Intentando abrir URL: $url');
      
      final uri = Uri.parse(url);
      
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        debugPrint('✅ URL abierta exitosamente');
      } else {
        throw Exception('No se puede abrir la URL');
      }
    } catch (e) {
      debugPrint('❌ Error al abrir URL: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al abrir el archivo: $e'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Copiar URL',
              textColor: Colors.white,
              onPressed: () {
                debugPrint('URL: $url');
              },
            ),
          ),
        );
      }
    }
  }
}

class PieChartPainter extends CustomPainter {
  final List<DistribucionPrograma> data;

  PieChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final total = data.fold(0, (sum, item) => sum + item.cantidad);
    if (total == 0) return;

    double startRadian = -math.pi / 2;
    final paint = Paint()..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final colors = [
      const Color(0xFF4FC3C3),
      const Color(0xFF2C3E50),
      Colors.blue,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
    ];

    for (var i = 0; i < data.length; i++) {
      final item = data[i];
      final sweepRadian = (item.cantidad / total) * 2 * math.pi;
      
      paint.color = colors[i % colors.length];
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startRadian,
        sweepRadian,
        true,
        paint,
      );
      
      startRadian += sweepRadian;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}