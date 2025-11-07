import 'package:flutter/material.dart';
import 'package:login/Views/reportes_pages.dart';
import 'package:login/Views/usuarios_page.dart';
import 'package:login/Views/reservas_page.dart';
import 'package:login/Views/laboratorios_page.dart';
import 'package:login/Views/objetos_page.dart';
import 'package:login/Views/configuracion_pages.dart';
import 'package:login/Views/login_page.dart';

void main() {
  runApp(const AccesLabApp());
}

class AccesLabApp extends StatelessWidget {
  const AccesLabApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AccesLab - UCC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2C3E50),
        fontFamily: 'Roboto',
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  
  // Simular datos del usuario (vendrían de tu API Django)
  final String userName = "Kate Mendoza";
  final String userRole = "Solicitante";
  final String userProgram = "Ingeniería de Sistemas";
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // SIDEBAR
          _buildSidebar(),
          
          // CONTENIDO PRINCIPAL
          Expanded(
            child: Column(
              children: [
                // HEADER
                _buildHeader(),
                
                // CONTENIDO DINÁMICO
                Expanded(
                  child: _buildMainContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SIDEBAR DE NAVEGACIÓN
  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: const Color(0xFF2C3E50),
      child: Column(
        children: [
          // Logo AccesLab
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4FC3C3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.science,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AccesLab',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Gestión inteligente',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          
          // Menú de navegación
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
          
          // Footer del sidebar
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    Icon(Icons.domain, color: Colors.white70, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Universidad\nCooperativa\nde Colombia',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                          height: 1.2,
                        ),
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
        border: isSelected
            ? Border.all(color: const Color(0xFF4FC3C3), width: 1)
            : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? const Color(0xFF4FC3C3) : Colors.white70,
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });

          if (index == 1) { // Navegar a Reservas
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ReservasPage()),
            );
          } else if (index == 2) { // Navegar a Laboratorios
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LaboratoriosPage()),
            );
          } else if (index == 3) { // Navegar a Objetos
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const ObjetosPage()),
            );
          } else if (index == 4) { // Navegar a usuarios
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const UsuariosPage()),
            );
          } else if (index == 5) { // Navegar a Reportes
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const ReportesPage()),
            );
          } else {
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const ConfiguracionPage()),
            );
          }
        },
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  // HEADER SUPERIOR
  Widget _buildHeader() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          // Información del usuario
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bienvenida,',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4FC3C3).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$userRole — $userProgram',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF2C3E50),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Iconos de acción rápida
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF2C3E50)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ConfiguracionPage()),
              );
            },
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF2C3E50)),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Cerrar sesión'),
                  content: const Text('¿Estás segura de que quieres cerrar sesión?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginPage()),
                          (route) => false,
                        );
                      },
                      child: const Text('Cerrar sesión'),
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
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              icon,
              color: const Color(0xFF2C3E50),
              size: 22,
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  badgeCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // CONTENIDO PRINCIPAL - DASHBOARD PARA SOLICITANTE
  Widget _buildMainContent() {
    return Container(
      color: Colors.grey[100],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BLOQUE 1: Mis Reservas Activas
            _buildSectionTitle('Mis Reservas Activas', Icons.event_available),
            const SizedBox(height: 16),
            _buildActiveReservations(),
            
            const SizedBox(height: 32),
            
            // BLOQUE 2: Reservar un laboratorio
            _buildQuickAction(),
            
            const SizedBox(height: 32),
            
            // BLOQUE 3: Historial de solicitudes
            _buildSectionTitle('Historial de Solicitudes', Icons.history),
            const SizedBox(height: 16),
            _buildRequestHistory(),
            
            const SizedBox(height: 32),
            
            // Footer
            _buildFooter(),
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
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveReservations() {
    // Simulación de datos (vendrían de tu API Django)
    final reservations = [
      {
        'lab': 'Laboratorio de Química 301',
        'date': '26 Oct 2025',
        'time': '14:00 - 16:00',
        'status': 'Aprobada',
        'statusColor': Colors.green,
      },
      {
        'lab': 'Laboratorio de Física 205',
        'date': '28 Oct 2025',
        'time': '10:00 - 12:00',
        'status': 'Pendiente',
        'statusColor': Colors.orange,
      },
    ];

    return Column(
      children: reservations.map((reservation) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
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
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF4FC3C3).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.science,
                  color: Color(0xFF4FC3C3),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reservation['lab'] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          reservation['date'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          reservation['time'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: (reservation['statusColor'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  reservation['status'] as String,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: reservation['statusColor'] as Color,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              PopupMenuButton(
                icon: const Icon(Icons.more_vert, color: Color(0xFF2C3E50)),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'details',
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 18),
                        SizedBox(width: 8),
                        Text('Ver detalles'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'cancel',
                    child: Row(
                      children: [
                        Icon(Icons.cancel_outlined, size: 18, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Cancelar', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuickAction() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4FC3C3), Color(0xFF3A9D9D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4FC3C3).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.add_circle_outline,
              color: Colors.white,
              size: 48,
            ),
          ),
          const SizedBox(width: 24),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reservar un Laboratorio',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Crea una nueva solicitud de reserva en pocos pasos',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReservasPage()),
            );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF4FC3C3),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: const Row(
              children: [
                Text(
                  'Crear Solicitud',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestHistory() {
    final history = [
      {'lab': 'Lab. Biología 101', 'date': '20 Oct 2025', 'status': 'Completada', 'color': Colors.blue},
      {'lab': 'Lab. Química 301', 'date': '15 Oct 2025', 'status': 'Completada', 'color': Colors.blue},
      {'lab': 'Lab. Física 205', 'date': '10 Oct 2025', 'status': 'Cancelada', 'color': Colors.red},
      {'lab': 'Lab. Informática 402', 'date': '05 Oct 2025', 'status': 'Completada', 'color': Colors.blue},
      {'lab': 'Lab. Química 302', 'date': '01 Oct 2025', 'status': 'Completada', 'color': Colors.blue},
    ];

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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Text(
                  'Últimas 5 solicitudes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_list, size: 18),
                  label: const Text('Filtrar'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...history.map((item) {
            return ListTile(
              leading: Icon(
                Icons.science_outlined,
                color: item['color'] as Color,
              ),
              title: Text(
                item['lab'] as String,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2C3E50),
                ),
              ),
              subtitle: Text(item['date'] as String),
              trailing: Chip(
                label: Text(
                  item['status'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    color: item['color'] as Color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: (item['color'] as Color).withOpacity(0.1),
                side: BorderSide.none,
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
          Text(
            '© 2025 AccesLab — Proyecto de Ingeniería de Sistemas, Universidad Cooperativa de Colombia',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            '"Automatizando la gestión, simplificando la ciencia."',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[500],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}