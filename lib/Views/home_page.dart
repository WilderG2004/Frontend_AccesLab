import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:login/Views/reportes_pages.dart';
import 'package:login/Views/usuarios_page.dart';
import 'package:login/Views/reservas_page.dart';
import 'package:login/Views/laboratorios_page.dart';
import 'package:login/Views/objetos_page.dart';
import 'package:login/Views/configuracion_pages.dart';
import 'package:login/Providers/auth_provider.dart';
import 'package:login/models/usuario_model.dart';
import 'package:login/models/reservas_model.dart';
import 'package:login/models/maestro_model.dart';
import 'package:login/service/maestro_service.dart';
import 'package:login/service/reservas_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final MaestrosService _maestroService = MaestrosService();
  final ReservasService _reservasService = ReservasService();

  Usuario? usuario;
  
  int totalSolicitudesPendientes = 0;
  int totalSolicitudesAprobadas = 0;
  int totalSolicitudesRechazadas = 0;
  int totalLaboratorios = 0;
  int totalObjetos = 0;
  
  List<Solicitud> recentRequests = [];
  List<Solicitud> pendingRequests = [];
  
  bool isLoadingStats = true;
  bool isLoadingRequests = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(Duration.zero, () {
        if (mounted) {
          _loadUserData();
          _loadDashboardData();
        }
      });
    });
  }

  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (mounted) {
      setState(() {
        usuario = authProvider.usuario;
      });
      print('✅ Usuario cargado: ${usuario?.nombreCompleto}');
    }
  }

  Future<void> _loadDashboardData() async {
    print('🔄 Iniciando carga de datos del dashboard...');
    
    if (!mounted) return;
    
    setState(() {
      isLoadingStats = true;
      isLoadingRequests = true;
      errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.accessToken;
      
      print('🔑 Token: ${token != null ? "Presente" : "Ausente"}');
      
      if (token == null) {
        throw Exception('No hay token de autenticación');
      }

      print('📡 Cargando solicitudes...');
      final allSolicitudes = await _reservasService.getSolicitudes(token);
      print('✅ Solicitudes cargadas: ${allSolicitudes.length}');

      print('📡 Cargando laboratorios...');
      final labs = await _maestroService.getLaboratorios(token);
      print('✅ Laboratorios cargados: ${labs.length}');

      print('📡 Cargando objetos...');
      final objetos = await _maestroService.getObjetos(token);
      print('✅ Objetos cargados: ${objetos.length}');

      allSolicitudes.sort((a, b) => b.fechaSolicitud.compareTo(a.fechaSolicitud));

      final pending = allSolicitudes.where((s) {
        final estadoId = s.estadoId ?? s.estado?.estadoId;
        return estadoId == 1;
      }).toList();

      print('📊 Estadísticas calculadas:');
      print('   - Pendientes: ${pending.length}');
      print('   - Aprobadas: ${allSolicitudes.where((s) => (s.estadoId ?? s.estado?.estadoId) == 2).length}');
      print('   - Rechazadas: ${allSolicitudes.where((s) => (s.estadoId ?? s.estado?.estadoId) == 3).length}');

      if (mounted) {
        setState(() {
          totalSolicitudesPendientes = pending.length;
          totalSolicitudesAprobadas = allSolicitudes.where((s) {
            final estadoId = s.estadoId ?? s.estado?.estadoId;
            return estadoId == 2;
          }).length;
          totalSolicitudesRechazadas = allSolicitudes.where((s) {
            final estadoId = s.estadoId ?? s.estado?.estadoId;
            return estadoId == 3;
          }).length;
          totalLaboratorios = labs.length;
          totalObjetos = objetos.length;

          pendingRequests = pending.take(5).toList();
          recentRequests = allSolicitudes.take(10).toList();

          isLoadingStats = false;
          isLoadingRequests = false;
          errorMessage = null;
        });
        print('✅ Dashboard cargado exitosamente');
      }
    } catch (e, stackTrace) {
      print('❌ ERROR al cargar dashboard: $e');
      print('📜 Stack trace: $stackTrace');
      
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          isLoadingStats = false;
          isLoadingRequests = false;
        });
      }
    }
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

  Widget _getCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return const ReservasPage();
      case 2:
        return const LaboratoriosPage();
      case 3:
        return const ObjetosPage();
      case 4:
        return const UsuariosPage();
      case 5:
        return const ReportesPage();
      case 6:
        return const ConfiguracionPage();
      default:
        return _buildDashboardContent();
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
                  // ✅ CAMBIO CRÍTICO: Envolver con Consumer para propagar el Provider
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return Container(
                        color: Colors.grey[100],
                        child: _getCurrentPage(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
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
                      Text('Panel Administrativo', style: TextStyle(color: Colors.white70, fontSize: 11)),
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
                _buildMenuItem(1, Icons.book_online, 'Reservas'),
                _buildMenuItem(2, Icons.domain, 'Laboratorios'),
                _buildMenuItem(3, Icons.inventory_2, 'Objetos'),
                _buildMenuItem(4, Icons.people, 'Usuarios'),
                _buildMenuItem(5, Icons.bar_chart, 'Reportes'),
                const SizedBox(height: 20),
                _buildMenuItem(6, Icons.settings, 'Configuración'),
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
                      const Icon(Icons.admin_panel_settings, color: Colors.white70, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          usuario?.rolDisplay ?? 'Administrador',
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
    final String userName = usuario?.nombreCompleto ?? 'Administrador';
    final String userRole = usuario?.rolDisplay ?? 'Administrador';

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
                usuario?.iniciales ?? 'AD',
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
                        userName,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4FC3C3).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.admin_panel_settings, size: 14, color: Color(0xFF2C3E50)),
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
          
          if (totalSolicitudesPendientes > 0)
            _buildHeaderIcon(Icons.notifications_active, totalSolicitudesPendientes),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF2C3E50)),
            onPressed: _refreshData,
            tooltip: 'Actualizar datos',
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF2C3E50)),
            onPressed: () => setState(() => _selectedIndex = 6),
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

  Widget _buildHeaderIcon(IconData icon, int badgeCount) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
      child: Stack(
        children: [
          Center(child: Icon(icon, color: const Color(0xFF2C3E50), size: 22)),
          if (badgeCount > 0)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  badgeCount > 99 ? '99+' : badgeCount.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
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
            const Text('Error al cargar datos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                errorMessage!,
                style: const TextStyle(fontSize: 14, color: Colors.red),
                textAlign: TextAlign.center,
              ),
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
            _buildStatsCards(),
            const SizedBox(height: 32),
            _buildSectionTitle('Solicitudes Pendientes', Icons.pending_actions),
            const SizedBox(height: 16),
            _buildPendingRequests(),
            const SizedBox(height: 32),
            _buildQuickActions(),
            const SizedBox(height: 32),
            _buildSectionTitle('Actividad Reciente', Icons.history),
            const SizedBox(height: 16),
            _buildRequestHistory(),
            const SizedBox(height: 32),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    if (isLoadingStats) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Cargando estadísticas...', style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatCard('Pendientes', totalSolicitudesPendientes.toString(), Icons.hourglass_empty, Colors.orange, () => setState(() => _selectedIndex = 1)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard('Aprobadas', totalSolicitudesAprobadas.toString(), Icons.check_circle, Colors.green, () => setState(() => _selectedIndex = 1)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard('Laboratorios', totalLaboratorios.toString(), Icons.domain, const Color(0xFF4FC3C3), () => setState(() => _selectedIndex = 2)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard('Objetos', totalObjetos.toString(), Icons.inventory_2, const Color(0xFF5DADE2), () => setState(() => _selectedIndex = 3)),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: color, size: 28),
                ),
                Icon(Icons.arrow_forward, color: Colors.grey[400], size: 20),
              ],
            ),
            const SizedBox(height: 16),
            Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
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

  Widget _buildPendingRequests() {
    if (isLoadingRequests) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Cargando solicitudes...', style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ),
      );
    }

    if (pendingRequests.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text('¡Todo al día! No hay solicitudes pendientes', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            ],
          ),
        ),
      );
    }

    return Column(
      children: pendingRequests.map((solicitud) {
        final fechaStr = '${solicitud.fechaSolicitud.day}/${solicitud.fechaSolicitud.month}/${solicitud.fechaSolicitud.year}';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.3), width: 2),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.pending_actions, color: Colors.orange, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(solicitud.laboratorioNombre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                    const SizedBox(height: 4),
                    Text(solicitud.asignatura, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.person, size: 14, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(solicitud.usuario?.nombreCompleto ?? 'Usuario #${solicitud.usuarioId}', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                        const SizedBox(width: 12),
                        Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(fechaStr, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => setState(() => _selectedIndex = 1),
                icon: const Icon(Icons.visibility, size: 18),
                label: const Text('Revisar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FC3C3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard('Nueva Reserva', 'Crear solicitud manual', Icons.add_circle_outline, const Color(0xFF4FC3C3), () => setState(() => _selectedIndex = 1)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildActionCard('Gestionar Labs', 'Ver y editar laboratorios', Icons.domain, const Color(0xFF5DADE2), () => setState(() => _selectedIndex = 2)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildActionCard('Ver Reportes', 'Análisis y estadísticas', Icons.bar_chart, const Color(0xFF9B59B6), () => setState(() => _selectedIndex = 5)),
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

  Widget _buildRequestHistory() {
    if (isLoadingRequests) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Cargando historial...', style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ),
      );
    }

    if (recentRequests.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text('No hay actividad reciente', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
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
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Text('Últimas solicitudes procesadas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() => _selectedIndex = 1),
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Ver todas'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...recentRequests.take(10).map((solicitud) {
            final estadoId = solicitud.estadoId ?? solicitud.estado?.estadoId ?? 0;
            Color statusColor;
            String statusText;
            IconData statusIcon;
            
            switch (estadoId) {
              case 1:
                statusColor = Colors.orange;
                statusText = 'Pendiente';
                statusIcon = Icons.pending;
                break;
              case 2:
                statusColor = Colors.green;
                statusText = 'Aprobada';
                statusIcon = Icons.check_circle;
                break;
              case 3:
                statusColor = Colors.red;
                statusText = 'Rechazada';
                statusIcon = Icons.cancel;
                break;
              default:
                statusColor = Colors.grey;
                statusText = 'Desconocido';
                statusIcon = Icons.help;
            }

            final fechaStr = '${solicitud.fechaSolicitud.day}/${solicitud.fechaSolicitud.month}/${solicitud.fechaSolicitud.year}';

            return Container(
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[200]!))),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(statusIcon, color: statusColor, size: 24),
                ),
                title: Text(solicitud.laboratorioNombre, style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF2C3E50))),
                subtitle: Text('${solicitud.asignatura} • ${solicitud.usuario?.nombreCompleto ?? "Usuario"} • $fechaStr', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                trailing: Chip(
                  label: Text(statusText, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w600)),
                  backgroundColor: statusColor.withOpacity(0.1),
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onTap: () => setState(() => _selectedIndex = 1),
              ),
            );
          }).toList(),
        ],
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