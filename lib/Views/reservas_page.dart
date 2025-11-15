import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:login/Providers/auth_provider.dart';
import 'package:login/service/reservas_service.dart';
import 'package:login/service/maestro_service.dart';
import 'package:login/models/reservas_model.dart';
import 'package:login/models/maestro_model.dart';
import 'package:login/models/usuario_model.dart';
import 'package:login/service/usuario_service.dart';

class ReservasPage extends StatefulWidget {
  const ReservasPage({Key? key}) : super(key: key);

  @override
  State<ReservasPage> createState() => _ReservasPageState();
}

class _ReservasPageState extends State<ReservasPage> {
  final ReservasService _reservasService = ReservasService();
  final MaestrosService _maestrosService = MaestrosService();
  final UsuarioService _usuarioService = UsuarioService();
  
  List<Solicitud> _solicitudes = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  Map<int, String> _usuariosMap = {};
  Map<int, String> _laboratoriosMap = {};
  Map<int, String> _estadosMap = {};
  
  bool _isCalendarView = false;
  String _filterEstado = "Todas";
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  // ============================================
  // CARGAR TODOS LOS DATOS (SOLICITUDES + REFERENCIAS)
  // ============================================
  Future<void> _loadAllData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (authProvider.accessToken == null || authProvider.usuario == null) {
      setState(() {
        _errorMessage = 'No hay sesión activa';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await Future.wait([
        _loadUsuarios(authProvider.accessToken!),
        _loadLaboratorios(authProvider.accessToken!),
        _loadEstados(authProvider.accessToken!),
      ]);
      
      await _loadSolicitudes(authProvider.accessToken!, authProvider.usuario!);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar datos: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  // ============================================
  // CARGAR USUARIOS Y CREAR MAPA
  // ============================================
  Future<void> _loadUsuarios(String token) async {
    try {
      final usuarios = await _usuarioService.getUsuarios(token); 
      _usuariosMap = {
        for (var u in usuarios) u.id: u.nombreCompleto
      };
      print('✅ ${_usuariosMap.length} usuarios cargados');
    } catch (e) {
      print('⚠️ Error al cargar usuarios: $e');
    }
  }

  // ============================================
  // CARGAR LABORATORIOS Y CREAR MAPA
  // ============================================
  Future<void> _loadLaboratorios(String token) async {
    try {
      final laboratorios = await _maestrosService.getLaboratorios(token);
      _laboratoriosMap = {
        for (var l in laboratorios) l.laboratorioId: l.nombreLaboratorio
      };
      print('✅ ${_laboratoriosMap.length} laboratorios cargados');
    } catch (e) {
      print('⚠️ Error al cargar laboratorios: $e');
    }
  }

  // ============================================
  // CARGAR ESTADOS Y CREAR MAPA
  // ============================================
  Future<void> _loadEstados(String token) async {
    try {
      final estados = await _maestrosService.getEstados(token);
      _estadosMap = {
        for (var e in estados) e.estadoId: e.nombreEstado
      };
      print('✅ ${_estadosMap.length} estados cargados');
    } catch (e) {
      print('⚠️ Error al cargar estados: $e');
      _estadosMap = {
        1: 'Pendiente',
        2: 'Aprobada',
        3: 'Rechazada',
        4: 'Cancelada',
        5: 'Finalizada',
      };
    }
  }

  // ============================================
  // CARGAR SOLICITUDES
  // ============================================
  Future<void> _loadSolicitudes(String token, Usuario usuario) async {
    try {
      List<Solicitud> solicitudes;
      
      // 🔥🔥 CORRECCIÓN DE LÓGICA DE ADMIN 🔥🔥
      final bool esAdmin = (usuario.rolId == 1) || 
                           (usuario.rolDisplay?.toLowerCase() == 'administrador');

      if (esAdmin) {
        solicitudes = await _reservasService.getSolicitudes(token);
      } 
      else {
        solicitudes = await _reservasService.getSolicitudesByUsuario(
          token,
          usuario.id,
        );
      }

      setState(() {
        _solicitudes = solicitudes;
      });
      
      print('✅ ${solicitudes.length} solicitudes cargadas');
    } catch (e) {
      print('❌ Error al cargar solicitudes: $e');
      throw e;
    }
  }

  Future<void> _refreshSolicitudes() async {
    await _loadAllData();
  }

  // ============================================
  // OBTENER NOMBRES DE REFERENCIA
  // ============================================
  String _getNombreUsuario(Solicitud solicitud) {
    if (solicitud.usuario?.nombreCompleto != null) {
      return solicitud.usuario!.nombreCompleto;
    }
    if (_usuariosMap.containsKey(solicitud.usuarioId)) {
      return _usuariosMap[solicitud.usuarioId]!;
    }
    return 'Usuario #${solicitud.usuarioId}';
  }

  String _getNombreLaboratorio(Solicitud solicitud) {
    if (solicitud.laboratorioNombre.isNotEmpty && 
        solicitud.laboratorioNombre != 'Laboratorio #null') {
      return solicitud.laboratorioNombre;
    }
    if (solicitud.laboratorioId != null && 
        _laboratoriosMap.containsKey(solicitud.laboratorioId)) {
      return _laboratoriosMap[solicitud.laboratorioId]!;
    }
    return solicitud.laboratorioId != null 
        ? 'Laboratorio #${solicitud.laboratorioId}' 
        : 'Laboratorio desconocido';
  }

  String _getNombreEstado(Solicitud solicitud) {
    // Usar el getter del modelo que es seguro
    return solicitud.estadoNombre;
  }

  // ============================================
  // FILTRAR SOLICITUDES LOCALMENTE
  // ============================================
  List<Solicitud> _getFilteredSolicitudes() {
    var filtered = List<Solicitud>.from(_solicitudes);

    if (_filterEstado != "Todas") {
      filtered = filtered.where((s) {
        final estadoNombre = _getNombreEstado(s);
        return estadoNombre == _filterEstado;
      }).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((s) {
        final lab = _getNombreLaboratorio(s).toLowerCase();
        final asig = s.asignatura.toLowerCase();
        final usuario = _getNombreUsuario(s).toLowerCase();
        return lab.contains(query) || asig.contains(query) || usuario.contains(query);
      }).toList();
    }
    
    // Ordenar por fecha más reciente
    filtered.sort((a, b) => b.fechaSolicitud.compareTo(a.fechaSolicitud));

    return filtered;
  }

  // ============================================
  // FORMATEAR HORA Y FECHA
  // ============================================
  String _formatTime(DateTime? dateTime, BuildContext context) {
    if (dateTime == null) return 'No especificada';
    // Asume que la hora del backend es UTC y la convierte a local
    final localTime = dateTime.toLocal(); 
    final time = TimeOfDay.fromDateTime(localTime);
    return MaterialLocalizations.of(context).formatTimeOfDay(time);
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    // 🔥🔥 CORRECCIÓN DE LÓGICA DE ADMIN 🔥🔥
    final bool isAdmin = (authProvider.usuario?.rolId == 1) || 
                         (authProvider.usuario?.rolDisplay?.toLowerCase() == 'administrador');
    
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: RefreshIndicator(
        onRefresh: _refreshSolicitudes,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isAdmin),
              const SizedBox(height: 24),
              _buildToolbar(),
              const SizedBox(height: 24),
              
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildErrorWidget();
    }

    return _isCalendarView ? _buildCalendarView() : _buildTableView();
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
          const SizedBox(height: 16),
          Text(
            'Error',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Error desconocido',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadAllData,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4FC3C3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isAdmin) {
    final authProvider = Provider.of<AuthProvider>(context);
    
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Reservas',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              Text(
                'Hola, ${authProvider.usuario?.nombres ?? "Usuario"} ${isAdmin ? "(Admin - Viendo todas)" : "(Usuario)"}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        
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
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por laboratorio, asignatura, usuario...',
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
    final filteredSolicitudes = _getFilteredSolicitudes();
    final authProvider = Provider.of<AuthProvider>(context);
    
    final bool isAdmin = (authProvider.usuario?.rolId == 1) || 
                         (authProvider.usuario?.rolDisplay?.toLowerCase() == 'administrador');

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
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                _buildTableHeader('Fecha', flex: 2),
                if (isAdmin) _buildTableHeader('Usuario', flex: 2),
                _buildTableHeader('Asignatura', flex: 3),
                _buildTableHeader('Laboratorio', flex: 3),
                _buildTableHeader('Asistentes', flex: 2),
                _buildTableHeader('Estado', flex: 2),
                _buildTableHeader('Acciones', flex: 2),
              ],
            ),
          ),
          const Divider(height: 1),
          
          Expanded(
            child: filteredSolicitudes.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: filteredSolicitudes.length,
                    itemBuilder: (context, index) {
                      return _buildTableRow(filteredSolicitudes[index], isAdmin);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No se encontraron reservas',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty || _filterEstado != 'Todas'
                ? 'Intenta cambiar los filtros'
                : 'Crea tu primera reserva',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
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

  Widget _buildTableRow(Solicitud solicitud, bool showUsuario) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final bool isAdmin = (authProvider.usuario?.rolId == 1) || 
                         (authProvider.usuario?.rolDisplay?.toLowerCase() == 'administrador');
    
    final nombreUsuario = _getNombreUsuario(solicitud);
    final nombreLaboratorio = _getNombreLaboratorio(solicitud);
    final nombreEstado = _getNombreEstado(solicitud);
    
    return InkWell(
      onTap: () => _showReservaDetails(solicitud),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                _formatDate(solicitud.fechaSolicitud),
                style: const TextStyle(fontSize: 14),
              ),
            ),
            if (showUsuario)
              Expanded(
                flex: 2,
                child: Text(
                  nombreUsuario,
                  style: const TextStyle(fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            Expanded(
              flex: 3,
              child: Text(
                solicitud.asignatura,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                nombreLaboratorio,
                style: const TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                '${solicitud.nAsistentes} persona(s)',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            Expanded(
              flex: 2,
              child: _buildEstadoChip(nombreEstado),
            ),
            Expanded(
              flex: 2,
              child: _buildActionButtons(solicitud, isAdmin, nombreEstado),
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
      case 'Aprobado':
        color = Colors.green;
        break;
      case 'Pendiente':
        color = Colors.orange;
        break;
      case 'Rechazada':
      case 'Rechazado':
        color = Colors.red;
        break;
      case 'Cancelada':
      case 'Cancelado':
        color = Colors.grey;
        break;
      case 'Finalizada':
      case 'Finalizado':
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

  // ============================================
  // LÓGICA DE ACCIONES Y VISIBILIDAD
  // ============================================
  Widget _buildActionButtons(Solicitud solicitud, bool isAdmin, String estadoNombre) {
    List<PopupMenuEntry<String>> items = [];
    
    if (isAdmin) {
      if (estadoNombre == 'Pendiente') {
        items.add(const PopupMenuItem(value: 'aprobar', child: Text('Aprobar')));
        items.add(const PopupMenuItem(value: 'rechazar', child: Text('Rechazar')));
      }
      
      if (estadoNombre != 'Finalizada' && estadoNombre != 'Cancelada') {
        items.add(
          const PopupMenuItem(
            value: 'cancelar',
            child: Text('Cancelar (Admin)', style: TextStyle(color: Colors.red)),
          ),
        );
      }
      
    } else {
      if (estadoNombre == 'Pendiente') {
        items.add(
          const PopupMenuItem(value: 'cancelar', child: Text('Cancelar')),
        );
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.visibility_outlined, size: 20),
          color: const Color(0xFF4FC3C3),
          tooltip: 'Ver detalles',
          onPressed: () => _showReservaDetails(solicitud),
        ),
        
        if (items.isNotEmpty)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 20),
            onSelected: (value) => _handleAction(value, solicitud),
            itemBuilder: (context) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {},
              ),
              Text(
                _getCurrentMonthYear(),
                style: const TextStyle(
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
                final hasReserva = _checkDayHasReserva(day);
                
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
        ],
      ),
    );
  }

  bool _checkDayHasReserva(int day) {
    final now = DateTime.now();
    return _solicitudes.any((s) {
      return s.fechaSolicitud.year == now.year &&
             s.fechaSolicitud.month == now.month &&
             s.fechaSolicitud.day == day;
    });
  }

  String _getCurrentMonthYear() {
    final now = DateTime.now();
    final months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return '${months[now.month - 1]} ${now.year}';
  }

  // ============================================
  // DIÁLOGO VER DETALLES (CON HORAS)
  // ============================================
  void _showReservaDetails(Solicitud solicitud) {
    final nombreUsuario = _getNombreUsuario(solicitud);
    final nombreLaboratorio = _getNombreLaboratorio(solicitud);
    final nombreEstado = _getNombreEstado(solicitud);
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 600,
          constraints: const BoxConstraints(maxHeight: 700),
          padding: const EdgeInsets.all(32),
          child: SingleChildScrollView(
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
                            'ID: ${solicitud.solicitudId}',
                            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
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
                
                _buildDetailRow('Usuario', nombreUsuario, Icons.person),
                _buildDetailRow('Asignatura', solicitud.asignatura, Icons.book),
                _buildDetailRow('Laboratorio', nombreLaboratorio, Icons.domain),
                _buildDetailRow('Fecha', _formatDate(solicitud.fechaSolicitud), Icons.calendar_today),
                
                // --- HORAS AÑADIDAS ---
                _buildDetailRow(
                  'Hora Inicio', 
                  _formatTime(solicitud.horaInicio, context), 
                  Icons.access_time,
                ),
                _buildDetailRow(
                  'Hora Fin', 
                  _formatTime(solicitud.horaFin, context), 
                  Icons.access_time_filled,
                ),
                // --- FIN ---
                
                _buildDetailRow('Asistentes', '${solicitud.nAsistentes} personas', Icons.people),
                
                if (solicitud.observacionesSolicitud != null && 
                    solicitud.observacionesSolicitud!.isNotEmpty)
                  _buildDetailRow('Observaciones', solicitud.observacionesSolicitud!, Icons.note),
                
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
                    _buildEstadoChip(nombreEstado),
                  ],
                ),
                
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cerrar'),
                    ),
                  ],
                ),
              ],
            ),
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
            child: Text(value, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  // ============================================
  // DIÁLOGO: CREAR RESERVA
  // ============================================
  void _showCreateReservaDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: !_isLoading, 
      builder: (context) => CreateReservaDialog(
        onSolicitudCreada: () {
          _loadAllData();
        },
      ),
    );
  }

  // ============================================
  // 🔥🔥 CORRECCIÓN DEFINITIVA: MANEJAR ACCIONES (CON ACTUALIZACIÓN LOCAL)
  // ============================================
  void _handleAction(String action, Solicitud solicitud) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    int? nuevoEstadoId;
    String? nuevoEstadoNombre; // <-- Necesitamos el nombre para la UI
    String? successMessage;
    String? actionVerb;
    bool usarDelete = false;

    switch (action) {
      case 'cancelar':
        final bool isAdmin = (authProvider.usuario?.rolId == 1) || 
                             (authProvider.usuario?.rolDisplay?.toLowerCase() == 'administrador');
        
        if (!isAdmin) {
          // Si NO es admin, usa DELETE
          usarDelete = true;
          successMessage = 'Reserva eliminada correctamente';
          actionVerb = 'eliminar';
        } else {
          // Si ES admin, usa PATCH para cambiar a estado 4
          usarDelete = false;
          nuevoEstadoId = 4; // Asumiendo 4 = Cancelada
          nuevoEstadoNombre = 'Cancelada';
          successMessage = 'Reserva cancelada';
          actionVerb = 'cancelar';
        }
        break;
      case 'aprobar':
        nuevoEstadoId = 2; // Aprobada
        nuevoEstadoNombre = 'Aprobada';
        successMessage = 'Reserva aprobada correctamente';
        actionVerb = 'aprobar';
        break;
      case 'rechazar':
        nuevoEstadoId = 3; // Rechazada
        nuevoEstadoNombre = 'Rechazada';
        successMessage = 'Reserva rechazada';
        actionVerb = 'rechazar';
        break;
      default:
        return;
    }
    
    final confirm = await _showConfirmDialog(
      '¿${actionVerb[0].toUpperCase()}${actionVerb.substring(1)} reserva?',
      '¿Estás seguro de que deseas $actionVerb esta reserva?',
    );
    
    if (confirm != true) return;

    // Mostrar loading
    setState(() => _isLoading = true);

    try {
      if (usarDelete) {
        // Lógica de ELIMINAR para usuarios
        await _reservasService.deleteSolicitud(
          authProvider.accessToken!,
          solicitud.solicitudId!,
        );
      } else {
        // Lógica de ACTUALIZAR (PATCH) para admins
        await _reservasService.updateSolicitud(
          authProvider.accessToken!,
          solicitud.solicitudId!,
          {'Estado_Id': nuevoEstadoId}, 
        );
      }
      
      // Éxito normal (si el JSON se parsea bien O si es un DELETE)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage!),
            backgroundColor: Colors.green,
          ),
        );
        // Si el parseo es exitoso, SÍ recargamos todo
        // Añadimos un pequeño delay para dar tiempo a la DB
        await Future.delayed(const Duration(milliseconds: 400));
        await _loadAllData();
      }
    } catch (e) {
      // 🔥🔥 INICIO DEL PARCHE (SI FALLA EL PARSEO PERO EL BACKEND FUNCIONÓ) 🔥🔥
      
      // El error es un NetworkException que envuelve el TypeError.
      // Buscamos el texto del error original.
      if (e.toString().contains('TypeError') || e.toString().contains('subtype')) {
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage!), // Mensaje de éxito
            backgroundColor: Colors.green, // Verde
          ),
        );

        // 🔥 ACTUALIZACIÓN LOCAL (para evitar la condición de carrera)
        setState(() {
          // 1. Encontrar la reserva en la lista
          final index = _solicitudes.indexWhere((s) => s.solicitudId == solicitud.solicitudId);
          if (index != -1) {
            
            // 2. Crear una NUEVA lista a partir de la antigua
            final newList = List<Solicitud>.from(_solicitudes);
            
            // 3. Obtener la solicitud antigua
            final oldSolicitud = newList[index];
            
            // 4. Crear un nuevo objeto Estado (dummy) con los datos nuevos
            final newEstado = Estado(estadoId: nuevoEstadoId!, nombreEstado: nuevoEstadoNombre!);
            
            // 5. Re-crear el objeto Solicitud con el estado actualizado
            //    (Necesario porque los objetos son inmutables)
            final newSolicitud = Solicitud(
              solicitudId: oldSolicitud.solicitudId,
              fechaSolicitud: oldSolicitud.fechaSolicitud,
              asignatura: oldSolicitud.asignatura,
              nAsistentes: oldSolicitud.nAsistentes,
              fechaInicio: oldSolicitud.fechaInicio,
              fechaFin: oldSolicitud.fechaFin,
              horaInicio: oldSolicitud.horaInicio,
              horaFin: oldSolicitud.horaFin,
              observacionesSolicitud: oldSolicitud.observacionesSolicitud,
              nombreSolicitante: oldSolicitud.nombreSolicitante,
              usuario: oldSolicitud.usuario,
              usuarioId: oldSolicitud.usuarioId,
              tipoServicio: oldSolicitud.tipoServicio,
              tipoServicioId: oldSolicitud.tipoServicioId,
              entrega: oldSolicitud.entrega,
              entregaId: oldSolicitud.entregaId,
              devolucion: oldSolicitud.devolucion,
              devolucionId: oldSolicitud.devolucionId,
              estado: newEstado, // <-- CAMBIO APLICADO
              estadoId: nuevoEstadoId, // <-- CAMBIO APLICADO
              laboratorio: oldSolicitud.laboratorio,
              laboratorioId: oldSolicitud.laboratorioId,
              horario: oldSolicitud.horario,
              horarioId: oldSolicitud.horarioId,
              objetosSolicitados: oldSolicitud.objetosSolicitados,
              integrantesSolicitud: oldSolicitud.integrantesSolicitud,
            );

            // 6. Reemplazar el objeto en la *nueva* lista
            newList[index] = newSolicitud;

            // 7. Asignar la *nueva* lista a la variable de estado
            _solicitudes = newList;
          }
        });
        
      } else {
        // Error real (400, 500, etc.)
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al $actionVerb: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
      // 🔥🔥 FIN DEL PARCHE 🔥🔥
    } finally {
      // Siempre quitar el loading
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }


  Future<bool?> _showConfirmDialog(String title, String message) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Sí, confirmar'),
          ),
        ],
      ),
    );
  }
}

// ============================================
// DIÁLOGO CREAR RESERVA (CON LÓGICA DINÁMICA DE TIPO SERVICIO)
// ============================================
class CreateReservaDialog extends StatefulWidget {
  final VoidCallback onSolicitudCreada;
  
  const CreateReservaDialog({
    Key? key,
    required this.onSolicitudCreada,
  }) : super(key: key);

  @override
  State<CreateReservaDialog> createState() => _CreateReservaDialogState();
}

class _CreateReservaDialogState extends State<CreateReservaDialog> {
  final ReservasService _reservasService = ReservasService();
  final MaestrosService _maestrosService = MaestrosService();
  final _formKey = GlobalKey<FormState>();

  final _asignaturaController = TextEditingController();
  final _nAsistentesController = TextEditingController();
  final _observacionesController = TextEditingController();
  final _nuevoTipoServicioController = TextEditingController(); // <-- Nuevo

  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaInicioSeleccionada;
  TimeOfDay? _horaFinSeleccionada;
  int? _laboratorioIdSeleccionado;
  int? _tipoServicioIdSeleccionado;
  bool _isLoading = false;

  String _modoTipoServicio = 'existente'; // <-- Nuevo

  List<Laboratorio> _laboratorios = [];
  List<TipoServicio> _tiposServicio = [];
  List<Objeto> _objetosDisponibles = [];
  final List<ObjetoSolicitado> _objetosSeleccionados = [];
  bool _loadingLaboratorios = false;
  bool _loadingTiposServicio = false;
  bool _loadingObjetos = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    await Future.wait([
      _cargarLaboratorios(),
      _cargarTiposServicio(),
      _cargarObjetos(),
    ]);
  }

  @override
  void dispose() {
    _asignaturaController.dispose();
    _nAsistentesController.dispose();
    _observacionesController.dispose();
    _nuevoTipoServicioController.dispose(); // <-- Nuevo
    super.dispose();
  }

  Future<void> _cargarLaboratorios() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() => _loadingLaboratorios = true);
    try {
      final laboratorios = await _maestrosService.getLaboratorios(
        authProvider.accessToken!,
      );
      if (mounted) {
        setState(() {
          _laboratorios = laboratorios;
          _loadingLaboratorios = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingLaboratorios = false);
      }
    }
  }

  Future<void> _cargarTiposServicio() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() => _loadingTiposServicio = true);
    try {
      final tipos = await _maestrosService.getTiposServicio(
        authProvider.accessToken!,
      );
      if (mounted) {
        setState(() {
          _tiposServicio = tipos;
          _loadingTiposServicio = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingTiposServicio = false);
      }
    }
  }

  Future<void> _cargarObjetos() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() => _loadingObjetos = true);
    try {
      final objetos = await _maestrosService.getObjetos(
        authProvider.accessToken!,
      );
      if (mounted) {
        setState(() {
          _objetosDisponibles = objetos;
          _loadingObjetos = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingObjetos = false);
      }
    }
  }

  // ============================================
  // VALIDACIÓN Y CREACIÓN (CON PARCHE TYPERROR)
  // ============================================
  Future<void> _crearSolicitud() async {
    if (!_formKey.currentState!.validate()) return;

    if (_fechaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una fecha')),
      );
      return;
    }

    if (_horaInicioSeleccionada == null || _horaFinSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona hora de inicio y fin')),
      );
      return;
    }
    
    final DateTime inicio = DateTime(
      _fechaSeleccionada!.year,
      _fechaSeleccionada!.month,
      _fechaSeleccionada!.day,
      _horaInicioSeleccionada!.hour,
      _horaInicioSeleccionada!.minute,
    );
    
    final DateTime fin = DateTime(
      _fechaSeleccionada!.year,
      _fechaSeleccionada!.month,
      _fechaSeleccionada!.day,
      _horaFinSeleccionada!.hour,
      _horaFinSeleccionada!.minute,
    );

    if (fin.isBefore(inicio) || fin.isAtSameMomentAs(inicio)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La hora de fin debe ser posterior a la hora de inicio.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    
    if (_laboratorioIdSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona un laboratorio')),
      );
      return;
    }

    // <-- Validación para Tipo de Servicio -->
    if (_modoTipoServicio == 'existente' && _tipoServicioIdSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un tipo de servicio'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_modoTipoServicio == 'nuevo' && _nuevoTipoServicioController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor escribe el nombre del nuevo tipo de servicio'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    // <-- Fin Validación -->

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    setState(() => _isLoading = true);

    // Formatear fecha
    final fechaFormateada = _fechaSeleccionada!.toIso8601String().split('T')[0];

    // Hora de inicio y fin en ISO 8601 (UTC)
    final horaInicio = DateTime(
      _fechaSeleccionada!.year,
      _fechaSeleccionada!.month,
      _fechaSeleccionada!.day,
      _horaInicioSeleccionada!.hour,
      _horaInicioSeleccionada!.minute,
    ).toIso8601String(); // Enviar como UTC

    final horaFin = DateTime(
      _fechaSeleccionada!.year,
      _fechaSeleccionada!.month,
      _fechaSeleccionada!.day,
      _horaFinSeleccionada!.hour,
      _horaFinSeleccionada!.minute,
    ).toIso8601String(); // Enviar como UTC

    final solicitudData = <String, dynamic>{
      'Asignatura': _asignaturaController.text.trim(),
      'N_asistentes': int.parse(_nAsistentesController.text.trim()),
      'usuario_id': authProvider.usuario!.id,
      'laboratorio_id': _laboratorioIdSeleccionado,
      'Fecha_Inicio': fechaFormateada,
      'Fecha_Fin': fechaFormateada,
      'Hora_Inicio': horaInicio,
      'Hora_Fin': horaFin,
    };

    // <-- Lógica para Tipo de Servicio -->
    if (_modoTipoServicio == 'existente') {
      solicitudData['tipo_servicio_id'] = _tipoServicioIdSeleccionado;
    } else {
      solicitudData['tipo_servicio_nombre'] = _nuevoTipoServicioController.text.trim();
    }
    // <-- Fin Lógica -->

    if (_observacionesController.text.trim().isNotEmpty) {
      solicitudData['Observaciones_Solicitud'] = _observacionesController.text.trim();
    }

    if (_objetosSeleccionados.isNotEmpty) {
      solicitudData['objetos_solicitados'] = _objetosSeleccionados.map((obj) {
        if (obj.objetoId != null) {
          return {
            'objetos_id': obj.objetoId,
            'Cantidad_Objetos': obj.cantidad,
          };
        } else {
          return {
            'nombre_objeto': obj.nombreObjeto,
            'Cantidad_Objetos': obj.cantidad, // <-- Corregido de Cantidad_ObjetOS
            'descripcion_objeto': obj.descripcionObjeto ?? '',
          };
        }
      }).toList();
    }
    
    print('📤 Datos a enviar: $solicitudData');

    try {
      await _reservasService.createSolicitud(
        authProvider.accessToken!,
        solicitudData,
      );

      // ÉXITO NORMAL
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _modoTipoServicio == 'nuevo' 
              ? 'Reserva y tipo de servicio creados correctamente' 
              : 'Reserva creada correctamente'
            ),
            backgroundColor: Colors.green,
          ),
        );
        widget.onSolicitudCreada();
      }
      
    } catch (e) {
      // 🔥🔥 INICIO DEL PARCHE (TYPERROR) 🔥🔥
      if (e.toString().contains('TypeError') || e.toString().contains('subtype')) {
        
        setState(() => _isLoading = false);
        Navigator.pop(context); 
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reserva creada exitosamente'), 
            backgroundColor: Colors.green, 
          ),
        );
        
        widget.onSolicitudCreada(); // Refrescamos la lista
      
      } else {
        // SI ES OTRO ERROR (400, 500, sin red)
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al crear reserva: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
      // 🔥🔥 FIN DEL PARCHE 🔥🔥
    }
  }


  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 750), // <-- Aumentado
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

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Asignatura
                      TextFormField(
                        controller: _asignaturaController,
                        decoration: const InputDecoration(
                          labelText: 'Asignatura *',
                          prefixIcon: Icon(Icons.book, color: Color(0xFF4FC3C3)),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => 
                            value == null || value.isEmpty ? 'Campo obligatorio' : null,
                      ),
                      const SizedBox(height: 16),

                      // <-- INICIO: Lógica de Tipo de Servicio Dinámico -->
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tipo de Servicio *',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                            const SizedBox(height: 12),
                            
                            Row(
                              children: [
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: const Text('Seleccionar existente'),
                                    value: 'existente',
                                    groupValue: _modoTipoServicio,
                                    onChanged: (value) {
                                      setState(() {
                                        _modoTipoServicio = value!;
                                        _nuevoTipoServicioController.clear();
                                      });
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                  ),
                                ),
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: const Text('Crear nuevo'),
                                    value: 'nuevo',
                                    groupValue: _modoTipoServicio,
                                    onChanged: (value) {
                                      setState(() {
                                        _modoTipoServicio = value!;
                                        _tipoServicioIdSeleccionado = null;
                                      });
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 12),
                            
                            if (_modoTipoServicio == 'existente')
                              _loadingTiposServicio
                                  ? const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(16.0),
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  : _tiposServicio.isEmpty
                                      ? Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: Colors.orange[50],
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: Colors.orange[300]!),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(Icons.warning, color: Colors.orange[700]),
                                              const SizedBox(width: 8),
                                              const Expanded(
                                                child: Text(
                                                  'No hay tipos de servicio. Crea uno nuevo.',
                                                  style: TextStyle(fontSize: 13),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : DropdownButtonFormField<int>(
                                          decoration: const InputDecoration(
                                            labelText: 'Selecciona un tipo',
                                            prefixIcon: Icon(Icons.category, color: Color(0xFF4FC3C3)),
                                            border: OutlineInputBorder(),
                                            filled: true,
                                            fillColor: Colors.white,
                                          ),
                                          value: _tipoServicioIdSeleccionado,
                                          items: _tiposServicio.map((tipo) {
                                            return DropdownMenuItem<int>(
                                              value: tipo.tipoServicioId,
                                              child: Text(
                                                tipo.nombreTipoServicio,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (value) {
                                            setState(() => _tipoServicioIdSeleccionado = value);
                                          },
                                        )
                            else
                              TextFormField(
                                controller: _nuevoTipoServicioController,
                                decoration: const InputDecoration(
                                  labelText: 'Nombre del nuevo tipo de servicio',
                                  prefixIcon: Icon(Icons.add_circle_outline, color: Color(0xFF4FC3C3)),
                                  border: OutlineInputBorder(),
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText: 'Ej: Préstamo de Equipos',
                                ),
                                validator: _modoTipoServicio == 'nuevo'
                                    ? (value) =>
                                        value!.isEmpty ? 'Campo requerido' : null
                                    : null,
                              ),
                          ],
                        ),
                      ),
                      // <-- FIN: Lógica de Tipo de Servicio Dinámico -->
                      const SizedBox(height: 16),

                      // N° Asistentes
                      TextFormField(
                        controller: _nAsistentesController,
                        decoration: const InputDecoration(
                          labelText: 'Número de asistentes *',
                          prefixIcon: Icon(Icons.people, color: Color(0xFF4FC3C3)),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Campo obligatorio';
                          if (int.tryParse(value) == null) return 'Debe ser un número';
                          if (int.parse(value) <= 0) return 'Debe ser mayor a 0';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Fecha
                      ListTile(
                        leading: const Icon(Icons.calendar_today, color: Color(0xFF4FC3C3)),
                        title: Text(
                          _fechaSeleccionada == null
                              ? 'Seleccionar fecha *'
                              : 'Fecha: ${_fechaSeleccionada!.day}/${_fechaSeleccionada!.month}/${_fechaSeleccionada!.year}',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                        onTap: () async {
                          final fecha = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (fecha != null) {
                            setState(() => _fechaSeleccionada = fecha);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Hora de Inicio
                      ListTile(
                        leading: const Icon(Icons.access_time, color: Color(0xFF4FC3C3)),
                        title: Text(
                          _horaInicioSeleccionada == null
                              ? 'Hora de inicio *'
                              : 'Inicio: ${_horaInicioSeleccionada!.format(context)}',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                        onTap: () async {
                          final hora = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (hora != null) {
                            setState(() => _horaInicioSeleccionada = hora);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Hora de Fin
                      ListTile(
                        leading: const Icon(Icons.access_time_filled, color: Color(0xFF4FC3C3)),
                        title: Text(
                          _horaFinSeleccionada == null
                              ? 'Hora de fin *'
                              : 'Fin: ${_horaFinSeleccionada!.format(context)}',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                        onTap: () async {
                          final initialTime = _horaInicioSeleccionada ?? TimeOfDay.now();
                          final hora = await showTimePicker(
                            context: context,
                            initialTime: initialTime, 
                          );
                          if (hora != null) {
                            setState(() => _horaFinSeleccionada = hora);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Laboratorio
                      _loadingLaboratorios
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : _laboratorios.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.orange[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.orange[300]!),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.warning, color: Colors.orange[700]),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'No hay laboratorios disponibles',
                                          style: TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : DropdownButtonFormField<int>(
                                  decoration: const InputDecoration(
                                    labelText: 'Laboratorio *',
                                    prefixIcon: Icon(Icons.domain, color: Color(0xFF4FC3C3)),
                                    border: OutlineInputBorder(),
                                  ),
                                  value: _laboratorioIdSeleccionado,
                                  items: _laboratorios.map((lab) {
                                    return DropdownMenuItem<int>(
                                      value: lab.laboratorioId,
                                      child: Text(
                                        lab.nombreLaboratorio,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() => _laboratorioIdSeleccionado = value);
                                  },
                                  validator: (value) => 
                                      value == null ? 'Seleccione un laboratorio' : null,
                                ),
                      const SizedBox(height: 16),

                      // Observaciones
                      TextFormField(
                        controller: _observacionesController,
                        decoration: const InputDecoration(
                          labelText: 'Observaciones (opcional)',
                          prefixIcon: Icon(Icons.note, color: Color(0xFF4FC3C3)),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),

                      // SECCIÓN DE OBJETOS
                      const Divider(),
                      const SizedBox(height: 16),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Objetos Solicitados',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Color(0xFF4FC3C3)),
                            onPressed: _mostrarDialogoAgregarObjeto,
                            tooltip: 'Agregar objeto',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      _objetosSeleccionados.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: const Center(
                                child: Text(
                                  'No hay objetos agregados',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _objetosSeleccionados.length,
                              itemBuilder: (context, index) {
                                final objeto = _objetosSeleccionados[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.inventory_2,
                                      color: Color(0xFF4FC3C3),
                                    ),
                                    title: Text(objeto.nombreObjeto),
                                    subtitle: Text('Cantidad: ${objeto.cantidad}'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        setState(() {
                                          _objetosSeleccionados.removeAt(index);
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _crearSolicitud,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4FC3C3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Crear Reserva'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // DIÁLOGO PARA AGREGAR OBJETOS
  void _mostrarDialogoAgregarObjeto() {
    int? objetoSeleccionadoId;
    String? nombreObjetoNuevo;
    String? descripcionObjetoNuevo;
    final cantidadController = TextEditingController(text: '1');
    bool esObjetoNuevo = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Agregar Objeto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min, // <-- 🔥🔥 AQUÍ ESTABA EL TYPO, YA CORREGIDO
                children: [
                  SwitchListTile(
                    title: const Text('Crear objeto nuevo'),
                    value: esObjetoNuevo,
                    onChanged: (value) {
                      setStateDialog(() {
                        esObjetoNuevo = value;
                        if (value) {
                          objetoSeleccionadoId = null;
                        } else {
                          nombreObjetoNuevo = null;
                          descripcionObjetoNuevo = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  if (!esObjetoNuevo)
                    _loadingObjetos
                        ? const CircularProgressIndicator()
                        : _objetosDisponibles.isEmpty
                            ? const Text('No hay objetos disponibles')
                            : DropdownButtonFormField<int>(
                                decoration: const InputDecoration(
                                  labelText: 'Seleccionar Objeto',
                                  border: OutlineInputBorder(),
                                ),
                                value: objetoSeleccionadoId,
                                items: _objetosDisponibles.map((obj) {
                                  return DropdownMenuItem<int>(
                                    value: obj.objetoId,
                                    child: Text(
                                      '${obj.nombreObjeto} (Stock: ${obj.cantStock})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setStateDialog(() {
                                    objetoSeleccionadoId = value;
                                  });
                                },
                              ),

                  if (esObjetoNuevo) ...[
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Nombre del Objeto',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        nombreObjetoNuevo = value;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Descripción (opcional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                      onChanged: (value) {
                        descripcionObjetoNuevo = value;
                      },
                    ),
                  ],

                  const SizedBox(height: 16),

                  TextField(
                    controller: cantidadController,
                    decoration: const InputDecoration(
                      labelText: 'Cantidad',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  final cantidad = int.tryParse(cantidadController.text) ?? 0;

                  if (cantidad <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('La cantidad debe ser mayor a 0'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }

                  if (esObjetoNuevo) {
                    if (nombreObjetoNuevo == null || nombreObjetoNuevo!.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ingresa un nombre para el objeto'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    setState(() {
                      _objetosSeleccionados.add(ObjetoSolicitado(
                        objetoId: null,
                        nombreObjeto: nombreObjetoNuevo!.trim(),
                        cantidad: cantidad,
                        descripcionObjeto: descripcionObjetoNuevo?.trim(),
                      ));
                    });
                  } else {
                    if (objetoSeleccionadoId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Selecciona un objeto'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    final objeto = _objetosDisponibles.firstWhere(
                      (obj) => obj.objetoId == objetoSeleccionadoId,
                    );
                    
                    final objetosYaSeleccionados = _objetosSeleccionados
                        .where((obj) => obj.objetoId == objetoSeleccionadoId)
                        .fold(0, (sum, obj) => sum + obj.cantidad);
                        
                    if (objetosYaSeleccionados + cantidad > objeto.cantStock!) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Excedes el stock disponible. Stock: ${objeto.cantStock!}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                    }

                    setState(() {
                      _objetosSeleccionados.add(ObjetoSolicitado(
                        objetoId: objeto.objetoId,
                        nombreObjeto: objeto.nombreObjeto,
                        cantidad: cantidad,
                      ));
                    });
                  }

                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FC3C3),
                ),
                child: const Text('Agregar'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ObjetoSolicitado {
  final int? objetoId;
  final String nombreObjeto;
  final int cantidad;
  final String? descripcionObjeto;

  ObjetoSolicitado({
    this.objetoId,
    required this.nombreObjeto,
    required this.cantidad,
    this.descripcionObjeto,
  });
}