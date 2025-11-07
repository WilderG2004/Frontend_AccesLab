import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const AccesLabApp());
}

class AccesLabApp extends StatelessWidget {
  const AccesLabApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reportes - AccesLab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2C3E50),
        fontFamily: 'Roboto',
      ),
      home: const ReportesPage(),
    );
  }
}

class ReportesPage extends StatefulWidget {
  const ReportesPage({Key? key}) : super(key: key);

  @override
  State<ReportesPage> createState() => _ReportesPageState();
}

class _ReportesPageState extends State<ReportesPage> with SingleTickerProviderStateMixin {
  // Simular rol del usuario (vendría de tu API Django)
  final String userRole = "Administrador"; // Cambiar a "Técnico", "Estudiante"
  
  late TabController _tabController;
  
  String _tipoReporte = "Usuarios activos";
  String _filterPrograma = "Todos";
  String _filterEstado = "Todos";
  DateTime _fechaDesde = DateTime.now().subtract(const Duration(days: 30));
  DateTime _fechaHasta = DateTime.now();
  
  // Datos simulados para KPIs (vendrían de tu API Django)
  final Map<String, dynamic> _kpis = {
    'usuarios_activos': 125,
    'prestamos_activos': 48,
    'reservas_semana': 32,
    'equipos_fuera_servicio': 5,
  };

  // Datos para gráficos (simulados)
  final List<Map<String, dynamic>> _actividadMensual = [
    {'mes': 'Ene', 'reservas': 45, 'prestamos': 32},
    {'mes': 'Feb', 'reservas': 52, 'prestamos': 38},
    {'mes': 'Mar', 'reservas': 48, 'prestamos': 41},
    {'mes': 'Abr', 'reservas': 61, 'prestamos': 45},
    {'mes': 'May', 'reservas': 58, 'prestamos': 50},
    {'mes': 'Jun', 'reservas': 67, 'prestamos': 48},
  ];

  final List<Map<String, dynamic>> _distribucionProgramas = [
    {'programa': 'Ing. Sistemas', 'cantidad': 45, 'color': const Color(0xFF4FC3C3)},
    {'programa': 'Ing. Química', 'cantidad': 32, 'color': const Color(0xFF2C3E50)},
    {'programa': 'Biología', 'cantidad': 28, 'color': Colors.blue},
    {'programa': 'Física', 'cantidad': 20, 'color': Colors.purple},
  ];

  final List<Map<String, dynamic>> _equiposMasUsados = [
    {'equipo': 'Microscopio óptico', 'horas': 245},
    {'equipo': 'Computador Dell i7', 'horas': 189},
    {'equipo': 'Balanza analítica', 'horas': 156},
    {'equipo': 'Multímetro digital', 'horas': 134},
    {'equipo': 'Bureta graduada', 'horas': 98},
  ];

  final List<Map<String, dynamic>> _historial = [
    {
      'fecha': '2025-10-28 09:30',
      'tipo': 'Reserva',
      'usuario': 'Kate Mendoza',
      'equipo': 'Laboratorio de Química 301',
      'estado': 'Aprobada',
    },
    {
      'fecha': '2025-10-27 14:15',
      'tipo': 'Préstamo',
      'usuario': 'Carlos Rodríguez',
      'equipo': 'Microscopio óptico',
      'estado': 'En uso',
    },
    {
      'fecha': '2025-10-27 11:20',
      'tipo': 'Devolución',
      'usuario': 'María García',
      'equipo': 'Balanza analítica',
      'estado': 'Completada',
    },
    {
      'fecha': '2025-10-26 16:45',
      'tipo': 'Reserva',
      'usuario': 'Pedro Ramírez',
      'equipo': 'Laboratorio de Física 205',
      'estado': 'Finalizada',
    },
    {
      'fecha': '2025-10-26 10:30',
      'tipo': 'Préstamo',
      'usuario': 'Ana Jiménez',
      'equipo': 'Pipeta automática',
      'estado': 'Devuelto',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ENCABEZADO
            _buildHeader(),
            const SizedBox(height: 24),
            
            // BARRA DE FILTROS
            _buildFilters(),
            const SizedBox(height: 24),
            
            // KPIs
            _buildKPIs(),
            const SizedBox(height: 24),
            
            // TABS Y CONTENIDO
            Expanded(
              child: Container(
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
                    // Tabs
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.grey[200]!),
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        labelColor: const Color(0xFF4FC3C3),
                        unselectedLabelColor: Colors.grey[600],
                        indicatorColor: const Color(0xFF4FC3C3),
                        tabs: const [
                          Tab(
                            icon: Icon(Icons.trending_up),
                            text: 'Actividad General',
                          ),
                          Tab(
                            icon: Icon(Icons.pie_chart),
                            text: 'Por Programas',
                          ),
                          Tab(
                            icon: Icon(Icons.bar_chart),
                            text: 'Equipos',
                          ),
                          Tab(
                            icon: Icon(Icons.history),
                            text: 'Historial',
                          ),
                        ],
                      ),
                    ),
                    
                    // Content
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildActividadTab(),
                          _buildDistribucionTab(),
                          _buildEquiposTab(),
                          _buildHistorialTab(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        
        // Botón exportar
        ElevatedButton.icon(
          onPressed: () => _showExportDialog(context),
          icon: const Icon(Icons.download, size: 20),
          label: const Text('Exportar Reporte'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4FC3C3),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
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
                  setState(() {
                    _tipoReporte = "Usuarios activos";
                    _filterPrograma = "Todos";
                    _filterEstado = "Todos";
                    _fechaDesde = DateTime.now().subtract(const Duration(days: 30));
                    _fechaHasta = DateTime.now();
                  });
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
              // Rango de fechas
              _buildDateFilter('Desde', _fechaDesde, (date) {
                setState(() => _fechaDesde = date);
              }),
              
              _buildDateFilter('Hasta', _fechaHasta, (date) {
                setState(() => _fechaHasta = date);
              }),
              
              // Tipo de reporte
              _buildDropdownFilter(
                'Tipo de reporte',
                _tipoReporte,
                [
                  'Usuarios activos',
                  'Reservas realizadas',
                  'Préstamos devueltos',
                  'Equipos más usados',
                  'Historial general'
                ],
                (value) => setState(() => _tipoReporte = value!),
              ),
              
              // Programa
              _buildDropdownFilter(
                'Programa / Facultad',
                _filterPrograma,
                ['Todos', 'Ing. Sistemas', 'Ing. Química', 'Biología', 'Física'],
                (value) => setState(() => _filterPrograma = value!),
              ),
              
              // Estado
              _buildDropdownFilter(
                'Estado',
                _filterEstado,
                ['Todos', 'Activo', 'Devuelto', 'Retrasado'],
                (value) => setState(() => _filterEstado = value!),
              ),
              
              // Botón aplicar
              SizedBox(
                width: 150,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Aplicar filtros y recargar datos
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Filtros aplicados')),
                    );
                  },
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

  Widget _buildDropdownFilter(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return SizedBox(
      width: 200,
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              underline: const SizedBox(),
              items: items.map((item) {
                return DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 13)));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKPIs() {
    return Row(
      children: [
        _buildKPICard(
          'Usuarios Activos',
          _kpis['usuarios_activos'].toString(),
          Icons.people,
          Colors.green,
          '+12% vs mes anterior',
        ),
        const SizedBox(width: 16),
        _buildKPICard(
          'Préstamos Activos',
          _kpis['prestamos_activos'].toString(),
          Icons.loop,
          Colors.blue,
          '8 por devolver',
        ),
        const SizedBox(width: 16),
        _buildKPICard(
          'Reservas esta Semana',
          _kpis['reservas_semana'].toString(),
          Icons.event,
          Colors.orange,
          '+5 vs semana pasada',
        ),
        const SizedBox(width: 16),
        _buildKPICard(
          'Equipos Fuera de Servicio',
          _kpis['equipos_fuera_servicio'].toString(),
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
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TAB 1: Actividad General
  Widget _buildActividadTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Evolución de Reservas y Préstamos',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Últimos 6 meses',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          
          // Gráfico de líneas (simulado con barras)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _actividadMensual.map((data) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Reservas (azul)
                        Tooltip(
                          message: 'Reservas: ${data['reservas']}',
                          child: Container(
                            height: (data['reservas'] as int) * 2.0,
                            decoration: BoxDecoration(
                              color: const Color(0xFF4FC3C3),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Préstamos (gris)
                        Tooltip(
                          message: 'Préstamos: ${data['prestamos']}',
                          child: Container(
                            height: (data['prestamos'] as int) * 2.0,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C3E50),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data['mes'],
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
          
          // Leyenda
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Reservas', const Color(0xFF4FC3C3)),
              const SizedBox(width: 24),
              _buildLegendItem('Préstamos', const Color(0xFF2C3E50)),
            ],
          ),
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
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 13),
        ),
      ],
    );
  }

  // TAB 2: Distribución por Programas
  Widget _buildDistribucionTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Uso por Programa Académico',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Total de reservas realizadas',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          const SizedBox(height: 32),
          
          Expanded(
            child: Row(
              children: [
                // Gráfico de pastel (simulado)
                Expanded(
                  flex: 2,
                  child: Center(
                    child: SizedBox(
                      width: 250,
                      height: 250,
                      child: CustomPaint(
                        painter: PieChartPainter(_distribucionProgramas),
                      ),
                    ),
                  ),
                ),
                
                // Lista con datos
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _distribucionProgramas.map((data) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: data['color'],
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                data['programa'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '${data['cantidad']}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${((data['cantidad'] / 125) * 100).toStringAsFixed(1)}%)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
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

  // TAB 3: Equipos más usados
  Widget _buildEquiposTab() {
    final maxHoras = _equiposMasUsados.first['horas'];
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Equipos Más Utilizados',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Total de horas de uso acumuladas',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          
          Expanded(
            child: ListView.builder(
              itemCount: _equiposMasUsados.length,
              itemBuilder: (context, index) {
                final equipo = _equiposMasUsados[index];
                final percentage = (equipo['horas'] / maxHoras) * 100;
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${index + 1}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4FC3C3),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              equipo['equipo'],
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            '${equipo['horas']} hrs',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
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

  // TAB 4: Historial
  Widget _buildHistorialTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Historial de Actividad',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {},
                tooltip: 'Buscar',
              ),
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: () {},
                tooltip: 'Filtrar',
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Tabla de historial
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  // Header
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
                  
                  // Rows
                  Expanded(
                    child: ListView.builder(
                      itemCount: _historial.length,
                                            itemBuilder: (context, index) {
                        final item = _historial[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.grey[200]!),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(flex: 2, child: Text(item['fecha'], style: const TextStyle(fontSize: 13))),
                              Expanded(flex: 2, child: Text(item['tipo'], style: const TextStyle(fontSize: 13))),
                              Expanded(flex: 3, child: Text(item['usuario'], style: const TextStyle(fontSize: 13))),
                              Expanded(flex: 4, child: Text(item['equipo'], style: const TextStyle(fontSize: 13))),
                              Expanded(
                                flex: 2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getEstadoColor(item['estado']).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Center(
                                    child: Text(
                                      item['estado'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _getEstadoColor(item['estado']),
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

  // Header helper
  Widget _buildTableHeader(String title, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2C3E50),
        ),
      ),
    );
  }

  // Estado color helper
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
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Diálogo para exportar reportes
  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        String formato = 'PDF';
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Exportar Reporte'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Selecciona el formato de exportación:'),
                  const SizedBox(height: 16),
                  DropdownButton<String>(
                    value: formato,
                    isExpanded: true,
                    items: ['PDF', 'Excel', 'CSV']
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (value) => setState(() => formato = value!),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Reporte exportado como $formato')),
                );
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
  }
}

// Painter para el gráfico de pastel
class PieChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  PieChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    double total = data.fold(0, (sum, item) => sum + item['cantidad']);
    double startRadian = -math.pi / 2;
    final paint = Paint()..style = PaintingStyle.fill;

    for (var item in data) {
      final sweepRadian = (item['cantidad'] / total) * 2 * math.pi;
      paint.color = item['color'];
      canvas.drawArc(
        Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: size.width / 2),
        startRadian,
        sweepRadian,
        true,
        paint,
      );
      startRadian += sweepRadian;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
