import 'package:flutter/material.dart';

void main() {
  runApp(const AccesLabApp());
}

class AccesLabApp extends StatelessWidget {
  const AccesLabApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Configuración - AccesLab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2C3E50),
        fontFamily: 'Roboto',
      ),
      home: const ConfiguracionPage(),
    );
  }
}

class ConfiguracionPage extends StatefulWidget {
  const ConfiguracionPage({Key? key}) : super(key: key);

  @override
  State<ConfiguracionPage> createState() => _ConfiguracionPageState();
}

class _ConfiguracionPageState extends State<ConfiguracionPage> {
  // Simular datos del usuario (vendrían de tu API Django)
  final String userRole = "Administrador"; // Cambiar a "Estudiante", "Técnico"
  
  int _selectedSection = 0;
  
  // Datos del perfil
  final _nombreController = TextEditingController(text: "Kate Mendoza");
  final _emailController = TextEditingController(text: "kate.mendoza@ucc.edu.co");
  final _programaController = TextEditingController(text: "Ingeniería de Sistemas");
  String _userAvatar = "https://ui-avatars.com/api/?name=Kate+Mendoza&background=4FC3C3&color=fff&size=200";
  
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

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _programaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Row(
        children: [
          // MENÚ LATERAL
          _buildSideMenu(),
          
          // CONTENIDO
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  Expanded(
                    child: _buildContent(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideMenu() {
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
                _buildMenuItem(0, Icons.person_outline, 'Perfil de Usuario'),
                _buildMenuItem(1, Icons.palette_outlined, 'Preferencias'),
                if (userRole == "Administrador" || userRole == "Técnico")
                  _buildMenuItem(2, Icons.admin_panel_settings_outlined, 'Sistema'),
                _buildMenuItem(3, Icons.security_outlined, 'Seguridad'),
              ],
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

  Widget _buildHeader() {
    String title, subtitle;
    
    switch (_selectedSection) {
      case 0:
        title = "Perfil de Usuario";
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    switch (_selectedSection) {
      case 0:
        return _buildPerfilSection();
      case 1:
        return _buildPreferenciasSection();
      case 2:
        return _buildSistemaSection();
      case 3:
        return _buildSeguridadSection();
      default:
        return const SizedBox();
    }
  }

  // SECCIÓN 1: PERFIL DE USUARIO
  Widget _buildPerfilSection() {
    return SingleChildScrollView(
      child: Container(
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
            // Foto de perfil
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(_userAvatar),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4FC3C3),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Nombre completo
            _buildTextField(
              'Nombre completo',
              _nombreController,
              Icons.person,
            ),
            const SizedBox(height: 20),
            
            // Correo institucional
            _buildTextField(
              'Correo institucional',
              _emailController,
              Icons.email,
              enabled: false,
            ),
            const SizedBox(height: 20),
            
            // Rol (solo lectura)
            _buildReadOnlyField('Rol', userRole, Icons.badge),
            const SizedBox(height: 20),
            
            // Programa académico
            _buildTextField(
              'Programa académico',
              _programaController,
              Icons.school,
            ),
            const SizedBox(height: 32),
            
            // Cambiar contraseña
            OutlinedButton.icon(
              onPressed: () => _showChangePasswordDialog(context),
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
                onPressed: () => _guardarPerfil(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FC3C3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: const Text(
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
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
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
    return SingleChildScrollView(
      child: Column(
        children: [
          // Tema
          _buildPreferenceCard(
            'Apariencia',
            Icons.palette_outlined,
            [
              _buildSwitchTile(
                'Modo oscuro',
                'Activa el tema oscuro para reducir la fatiga visual',
                _isDarkMode,
                (value) {
                  setState(() {
                    _isDarkMode = value;
                  });
                },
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
                  onChanged: (value) {
                    setState(() {
                      _idioma = value!;
                    });
                  },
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
                (value) {
                  setState(() {
                    _notifReservas = value;
                  });
                },
                Icons.event_available,
              ),
              const Divider(),
              _buildSwitchTile(
                'Recordatorio de devolución',
                'Te avisamos antes de que venza un préstamo',
                _notifDevoluciones,
                (value) {
                  setState(() {
                    _notifDevoluciones = value;
                  });
                },
                Icons.alarm,
              ),
              const Divider(),
              _buildSwitchTile(
                'Estado de laboratorio',
                'Recibe alertas de cambios en laboratorios',
                _notifEstadoLab,
                (value) {
                  setState(() {
                    _notifEstadoLab = value;
                  });
                },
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
                  child: const Text('Restaurar predeterminados'),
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
                    'Guardar preferencias',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
    return SingleChildScrollView(
      child: Column(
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
                    if (time != null) {
                      setState(() {
                        _horaInicio = time;
                      });
                    }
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
                    if (time != null) {
                      setState(() {
                        _horaFin = time;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Límites de préstamo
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
                          child: Text(
                            'Horas máximas de préstamo',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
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
                          child: Text(
                            'Objetos máximos por préstamo',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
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
          
          // Botón guardar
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
                'Guardar configuración del sistema',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SECCIÓN 4: SEGURIDAD
  Widget _buildSeguridadSection() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Autenticación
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
                      onChanged: (value) {
                        setState(() {
                          _autenticacion2FA = value;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Añade una capa extra de seguridad a tu cuenta. Se te pedirá un código adicional al iniciar sesión.',
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Sesiones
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
                        'Gestión de Sesiones',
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
                  title: const Text('Sesión actual'),
                  subtitle: const Text('Windows - Chrome • Activa ahora'),
                  trailing: Chip(
                    label: const Text('Activa', style: TextStyle(fontSize: 11)),
                    backgroundColor: Colors.green[100],
                    side: BorderSide.none,
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('¿Cerrar todas las sesiones?'),
                          content: const Text(
                            'Se cerrarán todas las sesiones activas excepto la actual. Deberás iniciar sesión nuevamente en otros dispositivos.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancelar'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _mostrarMensaje('Sesiones cerradas correctamente');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: const Text('Cerrar sesiones'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Cerrar todas las sesiones'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Cerrar sesión actual
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('¿Cerrar sesión?'),
                    content: const Text('Se cerrará tu sesión actual.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          // TODO: Implementar logout con Django
                                                    Navigator.pop(context);
                          _mostrarMensaje('Sesión cerrada correctamente');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('Cerrar sesión'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.exit_to_app),
              label: const Text('Cerrar sesión actual'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4FC3C3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Diálogo para cambiar contraseña
  void _showChangePasswordDialog(BuildContext context) {
    final oldPass = TextEditingController();
    final newPass = TextEditingController();
    final confirmPass = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPass,
              decoration: const InputDecoration(
                labelText: 'Contraseña actual',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPass,
              decoration: const InputDecoration(
                labelText: 'Nueva contraseña',
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmPass,
              decoration: const InputDecoration(
                labelText: 'Confirmar nueva contraseña',
                prefixIcon: Icon(Icons.lock_reset),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPass.text != confirmPass.text) {
                _mostrarMensaje('Las contraseñas no coinciden');
                return;
              }
              Navigator.pop(context);
              _mostrarMensaje('Contraseña actualizada correctamente');
              // Aquí llamarías a tu endpoint de Django: /api/users/change-password
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4FC3C3),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  // 🔹 Funciones auxiliares
  void _guardarPerfil() {
    _mostrarMensaje('Perfil actualizado correctamente');
    // TODO: Llamar API Django para guardar datos
  }

  void _guardarPreferencias() {
    _mostrarMensaje('Preferencias guardadas correctamente');
    // TODO: Enviar preferencias al backend
  }

  void _guardarSistema() {
    _mostrarMensaje('Configuración del sistema guardada');
    // TODO: Guardar configuración global en backend
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF4FC3C3),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
