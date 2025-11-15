import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:login/Providers/auth_provider.dart';
import 'package:login/models/usuario_model.dart';

class ConfiguracionPage extends StatefulWidget {
  const ConfiguracionPage({Key? key}) : super(key: key);

  @override
  State<ConfiguracionPage> createState() => _ConfiguracionPageState();
}

class _ConfiguracionPageState extends State<ConfiguracionPage> {
  int _selectedSection = 0;
  
  // Controllers para los campos de texto
  late TextEditingController _nombresController;
  late TextEditingController _apellido1Controller;
  late TextEditingController _apellido2Controller;
  late TextEditingController _emailController;
  late TextEditingController _telefonoController;
  late TextEditingController _celularController;
  late TextEditingController _direccionController;
  late TextEditingController _campusController;
  
  // Preferencias
  bool _isDarkMode = false;
  String _idioma = "Español";
  bool _notifReservas = true;
  bool _notifDevoluciones = true;
  bool _notifEstadoLab = false;
  
  // Sistema (Admin)
  TimeOfDay _horaInicio = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _horaFin = const TimeOfDay(hour: 18, minute: 0);
  int _maxHorasPrestamo = 48;
  int _maxObjetosPrestamo = 5;
  
  // Seguridad
  bool _autenticacion2FA = false;
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final usuario = authProvider.usuario;

    _nombresController = TextEditingController(text: usuario?.nombres ?? '');
    _apellido1Controller = TextEditingController(text: usuario?.apellido1 ?? '');
    _apellido2Controller = TextEditingController(text: usuario?.apellido2 ?? '');
    _emailController = TextEditingController(text: usuario?.email ?? '');
    _telefonoController = TextEditingController(text: usuario?.telefono ?? '');
    _celularController = TextEditingController(text: usuario?.numeroCelular ?? '');
    _direccionController = TextEditingController(text: usuario?.direccion ?? '');
    _campusController = TextEditingController(text: usuario?.campus ?? '');
  }

  @override
  void dispose() {
    _nombresController.dispose();
    _apellido1Controller.dispose();
    _apellido2Controller.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _celularController.dispose();
    _direccionController.dispose();
    _campusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final usuario = authProvider.usuario;
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Row(
        children: [
          // MENÚ LATERAL
          _buildSideMenu(isAdmin),
          
          // CONTENIDO
          Expanded(
            child: Column(
              children: [
                _buildHeader(usuario),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: _buildContent(authProvider, usuario),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideMenu(bool isAdmin) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4FC3C3).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.settings,
                    color: Color(0xFF4FC3C3),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Configuración',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                _buildMenuItem(0, Icons.person_outline, 'Mi Perfil'),
                _buildMenuItem(1, Icons.palette_outlined, 'Preferencias'),
                if (isAdmin) _buildMenuItem(2, Icons.admin_panel_settings_outlined, 'Sistema'),
                _buildMenuItem(3, Icons.security_outlined, 'Seguridad'),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF2C3E50),
                side: BorderSide(color: Colors.grey[300]!),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(int index, IconData icon, String title) {
    final isSelected = _selectedSection == index;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF4FC3C3).withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isSelected ? Border.all(color: const Color(0xFF4FC3C3), width: 2) : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? const Color(0xFF4FC3C3) : Colors.grey[600],
          size: 24,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? const Color(0xFF2C3E50) : Colors.grey[700],
          ),
        ),
        onTap: () {
          setState(() {
            _selectedSection = index;
          });
        },
      ),
    );
  }

  Widget _buildHeader(Usuario? usuario) {
    String title, subtitle;
    
    switch (_selectedSection) {
      case 0:
        title = "Mi Perfil";
        subtitle = "Gestiona tu información personal";
        break;
      case 1:
        title = "Preferencias";
        subtitle = "Personaliza tu experiencia en AccesLab";
        break;
      case 2:
        title = "Configuración del Sistema";
        subtitle = "Parámetros globales del sistema";
        break;
      case 3:
        title = "Seguridad y Sesión";
        subtitle = "Protege tu cuenta y gestiona el acceso";
        break;
      default:
        title = "Configuración";
        subtitle = "";
    }

    return Container(
      padding: const EdgeInsets.all(24),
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
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF4FC3C3),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Center(
              child: Text(
                usuario?.iniciales ?? 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(AuthProvider authProvider, Usuario? usuario) {
    switch (_selectedSection) {
      case 0:
        return _buildPerfilSection(authProvider, usuario);
      case 1:
        return _buildPreferenciasSection();
      case 2:
        return _buildSistemaSection();
      case 3:
        return _buildSeguridadSection(authProvider, usuario);
      default:
        return const SizedBox();
    }
  }

  // SECCIÓN 1: PERFIL DE USUARIO
  Widget _buildPerfilSection(AuthProvider authProvider, Usuario? usuario) {
    return Container(
      padding: const EdgeInsets.all(32),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF4FC3C3),
                borderRadius: BorderRadius.circular(60),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4FC3C3).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  usuario?.iniciales ?? 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          
          // Username (solo lectura)
          _buildReadOnlyField('Usuario', usuario?.username ?? '', Icons.badge),
          const SizedBox(height: 20),
          
          // Nombres
          _buildTextField('Nombres', _nombresController, Icons.person),
          const SizedBox(height: 20),
          
          // Apellidos
          Row(
            children: [
              Expanded(
                child: _buildTextField('Primer Apellido', _apellido1Controller, Icons.person_outline),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField('Segundo Apellido', _apellido2Controller, Icons.person_outline),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Email (solo lectura)
          _buildTextField('Correo Electrónico', _emailController, Icons.email, enabled: false),
          const SizedBox(height: 20),
          
          // Contacto
          Row(
            children: [
              Expanded(
                child: _buildTextField('Teléfono', _telefonoController, Icons.phone),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField('Celular', _celularController, Icons.smartphone),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Dirección
          _buildTextField('Dirección', _direccionController, Icons.home),
          const SizedBox(height: 20),
          
          // Campus
          _buildTextField('Campus', _campusController, Icons.location_on),
          const SizedBox(height: 20),
          
          // Rol y Programa (solo lectura)
          _buildReadOnlyField('Rol', usuario?.rolNombre ?? 'Usuario', Icons.admin_panel_settings),
          const SizedBox(height: 20),
          
          if (usuario?.programas?.isNotEmpty == true)
            _buildReadOnlyField(
              'Programa', 
              usuario!.programas!.first.nombrePrograma, 
              Icons.school,
            ),
          
          const SizedBox(height: 32),
          
          // Cambiar contraseña
          OutlinedButton.icon(
            onPressed: () => _showChangePasswordDialog(context, authProvider),
            icon: const Icon(Icons.lock_outline),
            label: const Text('Cambiar contraseña'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2C3E50),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              side: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          const SizedBox(height: 32),
          
          // Botón guardar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () => _guardarPerfil(authProvider),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4FC3C3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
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
                  : const Text(
                      'Guardar cambios',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {bool enabled = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF4FC3C3)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF4FC3C3), width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey[50],
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyField(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.grey[600]),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // SECCIÓN 2: PREFERENCIAS
  Widget _buildPreferenciasSection() {
    return Column(
      children: [
        // Apariencia
        _buildPreferenceCard(
          'Apariencia',
          Icons.palette_outlined,
          [
            _buildSwitchTile(
              'Modo oscuro',
              'Activa el tema oscuro para reducir la fatiga visual',
              _isDarkMode,
              (value) => setState(() => _isDarkMode = value),
              Icons.dark_mode,
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Idioma
        _buildPreferenceCard(
          'Idioma',
          Icons.language_outlined,
          [
            ListTile(
              leading: const Icon(Icons.translate, color: Color(0xFF4FC3C3)),
              title: const Text('Idioma de la interfaz'),
              subtitle: Text(_idioma),
              trailing: DropdownButton<String>(
                value: _idioma,
                underline: const SizedBox(),
                items: ['Español', 'English'].map((lang) {
                  return DropdownMenuItem(value: lang, child: Text(lang));
                }).toList(),
                onChanged: (value) => setState(() => _idioma = value!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Notificaciones
        _buildPreferenceCard(
          'Notificaciones',
          Icons.notifications_outlined,
          [
            _buildSwitchTile(
              'Reservas aprobadas',
              'Recibe notificación cuando aprueben tus reservas',
              _notifReservas,
              (value) => setState(() => _notifReservas = value),
              Icons.event_available,
            ),
            const Divider(),
            _buildSwitchTile(
              'Recordatorio de devolución',
              'Te avisamos antes de que venza un préstamo',
              _notifDevoluciones,
              (value) => setState(() => _notifDevoluciones = value),
              Icons.alarm,
            ),
            const Divider(),
            _buildSwitchTile(
              'Estado de laboratorio',
              'Recibe alertas de cambios en laboratorios',
              _notifEstadoLab,
              (value) => setState(() => _notifEstadoLab = value),
              Icons.domain,
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // Botones
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _isDarkMode = false;
                    _idioma = "Español";
                    _notifReservas = true;
                    _notifDevoluciones = true;
                    _notifEstadoLab = false;
                  });
                  _mostrarMensaje('Preferencias restauradas');
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2C3E50),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
                child: const Text('Restaurar'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _guardarPreferencias(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FC3C3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                ),
                child: const Text(
                  'Guardar',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreferenceCard(String title, IconData icon, List<Widget> children) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF4FC3C3)),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged, IconData icon) {
    return SwitchListTile(
      secondary: Icon(icon, color: const Color(0xFF4FC3C3)),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      value: value,
      activeColor: const Color(0xFF4FC3C3),
      onChanged: onChanged,
    );
  }

  // SECCIÓN 3: SISTEMA (ADMIN)
  Widget _buildSistemaSection() {
    return Column(
      children: [
        // Horarios
        _buildPreferenceCard(
          'Horarios de Funcionamiento',
          Icons.access_time,
          [
            ListTile(
              leading: const Icon(Icons.schedule, color: Color(0xFF4FC3C3)),
              title: const Text('Hora de inicio'),
              subtitle: Text(_horaInicio.format(context)),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _horaInicio,
                  );
                  if (time != null) setState(() => _horaInicio = time);
                },
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.schedule, color: Color(0xFF4FC3C3)),
              title: const Text('Hora de cierre'),
              subtitle: Text(_horaFin.format(context)),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _horaFin,
                  );
                  if (time != null) setState(() => _horaFin = time);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Límites
        _buildPreferenceCard(
          'Límites de Préstamo',
          Icons.rule_outlined,
          [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.timer, color: Color(0xFF4FC3C3)),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text('Horas máximas'),
                      ),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            suffix: const Text('hrs'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          controller: TextEditingController(text: _maxHorasPrestamo.toString()),
                          onChanged: (value) {
                            _maxHorasPrestamo = int.tryParse(value) ?? 48;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.inventory_2, color: Color(0xFF4FC3C3)),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text('Objetos máximos'),
                      ),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          controller: TextEditingController(text: _maxObjetosPrestamo.toString()),
                          onChanged: (value) {
                            _maxObjetosPrestamo = int.tryParse(value) ?? 5;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // Guardar
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _guardarSistema(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4FC3C3),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
            ),
            child: const Text(
              'Guardar configuración',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // SECCIÓN 4: SEGURIDAD
  Widget _buildSeguridadSection(AuthProvider authProvider, Usuario? usuario) {
    return Column(
      children: [
        // 2FA
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.amber[50],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber[200]!),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.security, color: Colors.amber[700], size: 32),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Autenticación en Dos Pasos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Switch(
                    value: _autenticacion2FA,
                    activeColor: const Color(0xFF4FC3C3),
                    onChanged: (value) => setState(() => _autenticacion2FA = value),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Añade una capa extra de seguridad a tu cuenta.',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Sesión actual
        Container(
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
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(Icons.devices, color: Color(0xFF4FC3C3)),
                    const SizedBox(width: 12),
                    const Text(
                      'Sesión Actual',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.computer, color: Color(0xFF4FC3C3)),
                title: Text(usuario?.username ?? 'Usuario'),
                subtitle: const Text('Sesión activa'),
                trailing: Chip(
                  label: const Text('Activa', style: TextStyle(fontSize: 11)),
                  backgroundColor: Colors.green[100],
                  side: BorderSide.none,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // Cerrar sesión
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _showLogoutDialog(context, authProvider),
            icon: const Icon(Icons.exit_to_app),
            label: const Text('Cerrar sesión'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  // DIÁLOGO CAMBIAR CONTRASEÑA
  void _showChangePasswordDialog(BuildContext context, AuthProvider authProvider) {
    final oldPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();
    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Cambiar contraseña'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: oldPassController,
                    decoration: InputDecoration(
                      labelText: 'Contraseña actual',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(obscureOld ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setDialogState(() => obscureOld = !obscureOld),
                      ),
                    ),
                    obscureText: obscureOld,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: newPassController,
                    decoration: InputDecoration(
                      labelText: 'Nueva contraseña',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(obscureNew ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setDialogState(() => obscureNew = !obscureNew),
                      ),
                    ),
                    obscureText: obscureNew,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: confirmPassController,
                    decoration: InputDecoration(
                      labelText: 'Confirmar nueva contraseña',
                      prefixIcon: const Icon(Icons.lock_reset),
                      suffixIcon: IconButton(
                        icon: Icon(obscureConfirm ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setDialogState(() => obscureConfirm = !obscureConfirm),
                      ),
                    ),
                    obscureText: obscureConfirm,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 20, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'La contraseña debe tener al menos 8 caracteres',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (newPassController.text != confirmPassController.text) {
                    _mostrarMensaje('Las contraseñas no coinciden', isError: true);
                    return;
                  }
                  if (newPassController.text.length < 8) {
                    _mostrarMensaje('La contraseña debe tener al menos 8 caracteres', isError: true);
                    return;
                  }
                  
                  Navigator.pop(dialogContext);
                  
                  // TODO: Implementar cambio de contraseña con API
                  _mostrarMensaje('Contraseña actualizada correctamente');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FC3C3),
                ),
                child: const Text('Cambiar contraseña'),
              ),
            ],
          );
        },
      ),
    );
  }

  // DIÁLOGO CERRAR SESIÓN
  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 12),
            Text('¿Cerrar sesión?'),
          ],
        ),
        content: const Text('Se cerrará tu sesión actual y deberás iniciar sesión nuevamente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Cerrar diálogo
              
              await authProvider.logout();
              
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  // GUARDAR PERFIL
  Future<void> _guardarPerfil(AuthProvider authProvider) async {
    setState(() => _isLoading = true);

    try {
      final request = UpdateUsuarioRequest(
        nombres: _nombresController.text.trim(),
        apellido1: _apellido1Controller.text.trim(),
        apellido2: _apellido2Controller.text.trim().isEmpty 
            ? null 
            : _apellido2Controller.text.trim(),
        telefono: _telefonoController.text.trim().isEmpty 
            ? null 
            : _telefonoController.text.trim(),
        numeroCelular: _celularController.text.trim().isEmpty 
            ? null 
            : _celularController.text.trim(),
        direccion: _direccionController.text.trim().isEmpty 
            ? null 
            : _direccionController.text.trim(),
        campus: _campusController.text.trim().isEmpty 
            ? null 
            : _campusController.text.trim(),
      );

      final success = await authProvider.updateProfile(request);

      if (success) {
        _mostrarMensaje('Perfil actualizado correctamente');
      } else {
        _mostrarMensaje(
          authProvider.errorMessage ?? 'Error al actualizar perfil',
          isError: true,
        );
      }
    } catch (e) {
      _mostrarMensaje('Error inesperado: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _guardarPreferencias() {
    // TODO: Guardar preferencias en backend o localmente
    _mostrarMensaje('Preferencias guardadas correctamente');
  }

  void _guardarSistema() {
    // TODO: Guardar configuración del sistema en backend
    _mostrarMensaje('Configuración del sistema guardada');
  }

  void _mostrarMensaje(String mensaje, {bool isError = false}) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(mensaje)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red : const Color(0xFF4FC3C3),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }
}