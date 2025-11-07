
import 'package:flutter/material.dart';

void main() {
  runApp(const AccesLabApp());
}

class AccesLabApp extends StatelessWidget {
  const AccesLabApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reservas - AccesLab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2C3E50),
        fontFamily: 'Roboto',
      ),
      home: const ReservasPage(),
    );
  }
}

class ReservasPage extends StatefulWidget {
  const ReservasPage({Key? key}) : super(key: key);

  @override
  State<ReservasPage> createState() => _ReservasPageState();
}

class _ReservasPageState extends State<ReservasPage> {
  // Simular rol del usuario (vendría de tu API Django)
  final String userRole = "Estudiante"; // Cambiar a "Profesor" o "Administrador"
  
  bool _isCalendarView = false;
  String _filterEstado = "Todas";
  String _searchQuery = "";
  
  // Datos simulados (vendrían de tu API Django)
  final List<Map<String, dynamic>> _reservas = [
    {
      'id': 1,
      'fecha': '2025-10-26',
      'hora_inicio': '14:00',
      'hora_fin': '16:00',
      'laboratorio': 'Laboratorio de Química 301',
      'solicitante': 'Kate Mendoza',
      'participantes': ['Kate Mendoza', 'Juan Pérez', 'María García'],
      'tipo_usuario': 'Estudiante',
      'estado': 'Aprobada',
      'observaciones': 'Práctica de titulación ácido-base',
      'equipos': ['Buretas (3)', 'Pipetas (5)', 'Vaso precipitado (6)'],
    },
    {
      'id': 2,
      'fecha': '2025-10-28',
      'hora_inicio': '10:00',
      'hora_fin': '12:00',
      'laboratorio': 'Laboratorio de Física 205',
      'solicitante': 'Carlos Rodríguez',
      'participantes': ['Carlos Rodríguez'],
      'tipo_usuario': 'Profesor',
      'estado': 'Pendiente',
      'observaciones': 'Experimento de péndulo simple',
      'equipos': ['Cronómetros (2)', 'Soporte universal', 'Péndulo'],
    },
    {
      'id': 3,
      'fecha': '2025-10-27',
      'hora_inicio': '08:00',
      'hora_fin': '10:00',
      'laboratorio': 'Laboratorio de Biología 101',
      'solicitante': 'Ana López',
      'participantes': ['Ana López', 'Pedro Martínez'],
      'tipo_usuario': 'Estudiante',
      'estado': 'Rechazada',
      'observaciones': 'Observación de células',
      'equipos': ['Microscopios (2)', 'Portaobjetos'],
    },
    {
      'id': 4,
      'fecha': '2025-10-29',
      'hora_inicio': '15:00',
      'hora_fin': '17:00',
      'laboratorio': 'Laboratorio de Informática 402',
      'solicitante': 'Luis Gómez',
      'participantes': ['Luis Gómez', 'Sandra Torres', 'Miguel Ángel'],
      'tipo_usuario': 'Estudiante',
      'estado': 'Cancelada',
      'observaciones': 'Desarrollo de software',
      'equipos': [],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ENCABEZADO
            _buildHeader(),
            const SizedBox(height: 24),
            
            // BARRA DE HERRAMIENTAS
            _buildToolbar(),
            const SizedBox(height: 24),
            
            // CONTENIDO (Tabla o Calendario)
            Expanded(
              child: _isCalendarView ? _buildCalendarView() : _buildTableView(),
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
            Icons.book_online,
            color: Color(0xFF4FC3C3),
            size: 32,
          ),
        ),
        const SizedBox(width: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reservas',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            Text(
              'Gestión de reservas de laboratorios',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        const Spacer(),
        
        // Botón crear reserva (según permisos)
        if (userRole != "Técnico")
          ElevatedButton.icon(
            onPressed: () => _showCreateReservaDialog(context),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Nueva Reserva'),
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

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          // Buscador
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por laboratorio, solicitante...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          const SizedBox(width: 16),
          
          // Filtro por estado
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: DropdownButton<String>(
              value: _filterEstado,
              underline: const SizedBox(),
              icon: const Icon(Icons.filter_list),
              items: [
                'Todas',
                'Pendiente',
                'Aprobada',
                'Rechazada',
                'Cancelada',
                'Finalizada'
              ].map((estado) {
                return DropdownMenuItem(
                  value: estado,
                  child: Text(estado),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _filterEstado = value!;
                });
              },
            ),
          ),
          const SizedBox(width: 16),
          
          // Toggle vista tabla/calendario
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _buildViewToggle(Icons.table_rows, !_isCalendarView, false),
                _buildViewToggle(Icons.calendar_month, _isCalendarView, true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggle(IconData icon, bool isActive, bool isCalendar) {
    return InkWell(
      onTap: () {
        setState(() {
          _isCalendarView = isCalendar;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4FC3C3) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.white : Colors.grey[600],
          size: 20,
        ),
      ),
    );
  }

  Widget _buildTableView() {
    final filteredReservas = _reservas.where((reserva) {
      final matchesEstado = _filterEstado == "Todas" || reserva['estado'] == _filterEstado;
      final matchesSearch = _searchQuery.isEmpty ||
          reserva['laboratorio'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          reserva['solicitante'].toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesEstado && matchesSearch;
    }).toList();

    return Container(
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
        children: [
          // Encabezado de tabla
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                _buildTableHeader('Fecha', flex: 2),
                _buildTableHeader('Hora', flex: 2),
                _buildTableHeader('Laboratorio', flex: 3),
                _buildTableHeader('Solicitante', flex: 3),
                _buildTableHeader('Participantes', flex: 2),
                _buildTableHeader('Estado', flex: 2),
                _buildTableHeader('Acciones', flex: 2),
              ],
            ),
          ),
          const Divider(height: 1),
          
          // Filas de datos
          Expanded(
            child: filteredReservas.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No se encontraron reservas',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredReservas.length,
                    itemBuilder: (context, index) {
                      return _buildTableRow(filteredReservas[index]);
                    },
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
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2C3E50),
        ),
      ),
    );
  }

  Widget _buildTableRow(Map<String, dynamic> reserva) {
    return InkWell(
      onTap: () => _showReservaDetails(context, reserva),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey[200]!),
          ),
        ),
        child: Row(
          children: [
            // Fecha
            Expanded(
              flex: 2,
              child: Text(
                _formatDate(reserva['fecha']),
                style: const TextStyle(fontSize: 14),
              ),
            ),
            // Hora
            Expanded(
              flex: 2,
              child: Text(
                '${reserva['hora_inicio']} - ${reserva['hora_fin']}',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            // Laboratorio
            Expanded(
              flex: 3,
              child: Text(
                reserva['laboratorio'],
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Solicitante
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reserva['solicitante'],
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    reserva['tipo_usuario'],
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Participantes
            Expanded(
              flex: 2,
              child: Text(
                '${(reserva['participantes'] as List).length} persona(s)',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            // Estado
            Expanded(
              flex: 2,
              child: _buildEstadoChip(reserva['estado']),
            ),
            // Acciones
            Expanded(
              flex: 2,
              child: _buildActionButtons(reserva),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoChip(String estado) {
    Color color;
    switch (estado) {
      case 'Aprobada':
        color = Colors.green;
        break;
      case 'Pendiente':
        color = Colors.orange;
        break;
      case 'Rechazada':
        color = Colors.red;
        break;
      case 'Cancelada':
        color = Colors.grey;
        break;
      case 'Finalizada':
        color = Colors.blue;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        estado,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> reserva) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Ver detalles
        IconButton(
          icon: const Icon(Icons.visibility_outlined, size: 20),
          color: const Color(0xFF4FC3C3),
          tooltip: 'Ver detalles',
          onPressed: () => _showReservaDetails(context, reserva),
        ),
        
        // Más opciones según rol
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, size: 20),
          tooltip: 'Más opciones',
          onSelected: (value) => _handleAction(value, reserva),
          itemBuilder: (context) {
            List<PopupMenuEntry<String>> items = [];
            
            // Opciones según rol y estado
            if (userRole == "Administrador") {
              items.addAll([
                const PopupMenuItem(value: 'editar', child: Text('Editar')),
                if (reserva['estado'] == 'Pendiente')
                  const PopupMenuItem(value: 'aprobar', child: Text('Aprobar')),
                if (reserva['estado'] == 'Pendiente')
                  const PopupMenuItem(value: 'rechazar', child: Text('Rechazar')),
                if (reserva['estado'] == 'Aprobada')
                  const PopupMenuItem(value: 'entrega', child: Text('Marcar entrega')),
                const PopupMenuItem(
                  value: 'cancelar',
                  child: Text('Cancelar', style: TextStyle(color: Colors.red)),
                ),
              ]);
            } else if (userRole == "Profesor") {
              items.addAll([
                if (reserva['estado'] == 'Pendiente')
                  const PopupMenuItem(value: 'aprobar', child: Text('Aprobar')),
                if (reserva['estado'] == 'Pendiente')
                  const PopupMenuItem(value: 'rechazar', child: Text('Rechazar')),
                if (reserva['solicitante'] == 'Usuario actual')
                  const PopupMenuItem(value: 'editar', child: Text('Editar')),
                if (reserva['estado'] != 'Finalizada')
                  const PopupMenuItem(value: 'cancelar', child: Text('Cancelar')),
              ]);
            } else {
              // Estudiante
              if (reserva['estado'] == 'Pendiente') {
                items.add(
                  const PopupMenuItem(value: 'cancelar', child: Text('Cancelar')),
                );
              }
            }
            
            return items;
          },
        ),
      ],
    );
  }

  Widget _buildCalendarView() {
    return Container(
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
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Navegación de mes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {},
              ),
              const Text(
                'Octubre 2025',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Vista simplificada del calendario
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 35,
              itemBuilder: (context, index) {
                final day = index + 1;
                final hasReserva = [26, 27, 28, 29].contains(day);
                
                return Container(
                  decoration: BoxDecoration(
                    color: hasReserva
                        ? const Color(0xFF4FC3C3).withOpacity(0.1)
                        : Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: hasReserva
                          ? const Color(0xFF4FC3C3)
                          : Colors.grey[200]!,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          day.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: hasReserva
                                ? const Color(0xFF2C3E50)
                                : Colors.grey[600],
                          ),
                        ),
                        if (hasReserva)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4FC3C3),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 16),
          Text(
            'Vista de calendario - Click en un día con reservas para ver detalles',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // DIÁLOGO: Detalles de reserva
  void _showReservaDetails(BuildContext context, Map<String, dynamic> reserva) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 600,
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4FC3C3).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.book_online,
                      color: Color(0xFF4FC3C3),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detalles de la Reserva',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        Text(
                          'ID: ${reserva['id']}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),
              
              // Información de la reserva
              _buildDetailRow('Laboratorio', reserva['laboratorio'], Icons.domain),
              _buildDetailRow('Fecha', _formatDate(reserva['fecha']), Icons.calendar_today),
              _buildDetailRow('Hora', '${reserva['hora_inicio']} - ${reserva['hora_fin']}', Icons.access_time),
              _buildDetailRow('Solicitante', reserva['solicitante'], Icons.person),
              _buildDetailRow('Tipo de usuario', reserva['tipo_usuario'], Icons.badge),
              
              const SizedBox(height: 16),
              const Text(
                'Participantes:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (reserva['participantes'] as List).map((participante) {
                  return Chip(
                    label: Text(participante),
                    avatar: const CircleAvatar(
                      backgroundColor: Color(0xFF4FC3C3),
                      child: Icon(Icons.person, size: 16, color: Colors.white),
                    ),
                  );
                }).toList(),
              ),
              
              if ((reserva['equipos'] as List).isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Equipos/Objetos:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 8),
                ...( reserva['equipos'] as List).map((equipo) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, size: 16, color: Color(0xFF4FC3C3)),
                        const SizedBox(width: 8),
                        Text(equipo),
                      ],
                    ),
                  );
                }).toList(),
              ],
              
              const SizedBox(height: 16),
              _buildDetailRow('Observaciones', reserva['observaciones'], Icons.note),
              
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Estado: ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  _buildEstadoChip(reserva['estado']),
                ],
              ),
              
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              
              // Botones de acción
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                  if (userRole == "Administrador" && reserva['estado'] == 'Pendiente') ...[
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _handleAction('aprobar', reserva);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Aprobar'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF4FC3C3)),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  // DIÁLOGO: Crear nueva reserva
  void _showCreateReservaDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CreateReservaDialog(),
    );
  }

  // Manejar acciones
  void _handleAction(String action, Map<String, dynamic> reserva) {
    String message = '';
    switch (action) {
      case 'aprobar':
        message = 'Reserva aprobada';
        break;
      case 'rechazar':
        message = 'Reserva rechazada';
        break;
      case 'cancelar':
        message = 'Reserva cancelada';
        break;
      case 'editar':
        message = 'Editar reserva';
        break;
      case 'entrega':
        message = 'Entrega registrada';
        break;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    
    // TODO: Implementar llamada a API Django
  }

  String _formatDate(String date) {
    final parts = date.split('-');
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}

// DIÁLOGO: Crear reserva (wizard paso a paso)
class CreateReservaDialog extends StatefulWidget {
  const CreateReservaDialog({Key? key}) : super(key: key);

  @override
  State<CreateReservaDialog> createState() => _CreateReservaDialogState();
}

class _CreateReservaDialogState extends State<CreateReservaDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _laboratorioController = TextEditingController();
  final TextEditingController _fechaController = TextEditingController();
  final TextEditingController _horaInicioController = TextEditingController();
  final TextEditingController _horaFinController = TextEditingController();
  final TextEditingController _observacionesController = TextEditingController();
  List<String> _participantes = [];

  @override
  void dispose() {
    _laboratorioController.dispose();
    _fechaController.dispose();
    _horaInicioController.dispose();
    _horaFinController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nueva Reserva',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 24),

              // Laboratorio
              TextFormField(
                controller: _laboratorioController,
                decoration: const InputDecoration(
                  labelText: 'Laboratorio',
                  prefixIcon: Icon(Icons.domain, color: Color(0xFF4FC3C3)),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? 'Ingrese el laboratorio' : null,
              ),
              const SizedBox(height: 16),

              // Fecha
              TextFormField(
                controller: _fechaController,
                decoration: const InputDecoration(
                  labelText: 'Fecha (AAAA-MM-DD)',
                  prefixIcon: Icon(Icons.calendar_today, color: Color(0xFF4FC3C3)),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? 'Ingrese la fecha' : null,
              ),
              const SizedBox(height: 16),

              // Hora inicio
              TextFormField(
                controller: _horaInicioController,
                decoration: const InputDecoration(
                  labelText: 'Hora inicio (HH:MM)',
                  prefixIcon: Icon(Icons.access_time, color: Color(0xFF4FC3C3)),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? 'Ingrese la hora de inicio' : null,
              ),
              const SizedBox(height: 16),

              // Hora fin
              TextFormField(
                controller: _horaFinController,
                decoration: const InputDecoration(
                  labelText: 'Hora fin (HH:MM)',
                  prefixIcon: Icon(Icons.access_time, color: Color(0xFF4FC3C3)),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? 'Ingrese la hora de fin' : null,
              ),
              const SizedBox(height: 16),

              // Observaciones
              TextFormField(
                controller: _observacionesController,
                decoration: const InputDecoration(
                  labelText: 'Observaciones',
                  prefixIcon: Icon(Icons.note, color: Color(0xFF4FC3C3)),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Participantes
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Agregar participante (nombre)',
                  prefixIcon: Icon(Icons.person_add, color: Color(0xFF4FC3C3)),
                  border: OutlineInputBorder(),
                ),
                onFieldSubmitted: (value) {
                  if (value.isNotEmpty) {
                    setState(() {
                      _participantes.add(value);
                    });
                  }
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _participantes.map((p) {
                  return Chip(
                    label: Text(p),
                    onDeleted: () {
                      setState(() {
                        _participantes.remove(p);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Botones
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _saveReserva,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4FC3C3),
                    ),
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveReserva() {
    if (_formKey.currentState!.validate()) {
      // Aquí podrías enviar los datos a la API Django
      final nuevaReserva = {
        'id': DateTime.now().millisecondsSinceEpoch,
        'fecha': _fechaController.text,
        'hora_inicio': _horaInicioController.text,
        'hora_fin': _horaFinController.text,
        'laboratorio': _laboratorioController.text,
        'solicitante': 'Usuario actual',
        'participantes': _participantes,
        'tipo_usuario': 'Estudiante',
        'estado': 'Pendiente',
        'observaciones': _observacionesController.text,
        'equipos': [],
      };

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reserva creada (demo)')),
      );

      // TODO: agregar la reserva a la lista principal o hacer fetch de la API
    }
  }
}
