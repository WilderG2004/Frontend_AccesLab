import 'package:flutter/material.dart';

void main() {
  runApp(const CampusVirtualApp());
}

class CampusVirtualApp extends StatelessWidget {
  const CampusVirtualApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro - Campus Virtual UCC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF4A5F7F),
        fontFamily: 'Roboto',
      ),
      home: const RegisterPage(),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _emailController = TextEditingController();
  final _usuarioController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarContrasenaController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String _tipoUsuario = 'Estudiante';

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _usuarioController.dispose();
    _contrasenaController.dispose();
    _confirmarContrasenaController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 1));

      // Imprimir datos simulando un registro exitoso
      print('Nombre: ${_nombreController.text} ${_apellidoController.text}');
      print('Email: ${_emailController.text}');
      print('Usuario: ${_usuarioController.text}');
      print('Tipo: $_tipoUsuario');

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registro exitoso (demo)'),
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
              // Imagen de fondo
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/login.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // Filtro oscuro encima de la imagen
              Container(
                color: Colors.black.withOpacity(0.2),
              ),

              // Panel de registro (centrado o alineado a la izquierda)
              Align(
                alignment:
                    isWideScreen ? Alignment.centerLeft : Alignment.center,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: isWideScreen
                      ? const EdgeInsets.only(left: 50.0)
                      : const EdgeInsets.all(10.0),
                    
                      child: Container(
                        width: isWideScreen ? 400 : constraints.maxWidth *0.85,
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 16, 36, 56).withOpacity(0.8),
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
                            IconButton(
                              icon: const Icon(Icons.arrow_back,
                                  color: Colors.white, size: 28),
                              onPressed: () => Navigator.pop(context),
                              padding: EdgeInsets.zero,
                            ),
                            const SizedBox(height: 30),

                            // Logo Campus Virtual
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


                            const Text(
                              'Registro',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 30),

                            // 🧾 Formulario
                            Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Nombre y Apellido
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildField(
                                          label: 'Nombre',
                                          controller: _nombreController,
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                      Expanded(
                                        child: _buildField(
                                          label: 'Apellido',
                                          controller: _apellidoController,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),

                                  // Correo
                                  _buildField(
                                    label: 'Correo electrónico',
                                    controller: _emailController,
                                    validator: (v) {
                                      if (v == null || v.isEmpty) {
                                        return 'Ingrese un correo';
                                      }
                                      if (!v.contains('@')) {
                                        return 'Correo inválido';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 20),

                                  // Usuario
                                  _buildField(
                                    label: 'Usuario',
                                    controller: _usuarioController,
                                  ),
                                  const SizedBox(height: 20),

                                  // Tipo de usuario
                                  const Text(
                                    'Tipo de usuario',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 14),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: DropdownButtonFormField<String>(
                                      value: _tipoUsuario,
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 14),
                                      ),
                                      items: [
                                        'Estudiante',
                                        'Profesor',
                                        'Administrador'
                                      ]
                                          .map((tipo) => DropdownMenuItem(
                                                value: tipo,
                                                child: Text(tipo),
                                              ))
                                          .toList(),
                                      onChanged: (v) =>
                                          setState(() => _tipoUsuario = v!),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Contraseña
                                  _buildPasswordField(
                                    label: 'Contraseña',
                                    controller: _contrasenaController,
                                    obscureText: _obscurePassword,
                                    onToggle: () => setState(() =>
                                        _obscurePassword = !_obscurePassword),
                                  ),
                                  const SizedBox(height: 20),

                                  // Confirmar contraseña
                                  _buildPasswordField(
                                    label: 'Confirmar contraseña',
                                    controller: _confirmarContrasenaController,
                                    obscureText: _obscureConfirmPassword,
                                    onToggle: () => setState(() =>
                                        _obscureConfirmPassword =
                                            !_obscureConfirmPassword),
                                    validator: (v) {
                                      if (v != _contrasenaController.text) {
                                        return 'No coincide';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 30),

                                  // Botón de registro
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed:
                                          _isLoading ? null : _handleRegister,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF4FC3C3),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                      ),
                                      child: _isLoading
                                          ? const CircularProgressIndicator(
                                              color: Colors.white)
                                          : const Text(
                                              'Registrarse',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight:
                                                      FontWeight.bold),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Texto inferior
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        '¿Ya tiene cuenta? ',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        child: const Text(
                                          'Inicie sesión',
                                          style: TextStyle(
                                            color: Color(0xFF4FC3C3),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),

                            const Center(
                              child: Text(
                                'Copyright © 2025 D2L Corporation. All rights reserved.',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 11,
                                ),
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

  // 🔹 Campos de texto
  Widget _buildField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          style: const TextStyle(color: Colors.black, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          validator: validator ??
              (v) => v == null || v.isEmpty ? 'Requerido' : null,
        ),
      ],
    );
  }

  // 🔹 Campos de contraseña
  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          style: const TextStyle(color: Colors.black, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            suffixIcon: IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey[600],
              ),
              onPressed: onToggle,
            ),
          ),
          validator: validator ??
              (v) {
                if (v == null || v.isEmpty) return 'Ingrese una contraseña';
                if (v.length < 6) return 'Mínimo 6 caracteres';
                return null;
              },
        ),
      ],
    );
  }
}
