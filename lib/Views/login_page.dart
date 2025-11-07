import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async'; // Para manejar timeouts
import 'dart:convert'; // Para codificar el cuerpo

// 💡 IMPORTANTE: Asegúrate de que esta ruta sea correcta
import '../config/api_config.dart';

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
  bool _isLoading = false;

  // ESTADO DE DEBUG: Para mostrar el resultado del chequeo de conexión
  String _connectionStatus = 'Verificando conexión...';
  Color _statusColor = Colors.amber;

  @override
  void initState() {
    super.initState();
    // LLAMADA AL CHEQUEO DE CONEXIÓN AL INICIAR
    _checkApiConnection();
  }

  @override
  void dispose() {
    _usuarioController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

// --------------------------------------------------------------------
// === FUNCIÓN DE DEBUG: CHEQUEO DE CONEXIÓN AL BACKEND (POST CORREGIDO) ===
// --------------------------------------------------------------------

  Future<void> _checkApiConnection() async {
    final url = Uri.parse(ApiConfig.tokenUrl);

    try {
        final response = await http.post(
            url,
            body: json.encode({'username': '', 'password': ''}),
            headers: ApiConfig.headers,
        )
        .timeout(const Duration(seconds: 5));

        // 🚨 PREVENCIÓN DE ERROR: Comprobar si el widget sigue montado
        if (!mounted) return; 

        if (response.statusCode == 400 || response.statusCode == 401) {
            setState(() {
                _connectionStatus = '✅ Conexión exitosa a Auth (Status: ${response.statusCode})';
                _statusColor = Colors.greenAccent;
            });
        } else if (response.statusCode >= 200 && response.statusCode < 300) {
             setState(() {
                _connectionStatus = '⚠️ ¡Conexión con 200 OK! Backend accesibe, pero revisar lógica POST.';
                _statusColor = Colors.yellow;
            });
        } else {
            setState(() {
                _connectionStatus = '⚠️ Error en el Backend. Estado HTTP: ${response.statusCode} (Endpoint: ${ApiConfig.tokenUrl})';
                _statusColor = Colors.orange;
            });
        }
    } on TimeoutException {
        // 🚨 PREVENCIÓN DE ERROR: Comprobar si el widget sigue montado
        if (!mounted) return;
        setState(() {
            _connectionStatus = '❌ Fallo de Conexión. Timeout agotado.';
            _statusColor = Colors.redAccent;
        });
    } catch (e) {
        print('Error de conexión detallado: $e');
        // 🚨 PREVENCIÓN DE ERROR: Comprobar si el widget sigue montado
        if (!mounted) return;
        setState(() {
            _connectionStatus = '❌ Fallo de Conexión. Revise ApiConfig.baseUrl.';
            _statusColor = Colors.redAccent;
        });
    }
}


// --------------------------------------------------------------------
// === LÓGICA DE LOGIN (MANTIENE LA SIMULACIÓN) ===
// --------------------------------------------------------------------
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Aquí INTEGRARÍAS LA LLAMADA REAL
      await Future.delayed(const Duration(seconds: 1));
      bool success = true;

      // 🚨 PREVENCIÓN DE ERROR: Comprobar si el widget sigue montado
      if (!mounted) return; 
      setState(() => _isLoading = false);

      if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login exitoso'),
            backgroundColor: Colors.green,
          ),
        );
          // ✅ Navegar a HomePage
        Navigator.pushReplacementNamed(context, '/home');

      } else {
            ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Usuario o contraseña incorrectos.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

// --------------------------------------------------------------------
// === WIDGETS (Cuerpo de la UI) ===
// --------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isWideScreen = constraints.maxWidth > 800;

          return Stack(
            children: [
              // 1. Imagen de fondo
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                      'assets/images/login.jpg',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  color: Colors.black.withOpacity(0.2),
                ),
              ),

              // WIDGET DE DEBUG: Indicador de estado de conexión
              Positioned(
                top: 30,
                left: 10,
                child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.white, width: 1)
                    ),
                    child: Text(
                        _connectionStatus,
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 10
                        ),
                    ),
                ),
              ),

              // 2. El panel de Login
              Align(
                alignment: isWideScreen ? Alignment.centerLeft : Alignment.center,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: isWideScreen
                        ? const EdgeInsets.only(left: 50.0)
                        : const EdgeInsets.all(10.0),
                    child: Container(
                        width: isWideScreen ? 300 : constraints.maxWidth * 0.85,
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Usuario', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w300)),
                                    const SizedBox(height: 6),
                                    TextFormField(
                                      controller: _usuarioController,
                                      style: const TextStyle(color: Colors.black),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      ),
                                      validator: (value) => value!.isEmpty ? 'Ingrese su usuario' : null,
                                    ),
                                    const SizedBox(height: 15),
                                    const Text('Contraseña', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 6),
                                    TextFormField(
                                      controller: _contrasenaController,
                                      obscureText: _obscurePassword,
                                      style: const TextStyle(color: Colors.black),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                        suffixIcon: IconButton(
                                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey[600], size: 20),
                                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                        ),
                                      ),
                                      validator: (value) => value!.isEmpty ? 'Ingrese su contraseña' : null,
                                    ),
                                    const SizedBox(height: 20),

                                    // Botón login
                                    SizedBox(
                                      width: double.infinity,
                                      height: 45,
                                      child: ElevatedButton(
                                        onPressed: _isLoading ? null : _handleLogin,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF4FC3C3),
                                          disabledBackgroundColor: const Color(0xFF4FC3C3).withOpacity(0.6),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                        ),
                                        child: _isLoading
                                            ? const CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2,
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

                                    // Crear cuenta
                                    Center(
                                      child: TextButton(
                                        onPressed: () => Navigator.pushNamed(context, '/register'),
                                        child: const Text('Crear cuenta', style: TextStyle(color: Colors.tealAccent, fontSize: 13)),
                                      ),
                                    ),

                                    // Olvidó contraseña
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Función de recuperación de contraseña'))),
                                        child: const Text('¿Olvidó su contraseña?', style: TextStyle(color: Colors.white, fontSize: 12)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),

                              const Center(
                                child: Text(
                                  '(C) 2025 D2L Corporation. Todos los derechos reservados.', // Cambié © por (C) para evitar warnings de fuente
                                  style: TextStyle(color: Colors.white54, fontSize: 10),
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
      ),
    );
  }
}