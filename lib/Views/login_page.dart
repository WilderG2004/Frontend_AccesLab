import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';

import 'package:login/config/api_config.dart';
import 'package:login/Providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _obscurePassword = true;

  // Estado de conexión
  String _connectionStatus = 'Verificando conexión...';
  Color _statusColor = Colors.amber;

  @override
  void initState() {
    super.initState();
    _checkApiConnection();
  }

  @override
  void dispose() {
    _usuarioController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  // ============================================
  // CHEQUEO DE CONEXIÓN AL BACKEND
  // ============================================
  Future<void> _checkApiConnection() async {
    final url = Uri.parse(ApiConfig.getFullUrl(ApiConfig.authLoginEndpoint));

    try {
      final response = await http
          .post(
            url,
            body: json.encode({'username': '', 'password': ''}),
            headers: ApiConfig.getBasicHeaders(),
          )
          .timeout(const Duration(seconds: 5));

      if (!mounted) return;

      if (response.statusCode == 400 || response.statusCode == 401) {
        setState(() {
          _connectionStatus = '✅ Conexión exitosa (Status: ${response.statusCode})';
          _statusColor = Colors.greenAccent;
        });
      } else if (response.statusCode >= 200 && response.statusCode < 300) {
        setState(() {
          _connectionStatus = '⚠️ Conexión OK pero revisar lógica (Status: ${response.statusCode})';
          _statusColor = Colors.yellow;
        });
      } else {
        setState(() {
          _connectionStatus = '⚠️ Error en Backend (Status: ${response.statusCode})';
          _statusColor = Colors.orange;
        });
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _connectionStatus = '❌ Timeout - No se puede conectar';
        _statusColor = Colors.redAccent;
      });
    } catch (e) {
      print('Error de conexión: $e');
      if (!mounted) return;
      setState(() {
        _connectionStatus = '❌ Error de conexión - Revise ApiConfig';
        _statusColor = Colors.redAccent;
      });
    }
  }

  // ============================================
  // LÓGICA DE LOGIN (CON AUTHPROVIDER)
  // ============================================
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Ejecutar login
    final success = await authProvider.login(
      _usuarioController.text.trim(),
      _contrasenaController.text,
    );

    if (!mounted) return;

    if (success) {

      print('=== DEBUG LOGIN ===');
      print('Usuario: ${authProvider.usuario?.nombreCompleto}');
      print('Username: ${authProvider.usuario?.username}');
      print('RolId: ${authProvider.usuario?.rolId}');
      print('RolNombre: ${authProvider.usuario?.rolNombre}');
      print('IsAdmin: ${authProvider.usuario?.isAdmin}');
      print('EsAdmin getter: ${authProvider.usuario?.esAdmin}');
      print('Ruta calculada: ${authProvider.getInitialRoute()}');
      print('==================');
      
      // Obtener la ruta según el rol del usuario
      final initialRoute = authProvider.getInitialRoute();

      // Navegar a la página correspondiente
      Navigator.of(context).pushReplacementNamed(initialRoute);

      // Mostrar mensaje de bienvenida
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡Bienvenido, ${authProvider.usuario?.nombres ?? "Usuario"}!',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      // Mostrar error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? 'Error al iniciar sesión',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
  

  // ============================================
  // UI
  // ============================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return LayoutBuilder(
            builder: (context, constraints) {
              bool isWideScreen = constraints.maxWidth > 800;

              return Stack(
                children: [
                  // 1. Imagen de fondo
                  Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/images/login.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      color: Colors.black.withOpacity(0.2),
                    ),
                  ),

                  // 2. Indicador de estado de conexión
                  Positioned(
                    top: 30,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      child: Text(
                        _connectionStatus,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),

                  // 3. Panel de Login
                  Align(
                    alignment: isWideScreen
                        ? Alignment.centerLeft
                        : Alignment.center,
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: isWideScreen
                            ? const EdgeInsets.only(left: 50.0)
                            : const EdgeInsets.all(10.0),
                        child: Container(
                          width: isWideScreen
                              ? 300
                              : constraints.maxWidth * 0.85,
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 16, 36, 56)
                                .withOpacity(0.8),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Logos
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Image.asset(
                                      'assets/images/ACCESSLAB.png',
                                      height: 150,
                                      fit: BoxFit.contain,
                                    ),
                                    Image.asset(
                                      'assets/images/logito.png',
                                      height: 60,
                                      fit: BoxFit.contain,
                                    ),
                                  ],
                                ),

                                // Título
                                const Text(
                                  'Login',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 15),

                                // Formulario
                                Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Campo Usuario
                                      const Text(
                                        'Usuario',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      TextFormField(
                                        controller: _usuarioController,
                                        enabled: !authProvider.isLoading,
                                        style: const TextStyle(
                                            color: Colors.black),
                                        decoration: InputDecoration(
                                          filled: true,
                                          fillColor: Colors.white,
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            borderSide: BorderSide.none,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Ingrese su usuario';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 15),

                                      // Campo Contraseña
                                      const Text(
                                        'Contraseña',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      TextFormField(
                                        controller: _contrasenaController,
                                        enabled: !authProvider.isLoading,
                                        obscureText: _obscurePassword,
                                        style: const TextStyle(
                                            color: Colors.black),
                                        decoration: InputDecoration(
                                          filled: true,
                                          fillColor: Colors.white,
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            borderSide: BorderSide.none,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                          suffixIcon: IconButton(
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_off
                                                  : Icons.visibility,
                                              color: Colors.grey[600],
                                              size: 20,
                                            ),
                                            onPressed: () => setState(() =>
                                                _obscurePassword =
                                                    !_obscurePassword),
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Ingrese su contraseña';
                                          }
                                          return null;
                                        },
                                        onFieldSubmitted: (_) =>
                                            _handleLogin(),
                                      ),
                                      const SizedBox(height: 20),

                                      // Botón Login
                                      SizedBox(
                                        width: double.infinity,
                                        height: 45,
                                        child: ElevatedButton(
                                          onPressed: authProvider.isLoading
                                              ? null
                                              : _handleLogin,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF4FC3C3),
                                            disabledBackgroundColor:
                                                const Color(0xFF4FC3C3)
                                                    .withOpacity(0.6),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                          child: authProvider.isLoading
                                              ? const SizedBox(
                                                  height: 20,
                                                  width: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2,
                                                  ),
                                                )
                                              : const Text(
                                                  'Login',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                        ),
                                      ),

                                      // Mensaje de error
                                      if (authProvider.errorMessage != null) ...[
                                        const SizedBox(height: 12),
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Colors.red[100],
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            border: Border.all(
                                                color: Colors.red[300]!),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.error_outline,
                                                color: Colors.red[900],
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  authProvider.errorMessage!,
                                                  style: TextStyle(
                                                    color: Colors.red[900],
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],

                                      // Crear cuenta
                                      Center(
                                        child: TextButton(
                                          onPressed: authProvider.isLoading
                                              ? null
                                              : () => Navigator.pushNamed(
                                                  context, '/register'),
                                          child: const Text(
                                            'Crear cuenta',
                                            style: TextStyle(
                                              color: Colors.tealAccent,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ),

                                      // Olvidó contraseña
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: authProvider.isLoading
                                              ? null
                                              : () => ScaffoldMessenger.of(
                                                      context)
                                                  .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Función de recuperación de contraseña',
                                                      ),
                                                    ),
                                                  ),
                                          child: const Text(
                                            '¿Olvidó su contraseña?',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 30),

                                // Copyright
                                const Center(
                                  child: Text(
                                    '(C) 2025 D2L Corporation. Todos los derechos reservados.',
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 10,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}