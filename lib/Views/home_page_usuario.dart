import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:login/Views/reservas_page.dart';
import 'package:login/Views/configuracion_pages.dart';
import 'package:login/Providers/auth_provider.dart';
import 'package:login/models/usuario_model.dart';
import 'package:login/models/reservas_model.dart';
import 'package:login/models/maestro_model.dart';
import 'package:login/Service/maestro_service.dart';
import 'package:login/Service/reservas_service.dart';

class HomeUsuariosPage extends StatefulWidget {
  const HomeUsuariosPage({Key? key}) : super(key: key);

  @override
  State<HomeUsuariosPage> createState() => _HomeUsuariosPageState();
}

class _HomeUsuariosPageState extends State<HomeUsuariosPage> {
  int _selectedIndex = 0;
  final MaestrosService _maestroService = MaestrosService();
  final ReservasService _reservasService = ReservasService();

  Usuario? usuario;
  
  List<Solicitud> activeReservations = [];
  List<Laboratorio> availableLabs = [];
  
  bool isLoadingReservations = true;
  bool isLoadingLabs = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    print('📌 HomeUsuariosPage initState - Inicializando...');
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('📌 PostFrame callback - Cargando datos...');
      _loadUserData();
      _loadDashboardData();
    });
  }

  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    print('👤 _loadUserData - usuario obtenido: ${authProvider.usuario?.nombreCompleto}');
    setState(() {
      usuario = authProvider.usuario;
    });
  }

  Future<void> _loadDashboardData() async {
    print('🔄 _loadDashboardData INICIADO');
    setState(() {
      isLoadingReservations = true;
      isLoadingLabs = true;
      errorMessage = null;
    });
    print('🔄 Estados de carga inicializados: isLoadingReservations=true, isLoadingLabs=true');

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.accessToken;
      final isAdmin = authProvider.isAdmin;

      print('🔐 Token: ${token?.substring(0, 20)}..., isAdmin: $isAdmin');

      if (token == null || usuario == null) {
        print('❌ Token nulo o usuario nulo');
        setState(() {
          errorMessage = 'No hay sesión activa';
          isLoadingReservations = false;
          isLoadingLabs = false;
        });
        return;
      }

      if (isAdmin) {
        print('⛔ Usuario es admin, no puede acceder a esta vista');
        setState(() {
          errorMessage = 'Esta vista es solo para usuarios normales. Por favor, use el panel de administración.';
          isLoadingReservations = false;
          isLoadingLabs = false;
        });
        return;
      }

      print('👤 Cargando datos para usuario: ${usuario!.nombreCompleto} (ID: ${usuario!.id})');
      // Solo usuarios normales: cargar reservas propias y laboratorios
      final results = await Future.wait([
        _reservasService.getSolicitudesByUsuario(token, usuario!.id),
        _maestroService.getLaboratorios(token),
      ]);

      final solicitudes = results[0] as List<Solicitud>;
      final labs = results[1] as List<Laboratorio>;

      print('📊 Datos recibidos - Solicitudes: ${solicitudes.length}, Labs: ${labs.length}');

      // Filtrar solo activas (pendientes o aprobadas)
      final activas = solicitudes.where((s) {
        final estadoId = s.estadoId ?? s.estado?.estadoId;
        return estadoId == 1 || estadoId == 2; // Pendiente o Aprobada
      }).toList();

      print('🔍 Solicitudes activas (estado 1 o 2): ${activas.length}');

      // Ordenar por fecha (más recientes primero)
      activas.sort((a, b) => b.fechaSolicitud.compareTo(a.fechaSolicitud));

      if (mounted) {
        print('✅ Actualizando UI - Reservas: ${activas.length}, Labs: ${labs.length}');
        setState(() {
          activeReservations = activas;
          availableLabs = labs;
          isLoadingReservations = false;
          isLoadingLabs = false;
        });
        print('✅ setState ejecutado exitosamente');
        print('✅ Estado actual: isLoadingReservations=${isLoadingReservations}, isLoadingLabs=${isLoadingLabs}');
      } else {
        print('⚠️ Widget no está mounted al intentar actualizar UI');
      }
    } catch (e) {
      print('❌ ERROR CRÍTICO cargando dashboard usuario: $e');
      print('❌ Tipo de error: ${e.runtimeType}');
      print('❌ Stack trace:\n${StackTrace.current}');
      if (mounted) {
        setState(() {
          errorMessage = 'Error al cargar datos: ${e.toString()}';
          isLoadingReservations = false;
          isLoadingLabs = false;
        });
        print('✅ Error mostrado en UI');
      }
    }
    print('🔄 _loadDashboardData FINALIZADO');
  }

  Future<void> _refreshData() async {
    await _loadDashboardData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Datos actualizados correctamente'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: _buildBodyContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyContent() {
    return Container(
      color: Colors.grey[100],
      child: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardContent(),
          const ReservasPage(),
          const ConfiguracionPage(),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: const Color(0xFF2C3E50),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4FC3C3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.science, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AccesLab', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      Text('Portal Estudiantes', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildMenuItem(0, Icons.home, 'Inicio'),
                _buildMenuItem(1, Icons.book_online, 'Mis Reservas'),
                const SizedBox(height: 20),
                _buildMenuItem(2, Icons.person, 'Mi Perfil'),
              ],
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.white70, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          usuario?.campus ?? 'Sede Villavicencio',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(Icons.domain, color: Colors.white70, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Universidad\nCooperativa\nde Colombia',
                        style: TextStyle(color: Colors.white70, fontSize: 9, height: 1.2),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(int index, IconData icon, String title) {
    bool isSelected = _selectedIndex == index;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF4FC3C3).withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isSelected ? Border.all(color: const Color(0xFF4FC3C3), width: 1) : null,
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? const Color(0xFF4FC3C3) : Colors.white70, size: 22),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        onTap: () => setState(() => _selectedIndex = index),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  Widget _buildHeader() {
    final String studentName = usuario?.nombreCompleto ?? 'Cargando...';
    final String userRole = usuario?.rolDisplay ?? 'Usuario';

    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF4FC3C3),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                usuario?.iniciales ?? 'U',
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Bienvenido,', style: TextStyle(fontSize: 12, color: Colors.black54)),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        studentName,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4FC3C3).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            usuario?.esAdmin == true ? Icons.admin_panel_settings : Icons.badge,
                            size: 14,
                            color: const Color(0xFF2C3E50),
                          ),
                          const SizedBox(width: 4),
                          Text(userRole, style: const TextStyle(fontSize: 11, color: Color(0xFF2C3E50), fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF2C3E50)),
            onPressed: _refreshData,
            tooltip: 'Actualizar datos',
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF2C3E50)),
            onPressed: () => setState(() => _selectedIndex = 2),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF2C3E50)),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Cerrar sesión'),
                  content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                    TextButton(
                      onPressed: () {
                        Provider.of<AuthProvider>(context, listen: false).logout();
                        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                      },
                      child: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text('Error al cargar datos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(errorMessage!, style: TextStyle(fontSize: 14, color: Colors.grey[600]), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4FC3C3)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStudentInfoCard(),
            const SizedBox(height: 24),
            _buildQuickActions(),
            const SizedBox(height: 32),
            _buildSectionTitle('Mis Reservas Activas', Icons.event_available),
            const SizedBox(height: 16),
            _buildActiveReservations(),
            const SizedBox(height: 32),
            _buildSectionTitle('Laboratorios Disponibles', Icons.domain),
            const SizedBox(height: 16),
            _buildAvailableLabs(),
            const SizedBox(height: 32),
            _buildFooter(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStudentInfoCard() {
    final String studentName = usuario?.nombreCompleto ?? 'Cargando...';
    final String studentProgram = usuario?.programas?.isNotEmpty == true 
        ? usuario!.programas!.first.nombrePrograma
        : 'Sin programa asignado';
    final String campus = usuario?.campus ?? 'Sede Villavicencio';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2C3E50), Color(0xFF34495E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Center(
              child: Text(
                usuario?.iniciales ?? 'U',
                style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 36, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(studentName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.school, color: Colors.white70, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(studentProgram, style: const TextStyle(color: Colors.white70, fontSize: 14))),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white70, size: 16),
                    const SizedBox(width: 8),
                    Text(campus, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            'Mis Reservas',
            'Ver todas mis reservas',
            Icons.book_online,
            const Color(0xFF4FC3C3),
            () => setState(() => _selectedIndex = 1),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildActionCard(
            'Mi Perfil',
            'Actualiza tu información',
            Icons.person,
            const Color(0xFF5DADE2),
            () => setState(() => _selectedIndex = 2),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2C3E50), size: 24),
        const SizedBox(width: 12),
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
      ],
    );
  }

  Widget _buildActiveReservations() {
    if (isLoadingReservations) {
      return Container(
        height: 200,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (activeReservations.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text('No tienes reservas activas', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => setState(() => _selectedIndex = 1),
                icon: const Icon(Icons.add),
                label: const Text('Crear nueva reserva'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: activeReservations.map((solicitud) {
        Color statusColor;
        String statusText;
        
        final estadoId = solicitud.estadoId ?? solicitud.estado?.estadoId ?? 0;
        switch (estadoId) {
          case 1:
            statusColor = Colors.orange;
            statusText = 'Pendiente';
            break;
          case 2:
            statusColor = Colors.green;
            statusText = 'Aprobada';
            break;
          default:
            statusColor = Colors.grey;
            statusText = 'Desconocido';
        }

        final fechaStr = '${solicitud.fechaSolicitud.day}/${solicitud.fechaSolicitud.month}/${solicitud.fechaSolicitud.year}';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF4FC3C3).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.science, color: Color(0xFF4FC3C3), size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(solicitud.laboratorioNombre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                    const SizedBox(height: 4),
                    Text(solicitud.asignatura, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 6),
                        Text(fechaStr, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                        const SizedBox(width: 16),
                        Icon(Icons.people, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 6),
                        Text('${solicitud.nAsistentes} personas', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(statusText, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: statusColor)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAvailableLabs() {
    if (isLoadingLabs) {
      return Container(
        height: 200,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (availableLabs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.domain_disabled, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text('No hay laboratorios disponibles', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: availableLabs.take(5).map((lab) {
          return Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[200]!))),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFF4FC3C3).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.domain, color: Color(0xFF4FC3C3)),
              ),
              title: Text(lab.nombreLaboratorio, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
              subtitle: Text('Capacidad: ${lab.capacidad} personas • ${lab.ubicacion}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Text('Disponible', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.green)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 16),
          Text('© 2025 AccesLab — Universidad Cooperativa de Colombia', style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('"Automatizando la gestión, simplificando la ciencia."', style: TextStyle(fontSize: 11, color: Colors.grey[500], fontStyle: FontStyle.italic), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}