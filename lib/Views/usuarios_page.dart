import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:login/Providers/auth_provider.dart';
import 'package:login/service/usuario_service.dart';
import 'package:login/service/maestro_service.dart';
import 'package:login/models/usuario_model.dart';
import 'package:login/models/maestro_model.dart';

class UsuariosPage extends StatefulWidget {
  const UsuariosPage({Key? key}) : super(key: key);

  @override
  State<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends State<UsuariosPage> {
  final UsuarioService _usuarioService = UsuarioService();
  final MaestrosService _maestrosService = MaestrosService();

  List<Usuario> _usuarios = [];
  List<Rol> _roles = [];
  List<TipoIdentificacion> _tiposId = [];
  List<TipoSolicitante> _tiposSolicitante = [];
  List<Programa> _programas = [];

  bool _isLoading = false;
  bool _loadingCatalogos = false;
  String? _errorMessage;

  bool _isCardView = false;
  String _searchQuery = "";
  int? _filterRolId;
  String _filterEstado = "Todos";

  @override
  void initState() {
    super.initState();
    _cargarDatos();
    
    // 🔥 DEBUG: Verificar roles después de cargar
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        print('=== ROLES DISPONIBLES EN EL SISTEMA ===');
        for (var rol in _roles) {
          print('Rol ID: ${rol.rolId} - Nombre: ${rol.nombreRol}');
        }
        print('=====================================');
      }
    });
  }

  // ============================================
  // CARGAR DATOS INICIALES
  // ============================================
  Future<void> _cargarDatos() async {
    await Future.wait([
      _cargarUsuarios(),
      _cargarCatalogos(),
    ]);
  }

  Future<void> _cargarUsuarios() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.accessToken == null) {
      setState(() => _errorMessage = 'No hay sesión activa');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final usuarios = await _usuarioService.getUsuarios(
        authProvider.accessToken!,
      );

      // 🔥 DEBUG: Imprimir información de cada usuario
      print('=== USUARIOS CARGADOS ===');
      for (var u in usuarios) {
        print('Usuario: ${u.nombreCompleto}');
        print('  - ID: ${u.id}');
        print('  - rolId: ${u.rolId}');
        print('  - rolNombre: ${u.rolNombre}');
        print('  - rolDisplay: ${u.rolDisplay}');
        print('  - esAdmin: ${u.esAdmin}');
        print('  - isAdmin: ${u.isAdmin}');
        print('---');
      }
      print('========================');

      if (mounted) {
        setState(() {
          _usuarios = usuarios;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error al cargar usuarios: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al cargar usuarios: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _cargarCatalogos() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.accessToken == null) return;

    setState(() => _loadingCatalogos = true);

    try {
      final roles = await _maestrosService.getRoles(authProvider.accessToken!);
      final tiposId = await _maestrosService.getTiposIdentificacion(authProvider.accessToken!);
      final tiposSolicitante = await _maestrosService.getTiposSolicitantes(authProvider.accessToken!);
      final programas = await _maestrosService.getProgramas(authProvider.accessToken!);

      if (mounted) {
        setState(() {
          _roles = roles;
          _tiposId = tiposId;
          _tiposSolicitante = tiposSolicitante;
          _programas = programas;
          _loadingCatalogos = false;
        });
      }
    } catch (e) {
      print('❌ Error al cargar catálogos: $e');
      if (mounted) {
        setState(() => _loadingCatalogos = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar catálogos: ${e.toString()}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // ============================================
  // FILTRADO Y BÚSQUEDA
  // ============================================
  List<Usuario> _getFilteredUsers() {
    return _usuarios.where((user) {
      final matchesSearch = _searchQuery.isEmpty ||
          user.nombreCompleto.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          user.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          user.username.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesRol = _filterRolId == null || user.rolId == _filterRolId;

      return matchesSearch && matchesRol;
    }).toList();
  }

  bool _canManageUsers() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.usuario?.esAdmin == true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildToolbar(),
            const SizedBox(height: 24),
            _buildQuickStats(),
            const SizedBox(height: 24),
            Expanded(
              child: _buildContent(),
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

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildErrorWidget();
    }

    return _isCardView ? _buildCardView() : _buildTableView();
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
          const SizedBox(height: 16),
          Text('Error', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[800])),
          const SizedBox(height: 8),
          Text(_errorMessage ?? 'Error desconocido', style: TextStyle(fontSize: 14, color: Colors.grey[600]), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _cargarUsuarios,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4FC3C3)),
          ),
        ],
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
          child: const Icon(Icons.people, color: Color(0xFF4FC3C3), size: 32),
        ),
        const SizedBox(width: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gestión de Usuarios', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
            Text('Administra las cuentas del sistema AccesLab', style: TextStyle(fontSize: 14, color: Colors.black54)),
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre, correo o usuario...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
                    filled: true,
                    fillColor: Colors.grey[50],
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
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
          Row(
            children: [
              const Icon(Icons.filter_list, size: 18, color: Color(0xFF4FC3C3)),
              const SizedBox(width: 8),
              const Text('Filtros:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(8), color: Colors.grey[50]),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Rol: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    DropdownButton<int?>(
                      value: _filterRolId,
                      underline: const SizedBox(),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Todos', style: TextStyle(fontSize: 13))),
                        ..._roles.map((rol) => DropdownMenuItem(value: rol.rolId, child: Text(rol.nombreRol, style: const TextStyle(fontSize: 13)))),
                      ],
                      onChanged: (value) => setState(() => _filterRolId = value),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _filterRolId = null;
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
      onTap: () => setState(() => _isCardView = isCard),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4FC3C3) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: isActive ? Colors.white : Colors.grey[600], size: 20),
      ),
    );
  }

  Widget _buildQuickStats() {
    final filteredUsers = _getFilteredUsers();
    
    // 🔥 DEBUG: Imprimir información de roles para diagnóstico
    print('=== DEBUG CONTEO DE ROLES ===');
    for (var u in filteredUsers) {
      print('Usuario: ${u.nombreCompleto}');
      print('  - rolId: ${u.rolId}');
      print('  - rolNombre: ${u.rolNombre}');
      print('  - rolDisplay: ${u.rolDisplay}');
      print('  - esAdmin: ${u.esAdmin}');
      print('---');
    }
    
    // 🔥 CONTAR USANDO MÚLTIPLES CRITERIOS
    final admins = filteredUsers.where((u) {
      final isAdmin = u.esAdmin || 
                      u.rolId == 1 || 
                      u.rolNombre?.toLowerCase() == 'admin' ||
                      u.rolNombre?.toLowerCase() == 'administrador' ||
                      u.rolDisplay.toLowerCase() == 'administrador';
      if (isAdmin) print('✅ Admin detectado: ${u.nombreCompleto}');
      return isAdmin;
    }).length;
    
    final docentes = filteredUsers.where((u) {
      final isDocente = u.rolId == 2 || 
                        u.rolNombre?.toLowerCase() == 'docente' ||
                        u.rolNombre?.toLowerCase() == 'profesor' ||
                        u.rolDisplay.toLowerCase() == 'docente';
      if (isDocente) print('👨‍🏫 Docente detectado: ${u.nombreCompleto}');
      return isDocente;
    }).length;
    
    final estudiantes = filteredUsers.where((u) {
      final isEstudiante = u.rolId == 3 || 
                           u.rolNombre?.toLowerCase() == 'estudiante' ||
                           u.rolDisplay.toLowerCase() == 'estudiante';
      if (isEstudiante) print('🎓 Estudiante detectado: ${u.nombreCompleto}');
      return isEstudiante;
    }).length;

    print('📊 RESUMEN:');
    print('  - Total: ${filteredUsers.length}');
    print('  - Administradores: $admins');
    print('  - Docentes: $docentes');
    print('  - Estudiantes: $estudiantes');
    print('============================');

    return Row(
      children: [
        _buildStatCard(
          'Total Usuarios', 
          filteredUsers.length.toString(), 
          Icons.people, 
          const Color(0xFF4FC3C3)
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Administradores', 
          admins.toString(), 
          Icons.admin_panel_settings, 
          Colors.purple
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Docentes', 
          docentes.toString(), 
          Icons.school, 
          Colors.blue
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Estudiantes', 
          estudiantes.toString(), 
          Icons.person, 
          Colors.green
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
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
              ],
            ),
          ],
        ),
      ),
    );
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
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
                _buildTableHeader('Usuario', flex: 3),
                _buildTableHeader('Correo', flex: 3),
                _buildTableHeader('Rol', flex: 2),
                _buildTableHeader('Teléfono', flex: 2),
                _buildTableHeader('Acciones', flex: 2),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) => _buildTableRow(filteredUsers[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String title, {int flex = 1}) {
    return Expanded(flex: flex, child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))));
  }

  Widget _buildTableRow(Usuario user) {
    return InkWell(
      onTap: () => _showUserProfile(context, user),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[200]!))),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF4FC3C3),
                    child: Text(user.iniciales, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(user.nombreCompleto, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
            Expanded(flex: 3, child: Text(user.email, style: TextStyle(fontSize: 13, color: Colors.grey[700]), overflow: TextOverflow.ellipsis)),
            Expanded(flex: 2, child: _buildRolChip(user.rolDisplay)),
            Expanded(flex: 2, child: Text(user.telefono ?? 'N/A', style: const TextStyle(fontSize: 13))),
            Expanded(flex: 2, child: _buildActions(user)),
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
        childAspectRatio: 1.3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: filteredUsers.length,
      itemBuilder: (context, index) => _buildUserCard(filteredUsers[index]),
    );
  }

  Widget _buildUserCard(Usuario user) {
    return InkWell(
      onTap: () => _showUserProfile(context, user),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFF4FC3C3),
              child: Text(user.iniciales, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            Text(user.nombreCompleto, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(user.email, style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            _buildRolChip(user.rolDisplay),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(icon: const Icon(Icons.visibility, size: 20), color: const Color(0xFF4FC3C3), onPressed: () => _showUserProfile(context, user), tooltip: 'Ver perfil'),
                if (_canManageUsers()) ...[
                  IconButton(icon: const Icon(Icons.edit, size: 20), color: Colors.blue, onPressed: () => _showUserFormDialog(context, user), tooltip: 'Editar'),
                  IconButton(icon: const Icon(Icons.more_vert, size: 20), color: Colors.grey, onPressed: () => _showMoreOptions(context, user), tooltip: 'Más opciones'),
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
    switch (rol.toLowerCase()) {
      case 'administrador':
      case 'admin':
        color = const Color(0xFF2C3E50);
        break;
      case 'docente':
      case 'profesor':
        color = Colors.blue;
        break;
      case 'estudiante':
        color = const Color(0xFF4FC3C3);
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(rol, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _buildActions(Usuario user) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(icon: const Icon(Icons.visibility_outlined, size: 20), color: const Color(0xFF4FC3C3), tooltip: 'Ver perfil', onPressed: () => _showUserProfile(context, user)),
        if (_canManageUsers()) ...[
          IconButton(icon: const Icon(Icons.edit_outlined, size: 20), color: Colors.blue, tooltip: 'Editar usuario', onPressed: () => _showUserFormDialog(context, user)),
          IconButton(icon: const Icon(Icons.more_vert, size: 20), color: Colors.grey, tooltip: 'Más opciones', onPressed: () => _showMoreOptions(context, user)),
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
          const Text('No se encontraron usuarios', style: TextStyle(fontSize: 16, color: Colors.black54)),
          const SizedBox(height: 6),
          Text('Prueba ajustando los filtros o busca por otro nombre', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        ],
      ),
    );
  }

  // ============================================
  // PERFIL DETALLADO
  // ============================================
  void _showUserProfile(BuildContext context, Usuario user) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFF4FC3C3),
                  child: Text(user.iniciales, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),
                Text(user.nombreCompleto, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                const SizedBox(height: 4),
                Text(user.email, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 4),
                Text('@${user.username}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                const SizedBox(height: 12),
                _buildRolChip(user.rolDisplay),
                const SizedBox(height: 16),
                Divider(color: Colors.grey[300]),
                const SizedBox(height: 16),
                _buildProfileDetailRow('Documento', user.tipoIdentificacion?.nombreTipoIdentificacion ?? 'N/A'),
                _buildProfileDetailRow('Teléfono', user.telefono ?? 'N/A'),
                _buildProfileDetailRow('Celular', user.numeroCelular ?? 'N/A'),
                _buildProfileDetailRow('Dirección', user.direccion ?? 'N/A'),
                _buildProfileDetailRow('Campus', user.campus ?? 'N/A'),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4FC3C3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                  label: const Text('Cerrar', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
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
          Expanded(flex: 3, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C3E50)))),
          Expanded(flex: 4, child: Text(value, style: TextStyle(color: Colors.grey[700]))),
        ],
      ),
    );
  }

  // ============================================
  // FORMULARIO CREAR/EDITAR
  // ============================================
  void _showUserFormDialog(BuildContext context, Usuario? user) {
    showDialog(
      context: context,
      builder: (context) => UserFormDialog(
        user: user,
        roles: _roles,
        tiposId: _tiposId,
        tiposSolicitante: _tiposSolicitante,
        onSaved: () {
          _cargarUsuarios();
        },
      ),
    );
  }

  // ============================================
  // MÁS OPCIONES
  // ============================================
  void _showMoreOptions(BuildContext context, Usuario user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Acciones para ${user.nombreCompleto}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2C3E50))),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Eliminar usuario'),
              onTap: () {
                Navigator.pop(context);
                _confirmarEliminar(user);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmarEliminar(Usuario user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar usuario?'),
        content: Text('¿Estás seguro de eliminar a ${user.nombreCompleto}? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _eliminarUsuario(user.id);
    }
  }

  Future<void> _eliminarUsuario(int id) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      await _usuarioService.deleteUsuario(authProvider.accessToken!, id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario eliminado correctamente'), backgroundColor: Colors.green),
        );
        _cargarUsuarios();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }
}

// ============================================
// DIÁLOGO DE FORMULARIO
// ============================================
class UserFormDialog extends StatefulWidget {
  final Usuario? user;
  final List<Rol> roles;
  final List<TipoIdentificacion> tiposId;
  final List<TipoSolicitante> tiposSolicitante;
  final VoidCallback onSaved;

  const UserFormDialog({
    Key? key,
    this.user,
    required this.roles,
    required this.tiposId,
    required this.tiposSolicitante,
    required this.onSaved,
  }) : super(key: key);

  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  final UsuarioService _usuarioService = UsuarioService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _usernameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passwordCtrl;
  late TextEditingController _nombresCtrl;
  late TextEditingController _apellido1Ctrl;
  late TextEditingController _apellido2Ctrl;
  late TextEditingController _direccionCtrl;
  late TextEditingController _telefonoCtrl;
  late TextEditingController _celularCtrl;
  late TextEditingController _campusCtrl;

  int? _rolSeleccionado;
  int? _tipoIdSeleccionado;
  int? _solicitanteSeleccionado;
  bool _isAdmin = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _usernameCtrl = TextEditingController(text: widget.user?.username ?? '');
    _emailCtrl = TextEditingController(text: widget.user?.email ?? '');
    _passwordCtrl = TextEditingController();
    _nombresCtrl = TextEditingController(text: widget.user?.nombres ?? '');
    _apellido1Ctrl = TextEditingController(text: widget.user?.apellido1 ?? '');
    _apellido2Ctrl = TextEditingController(text: widget.user?.apellido2 ?? '');
    _direccionCtrl = TextEditingController(text: widget.user?.direccion ?? '');
    _telefonoCtrl = TextEditingController(text: widget.user?.telefono ?? '');
    _celularCtrl = TextEditingController(text: widget.user?.numeroCelular ?? '');
    _campusCtrl = TextEditingController(text: widget.user?.campus ?? '');

    _rolSeleccionado = widget.user?.rolId;
    _tipoIdSeleccionado = widget.user?.tipoId;
    _solicitanteSeleccionado = widget.user?.solicitanteId;
    _isAdmin = widget.user?.esAdmin ?? false;
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nombresCtrl.dispose();
    _apellido1Ctrl.dispose();
    _apellido2Ctrl.dispose();
    _direccionCtrl.dispose();
    _telefonoCtrl.dispose();
    _celularCtrl.dispose();
    _campusCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardarUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    if (_rolSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona un rol')));
      return;
    }

    if (_tipoIdSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona un tipo de identificación')));
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() => _isLoading = true);

    try {
      if (widget.user == null) {
        // CREAR
        final request = CreateUsuarioRequest(
          username: _usernameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
          nombres: _nombresCtrl.text.trim(),
          apellido1: _apellido1Ctrl.text.trim(),
          apellido2: _apellido2Ctrl.text.trim().isEmpty ? null : _apellido2Ctrl.text.trim(),
          direccion: _direccionCtrl.text.trim().isEmpty ? null : _direccionCtrl.text.trim(),
          telefono: _telefonoCtrl.text.trim().isEmpty ? null : _telefonoCtrl.text.trim(),
          numeroCelular: _celularCtrl.text.trim().isEmpty ? null : _celularCtrl.text.trim(),
          campus: _campusCtrl.text.trim().isEmpty ? null : _campusCtrl.text.trim(),
          tipoId: _tipoIdSeleccionado!,
          solicitanteId: _solicitanteSeleccionado,
          rolId: _rolSeleccionado!,
          isAdmin: _isAdmin,
        );

        await _usuarioService.createUsuario(authProvider.accessToken!, request);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario creado correctamente'), backgroundColor: Colors.green));
          widget.onSaved();
        }
      } else {
        // ACTUALIZAR
        final request = UpdateUsuarioRequest(
          username: _usernameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim().isEmpty ? null : _passwordCtrl.text.trim(),
          nombres: _nombresCtrl.text.trim(),
          apellido1: _apellido1Ctrl.text.trim(),
          apellido2: _apellido2Ctrl.text.trim().isEmpty ? null : _apellido2Ctrl.text.trim(),
          direccion: _direccionCtrl.text.trim().isEmpty ? null : _direccionCtrl.text.trim(),
          telefono: _telefonoCtrl.text.trim().isEmpty ? null : _telefonoCtrl.text.trim(),
          numeroCelular: _celularCtrl.text.trim().isEmpty ? null : _celularCtrl.text.trim(),
          campus: _campusCtrl.text.trim().isEmpty ? null : _campusCtrl.text.trim(),
          tipoId: _tipoIdSeleccionado,
          solicitanteId: _solicitanteSeleccionado,
          rolId: _rolSeleccionado,
          isAdmin: _isAdmin,
        );

        await _usuarioService.updateUsuario(authProvider.accessToken!, widget.user!.id, request);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario actualizado correctamente'), backgroundColor: Colors.blue));
          widget.onSaved();
        }
      }
    } catch (e) {
      print('❌ Error al guardar usuario: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.user != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEditing ? 'Editar Usuario' : 'Nuevo Usuario', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: TextFormField(controller: _usernameCtrl, decoration: const InputDecoration(labelText: 'Usuario *', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Requerido' : null)),
                          const SizedBox(width: 12),
                          Expanded(child: TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email *', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Requerido' : null)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(controller: _passwordCtrl, decoration: InputDecoration(labelText: isEditing ? 'Contraseña (dejar vacío para no cambiar)' : 'Contraseña *', border: const OutlineInputBorder()), obscureText: true, validator: (v) => !isEditing && v!.isEmpty ? 'Requerido' : null),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: TextFormField(controller: _nombresCtrl, decoration: const InputDecoration(labelText: 'Nombres *', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Requerido' : null)),
                          const SizedBox(width: 12),
                          Expanded(child: TextFormField(controller: _apellido1Ctrl, decoration: const InputDecoration(labelText: 'Primer Apellido *', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Requerido' : null)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(controller: _apellido2Ctrl, decoration: const InputDecoration(labelText: 'Segundo Apellido', border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _tipoIdSeleccionado,
                              decoration: const InputDecoration(labelText: 'Tipo ID *', border: OutlineInputBorder()),
                              items: widget.tiposId.map((t) => DropdownMenuItem(value: t.tipoId, child: Text(t.nombreTipoIdentificacion))).toList(),
                              onChanged: (v) => setState(() => _tipoIdSeleccionado = v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _solicitanteSeleccionado,
                              decoration: const InputDecoration(labelText: 'Tipo Solicitante', border: OutlineInputBorder()),
                              items: widget.tiposSolicitante.map((t) => DropdownMenuItem(value: t.solicitanteId, child: Text(t.nombreSolicitante))).toList(),
                              onChanged: (v) => setState(() => _solicitanteSeleccionado = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: TextFormField(controller: _telefonoCtrl, decoration: const InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder()))),
                          const SizedBox(width: 12),
                          Expanded(child: TextFormField(controller: _celularCtrl, decoration: const InputDecoration(labelText: 'Celular', border: OutlineInputBorder()))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(controller: _direccionCtrl, decoration: const InputDecoration(labelText: 'Dirección', border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      TextFormField(controller: _campusCtrl, decoration: const InputDecoration(labelText: 'Campus', border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: _rolSeleccionado,
                        decoration: const InputDecoration(labelText: 'Rol *', border: OutlineInputBorder()),
                        items: widget.roles.map((r) => DropdownMenuItem(value: r.rolId, child: Text(r.nombreRol))).toList(),
                        onChanged: (v) => setState(() => _rolSeleccionado = v),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: const Text('Es Administrador'),
                        value: _isAdmin,
                        activeColor: const Color(0xFF4FC3C3),
                        onChanged: (v) => setState(() => _isAdmin = v),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: _isLoading ? null : () => Navigator.pop(context), child: const Text('Cancelar')),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4FC3C3)),
                    onPressed: _isLoading ? null : _guardarUsuario,
                    icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white))) : const Icon(Icons.save, color: Colors.white),
                    label: Text(_isLoading ? 'Guardando...' : 'Guardar', style: const TextStyle(color: Colors.white)),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}