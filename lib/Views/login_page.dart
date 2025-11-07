import 'package:flutter/material.dart';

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

  @override
  void dispose() {
    _usuarioController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      await Future.delayed(const Duration(seconds: 1));
      print('Usuario: ${_usuarioController.text}');
      print('Contraseña: ${_contrasenaController.text}');

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login exitoso'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isWideScreen = constraints.maxWidth > 800;
          
          return Stack(
            children: [
              // 1. Imagen de fondo que ocupa todo el espacio
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                      'assets/images/login.jpg', // Asegúrate de que esta ruta sea correcta
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
                // Opcional: añade un ligero degradado oscuro sobre la imagen para mejor contraste
                child: Container(
                  color: Colors.black.withOpacity(0.2), 
                ),
              ),
              
              // 2. El panel de Login
              Align(
                // Usa centerLeft para mantenerlo centrado verticalmente y a la izquierda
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
                              children: [
                                // 🔹 Logo AccessLab totalmente pegado a la izquierda
                                Container(
                                  
                                  margin: const EdgeInsets.only(left: 0), // asegura que no haya separación
                                  padding: const EdgeInsets.only(left: 0, right: 0, top: 0, bottom: 0),
 // sin padding extra
                                  child: Image.asset(
                                    'assets/images/ACCESSLAB.png',
                                    height: 150, // ajusta el tamaño según necesites
                                    fit: BoxFit.contain,
                                  ),
                                ),

                                // 🔹 Logo UCC (a la derecha)
                                Container(
                                  margin: const EdgeInsets.only(right: 0), // margen opcional para no pegarlo al borde
                                  padding: const EdgeInsets.all(8),
                                  child: Image.asset(
                                    'assets/images/logito.png',
                                    height: 60,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),

                              // Título
                              const Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 30, // <-- Título más pequeño
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 15), // <-- Espacio más pequeño

                              // Formulario
                              Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Usuario', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w300)), // <-- Texto más pequeño
                                    const SizedBox(height: 6), // <-- Espacio más pequeño
                                    TextFormField(
                                      controller: _usuarioController,
                                      style: const TextStyle(color: Colors.black),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // <-- Padding más pequeño
                                      ),
                                      validator: (value) => value!.isEmpty ? 'Ingrese su usuario' : null,
                                    ),
                                    const SizedBox(height: 15), // <-- Espacio más pequeño
                                    const Text('Contraseña', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)), // <-- Texto más pequeño
                                    const SizedBox(height: 6), // <-- Espacio más pequeño
                                    TextFormField(
                                      controller: _contrasenaController,
                                      obscureText: _obscurePassword,
                                      style: const TextStyle(color: Colors.black),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // <-- Padding más pequeño
                                        suffixIcon: IconButton(
                                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey[600], size: 20), // <-- Icono más pequeño
                                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                        ),
                                      ),
                                      validator: (value) => value!.isEmpty ? 'Ingrese su contraseña' : null,
                                    ),
                                    const SizedBox(height: 20), // <-- Espacio más pequeño

                                    // Botón login
                                    SizedBox(
  width: double.infinity,
  height: 45, // <-- Botón un poco más bajo
  child: ElevatedButton(
    onPressed: _isLoading
        ? null
        : () async {
            setState(() {
              _isLoading = true;
            });

            // Aquí podrías validar usuario y contraseña
            // o llamar a tu backend si ya tienes API

            await Future.delayed(const Duration(seconds: 2)); // Simula carga o login

            setState(() {
              _isLoading = false;
            });

            // ✅ Navegar a HomePage
            Navigator.pushReplacementNamed(context, '/home');
          },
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
                                        child: const Text('Crear cuenta', style: TextStyle(color: Colors.tealAccent, fontSize: 13)), // <-- Texto más pequeño
                                      ),
                                    ),

                                    // Olvidó contraseña
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Función de recuperación de contraseña'))),
                                        child: const Text('¿Olvidó su contraseña?', style: TextStyle(color: Colors.white, fontSize: 12)), // <-- Texto más pequeño
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30), // <-- Espacio más pequeño

                              const Center(
                                child: Text(
                                  '© 2025 D2L Corporation. Todos los derechos reservados.',
                                  style: TextStyle(color: Colors.white54, fontSize: 10), // <-- Texto más pequeño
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