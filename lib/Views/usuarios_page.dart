import 'package:flutter/material.dart';

void main() {
  runApp(const AccesLabApp());
}

class AccesLabApp extends StatelessWidget {
  const AccesLabApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Usuarios - AccesLab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2C3E50),
        fontFamily: 'Roboto',
      ),
      home: const UsuariosPage(),
    );
  }
}

class UsuariosPage extends StatefulWidget {
  const UsuariosPage({Key? key}) : super(key: key);

  @override
  State<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends State<UsuariosPage> {
  // Simular rol del usuario actual (vendría de tu API Django)
  final String currentUserRole = "Administrador"; // Cambiar a "Técnico", "Estudiante"
  final String currentUserId = "5"; // ID del usuario logueado
  
  bool _isCardView = false;
  String _searchQuery = "";
  String _filterRol = "Todos";
  String _filterEstado = "Todos";
  String _filterPrograma = "Todos";

  // Datos simulados (vendrían de tu API Django)
  final List<Map<String, dynamic>> _usuarios = [
    {
      'id': '1',
      'nombre': 'Kate Mendoza',
      'email': 'kate.mendoza@ucc.edu.co',
      'rol': 'Estudiante',
      'programa': 'Ingeniería de Sistemas',
      'estado': 'Activo',
      'documento': '1098765432',
      'telefono': '320-555-0101',
      'fecha_registro': '2024-01-15',
      'ultimo_acceso': '2025-10-28 09:30',
      'avatar': 'https://ui-avatars.com/api/?name=Kate+Mendoza&background=4FC3C3&color=fff',
      'reservas_totales': 12,
      'prestamos_activos': 2,
    },
    {
      'id': '2',
      'nombre': 'Carlos Rodríguez',
      'email': 'carlos.rodriguez@ucc.edu.co',
      'rol': 'Profesor',
      'programa': 'Facultad de Ciencias',
      'estado': 'Activo',
      'documento': '79654321',
      'telefono': '320-555-0102',
      'fecha_registro': '2023-08-20',
      'ultimo_acceso': '2025-10-27 15:45',
      'avatar': 'https://ui-avatars.com/api/?name=Carlos+Rodriguez&background=2C3E50&color=fff',
      'reservas_totales': 45,
      'prestamos_activos': 0,
    },
    {
      'id': '3',
      'nombre': 'Ana Jiménez',
      'email': 'ana.jimenez@ucc.edu.co',
      'rol': 'Técnico',
      'programa': 'Laboratorio de Biología',
      'estado': 'Activo',
      'documento': '52987654',
      'telefono': '320-555-0103',
      'fecha_registro': '2023-02-10',
      'ultimo_acceso': '2025-10-28 08:15',
      'avatar': 'https://ui-avatars.com/api/?name=Ana+Jimenez&background=4FC3C3&color=fff',
      'reservas_totales': 8,
      'prestamos_activos': 1,
    },
    {
      'id': '4',
      'nombre': 'Pedro Ramírez',
      'email': 'pedro.ramirez@ucc.edu.co',
      'rol': 'Administrador',
      'programa': 'Sistemas',
      'estado': 'Activo',
      'documento': '80123456',
      'telefono': '320-555-0104',
      'fecha_registro': '2022-09-01',
      'ultimo_acceso': '2025-10-28 10:00',
      'avatar': 'https://ui-avatars.com/api/?name=Pedro+Ramirez&background=2C3E50&color=fff',
      'reservas_totales': 3,
      'prestamos_activos': 0,
    },
    {
      'id': '5',
      'nombre': 'María García',
      'email': 'maria.garcia@ucc.edu.co',
      'rol': 'Estudiante',
      'programa': 'Ingeniería Química',
      'estado': 'Activo',
      'documento': '1087654321',
      'telefono': '320-555-0105',
      'fecha_registro': '2024-03-05',
      'ultimo_acceso': '2025-10-26 14:20',
      'avatar': 'https://ui-avatars.com/api/?name=Maria+Garcia&background=4FC3C3&color=fff',
      'reservas_totales': 7,
      'prestamos_activos': 1,
    },
    {
      'id': '6',
      'nombre': 'Luis Vargas',
      'email': 'luis.vargas@ucc.edu.co',
      'rol': 'Profesor',
      'programa': 'Facultad de Ingeniería',
      'estado': 'Inactivo',
      'documento': '79321654',
      'telefono': '320-555-0106',
      'fecha_registro': '2023-05-12',
      'ultimo_acceso': '2025-09-15 11:30',
      'avatar': 'https://ui-avatars.com/api/?name=Luis+Vargas&background=999999&color=fff',
      'reservas_totales': 23,
      'prestamos_activos': 0,
    },
    {
      'id': '7',
      'nombre': 'Sandra Torres',
      'email': 'sandra.torres@ucc.edu.co',
      'rol': 'Estudiante',
      'programa': 'Ingeniería de Sistemas',
      'estado': 'Pendiente',
      'documento': '1097654321',
      'telefono': '320-555-0107',
      'fecha_registro': '2025-10-20',
      'ultimo_acceso': '2025-10-28 07:45',
      'avatar': 'https://ui-avatars.com/api/?name=Sandra+Torres&background=FFA500&color=fff',
      'reservas_totales': 0,
      'prestamos_activos': 0,
    },
    {
      'id': '8',
      'nombre': 'Miguel Ángel Soto',
      'email': 'miguel.soto@ucc.edu.co',
      'rol': 'Estudiante',
      'programa': 'Biología',
      'estado': 'Suspendido',
      'documento': '1088765432',
      'telefono': '320-555-0108',
      'fecha_registro': '2024-06-15',
      'ultimo_acceso': '2025-08-10 16:20',
      'avatar': 'https://ui-avatars.com/api/?name=Miguel+Soto&background=DC3545&color=fff',
      'reservas_totales': 5,
      'prestamos_activos': 0,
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
            
            // ESTADÍSTICAS RÁPIDAS
            _buildQuickStats(),
            const SizedBox(height: 24),
            
            // CONTENIDO (Tabla o Cards)
            Expanded(
              child: _isCardView ? _buildCardView() : _buildTableView(),
            ),
          ],
        ),
      ),
      floatingActionButton: _canManageUsers()
          ? FloatingActionButton.extended(
              onPressed: () => _showUserFormDialog(context, null),
              backgroundColor: const Color(0xFF4FC3C3),
              icon: const Icon(Icons.person_add),
              label: const Text('Nuevo Usuario'),
            )
          : null,
    );
  }

  bool _canManageUsers() {
    return currentUserRole == "Administrador" || currentUserRole == "Técnico";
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
            Icons.people,
            color: Color(0xFF4FC3C3),
            size: 32,
          ),
        ),
        const SizedBox(width: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gestión de Usuarios',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            Text(
              'Administra las cuentas del sistema AccesLab',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ],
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
      child: Column(
        children: [
          Row(
            children: [
              // Buscador
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o correo...',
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
              
              // Toggle vista
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    _buildViewToggle(Icons.table_rows, !_isCardView, false),
                    _buildViewToggle(Icons.grid_view, _isCardView, true),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Filtros
          Row(
            children: [
              const Icon(Icons.filter_list, size: 18, color: Color(0xFF4FC3C3)),
              const SizedBox(width: 8),
              const Text(
                'Filtros:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(width: 16),
              
              _buildFilterDropdown('Rol', _filterRol, [
                'Todos',
                'Administrador',
                'Técnico',
                'Profesor',
                'Estudiante'
              ], (value) => setState(() => _filterRol = value!)),
              
              const SizedBox(width: 12),
              
              _buildFilterDropdown('Estado', _filterEstado, [
                'Todos',
                'Activo',
                'Inactivo',
                'Pendiente',
                'Suspendido'
              ], (value) => setState(() => _filterEstado = value!)),
              
              const SizedBox(width: 12),
              
              _buildFilterDropdown('Programa', _filterPrograma, [
                'Todos',
                'Ingeniería de Sistemas',
                'Ingeniería Química',
                'Biología',
                'Facultad de Ciencias'
              ], (value) => setState(() => _filterPrograma = value!)),
              
              const Spacer(),
              
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _filterRol = "Todos";
                    _filterEstado = "Todos";
                    _filterPrograma = "Todos";
                    _searchQuery = "";
                  });
                },
                icon: const Icon(Icons.clear, size: 16),
                label: const Text('Limpiar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggle(IconData icon, bool isActive, bool isCard) {
    return InkWell(
      onTap: () {
        setState(() {
          _isCardView = isCard;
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

  Widget _buildFilterDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[50],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox(),
            items: items.map((item) {
              return DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 13)));
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    final filteredUsers = _getFilteredUsers();
    return Row(
      children: [
        _buildStatCard(
          'Total Usuarios',
          filteredUsers.length.toString(),
          Icons.people,
          const Color(0xFF4FC3C3),
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Activos',
          filteredUsers.where((u) => u['estado'] == 'Activo').length.toString(),
          Icons.check_circle,
          Colors.green,
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Pendientes',
          filteredUsers.where((u) => u['estado'] == 'Pendiente').length.toString(),
          Icons.pending,
          Colors.orange,
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Suspendidos',
          filteredUsers.where((u) => u['estado'] == 'Suspendido').length.toString(),
          Icons.block,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                Text(
                  label,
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
    );
  }

  List<Map<String, dynamic>> _getFilteredUsers() {
    return _usuarios.where((user) {
      final matchesSearch = _searchQuery.isEmpty ||
          user['nombre'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          user['email'].toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesRol = _filterRol == "Todos" || user['rol'] == _filterRol;
      final matchesEstado = _filterEstado == "Todos" || user['estado'] == _filterEstado;
      final matchesPrograma = _filterPrograma == "Todos" || user['programa'] == _filterPrograma;
      
      return matchesSearch && matchesRol && matchesEstado && matchesPrograma;
    }).toList();
  }

  Widget _buildTableView() {
    final filteredUsers = _getFilteredUsers();
    
    if (filteredUsers.isEmpty) {
      return _buildEmptyState();
    }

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
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                _buildTableHeader('Usuario', flex: 3),
                _buildTableHeader('Correo', flex: 3),
                _buildTableHeader('Rol', flex: 2),
                _buildTableHeader('Programa', flex: 3),
                _buildTableHeader('Estado', flex: 2),
                _buildTableHeader('Acciones', flex: 2),
              ],
            ),
          ),
          const Divider(height: 1),
          
          // Rows
          Expanded(
            child: ListView.builder(
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) {
                return _buildTableRow(filteredUsers[index]);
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

  Widget _buildTableRow(Map<String, dynamic> user) {
    return InkWell(
      onTap: () => _showUserProfile(context, user),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          children: [
            // Usuario (avatar + nombre)
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(user['avatar']),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      user['nombre'],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            
            // Correo
            Expanded(
              flex: 3,
              child: Text(
                user['email'],
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            // Rol
            Expanded(
              flex: 2,
              child: _buildRolChip(user['rol']),
            ),
            
            // Programa
            Expanded(
              flex: 3,
              child: Text(
                user['programa'],
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            // Estado
            Expanded(
              flex: 2,
              child: _buildEstadoChip(user['estado']),
            ),
            
            // Acciones
            Expanded(
              flex: 2,
              child: _buildActions(user),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardView() {
    final filteredUsers = _getFilteredUsers();
    
    if (filteredUsers.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: filteredUsers.length,
      itemBuilder: (context, index) {
        return _buildUserCard(filteredUsers[index]);
      },
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    return InkWell(
      onTap: () => _showUserProfile(context, user),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar y estado
            Stack(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: NetworkImage(user['avatar']),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _getEstadoColor(user['estado']),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(
                      _getEstadoIcon(user['estado']),
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Nombre
            Text(
              user['nombre'],
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            
            // Email
            Text(
              user['email'],
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            
            // Rol y programa
            _buildRolChip(user['rol']),
            const SizedBox(height: 8),
            Text(
              user['programa'],
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            
            // Acciones
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.visibility, size: 20),
                  color: const Color(0xFF4FC3C3),
                  onPressed: () => _showUserProfile(context, user),
                  tooltip: 'Ver perfil',
                ),
                if (_canManageUsers()) ...[
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    color: Colors.blue,
                    onPressed: () => _showUserFormDialog(context, user),
                    tooltip: 'Editar',
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert, size: 20),
                    color: Colors.grey,
                    onPressed: () => _showMoreOptions(context, user),
                    tooltip: 'Más opciones',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRolChip(String rol) {
    Color color;
    switch (rol) {
      case 'Administrador':
        color = const Color(0xFF2C3E50);
        break;
      case 'Técnico':
        color = Colors.blue;
        break;
      case 'Profesor':
        color = Colors.purple;
        break;
      default:
        color = const Color(0xFF4FC3C3);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        rol,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildEstadoChip(String estado) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getEstadoColor(estado).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getEstadoIcon(estado),
            size: 12,
            color: _getEstadoColor(estado),
          ),
          const SizedBox(width: 4),
          Text(
            estado,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _getEstadoColor(estado),
            ),
          ),
        ],
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'Activo':
        return Colors.green;
      case 'Inactivo':
        return Colors.grey;
      case 'Pendiente':
        return Colors.orange;
      case 'Suspendido':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado) {
      case 'Activo':
        return Icons.check_circle;
      case 'Inactivo':
        return Icons.cancel;
      case 'Pendiente':
        return Icons.pending;
      case 'Suspendido':
        return Icons.block;
      default:
        return Icons.help;
    }
  }

  Widget _buildActions(Map<String, dynamic> user) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.visibility_outlined, size: 20),
          color: const Color(0xFF4FC3C3),
          tooltip: 'Ver perfil',
                    onPressed: () => _showUserProfile(context, user),
        ),
        if (_canManageUsers()) ...[
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            color: Colors.blue,
            tooltip: 'Editar usuario',
            onPressed: () => _showUserFormDialog(context, user),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, size: 20),
            color: Colors.grey,
            tooltip: 'Más opciones',
            onPressed: () => _showMoreOptions(context, user),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_search, size: 80, color: Colors.grey),
          const SizedBox(height: 12),
          const Text(
            'No se encontraron usuarios',
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 6),
          Text(
            'Prueba ajustando los filtros o busca por otro nombre',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 💠 PERFIL DETALLADO DEL USUARIO
  // ============================================================
  void _showUserProfile(BuildContext context, Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(user['avatar']),
              ),
              const SizedBox(height: 16),
              Text(
                user['nombre'],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user['email'],
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              _buildRolChip(user['rol']),
              const SizedBox(height: 16),
              Divider(color: Colors.grey[300]),
              const SizedBox(height: 16),
              _buildProfileDetailRow('Programa', user['programa']),
              _buildProfileDetailRow('Documento', user['documento']),
              _buildProfileDetailRow('Teléfono', user['telefono']),
              _buildProfileDetailRow('Estado', user['estado']),
              _buildProfileDetailRow('Fecha de registro', user['fecha_registro']),
              _buildProfileDetailRow('Último acceso', user['ultimo_acceso']),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildProfileStat(
                    Icons.assignment,
                    'Reservas',
                    user['reservas_totales'].toString(),
                  ),
                  const SizedBox(width: 24),
                  _buildProfileStat(
                    Icons.inventory_2,
                    'Préstamos activos',
                    user['prestamos_activos'].toString(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FC3C3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14),
                ),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
                label: const Text(
                  'Cerrar',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF4FC3C3), size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }

  // ============================================================
  // 🧾 FORMULARIO CREAR / EDITAR USUARIO
  // ============================================================
  void _showUserFormDialog(BuildContext context, Map<String, dynamic>? user) {
    final isEditing = user != null;
    final TextEditingController nombreCtrl =
        TextEditingController(text: user?['nombre'] ?? '');
    final TextEditingController emailCtrl =
        TextEditingController(text: user?['email'] ?? '');
    final TextEditingController programaCtrl =
        TextEditingController(text: user?['programa'] ?? '');
    final TextEditingController documentoCtrl =
        TextEditingController(text: user?['documento'] ?? '');
    final TextEditingController telefonoCtrl =
        TextEditingController(text: user?['telefono'] ?? '');
    String rol = user?['rol'] ?? 'Estudiante';
    String estado = user?['estado'] ?? 'Activo';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? 'Editar Usuario' : 'Nuevo Usuario',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre completo'),
              ),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Correo electrónico'),
              ),
              TextField(
                controller: programaCtrl,
                decoration: const InputDecoration(labelText: 'Programa'),
              ),
              TextField(
                controller: documentoCtrl,
                decoration: const InputDecoration(labelText: 'Documento'),
              ),
              TextField(
                controller: telefonoCtrl,
                decoration: const InputDecoration(labelText: 'Teléfono'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: rol,
                decoration: const InputDecoration(labelText: 'Rol'),
                items: ['Administrador', 'Técnico', 'Profesor', 'Estudiante']
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => rol = v!,
              ),
              DropdownButtonFormField<String>(
                value: estado,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: ['Activo', 'Inactivo', 'Pendiente', 'Suspendido']
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => estado = v!,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4FC3C3),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEditing
                              ? 'Usuario actualizado correctamente'
                              : 'Usuario creado correctamente'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: const Text(
                      'Guardar',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ⚙️ OPCIONES AVANZADAS (Cambiar estado, eliminar, etc.)
  // ============================================================
  void _showMoreOptions(BuildContext context, Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acciones para ${user['nombre']}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.lock_reset, color: Colors.blue),
              title: const Text('Restablecer contraseña'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Contraseña restablecida para ${user['nombre']}')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.toggle_on, color: Colors.green),
              title: const Text('Cambiar estado'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  user['estado'] =
                      user['estado'] == 'Activo' ? 'Suspendido' : 'Activo';
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Eliminar usuario'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _usuarios.remove(user);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Usuario eliminado: ${user['nombre']}')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
