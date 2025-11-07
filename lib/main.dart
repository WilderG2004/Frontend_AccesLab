import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ⚠️ Asegúrate de que estos paths sean correctos
import 'service/auth_service.dart'; // Tu clase AuthService (Singleton)
import 'service/usuario_profile_provider.dart'; // Tu provider/service unificado

// Importaciones de páginas
import 'Views/login_page.dart';
// Mantengo HomePage, LoginPage y el resto de widgets auxiliares abajo

// ====================================================================
// === INICIALIZACIÓN DEL SERVICE (Singleton) ===
// ====================================================================
// Creamos una instancia única del AuthService para que el ProfileProvider la use
final AuthService authService = AuthService();

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 1. Inyectamos directamente el UsuarioProfileProvider.
    // Este provider asume ahora la responsabilidad de:
    // a) Verificar si hay un token guardado (estado de sesión).
    // b) Cargar los datos del perfil si el token existe.
    return ChangeNotifierProvider(
      // Nota: El constructor de UsuarioProfileProvider no recibe el token, 
      // sino que llama a AuthService para obtenerlo internamente.
      create: (_) => UsuarioProfileProvider(), 
      child: MaterialApp(
        title: 'AccesLab',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        // La clase AuthWrapper ahora solo escucha al UsuarioProfileProvider
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginPage(),
          '/home': (context) => const HomePage(), 
        },
      ),
    );
  }
}

// ====================================================================
// === CLASE ENVOLTORIA DE AUTENTICACIÓN Y CARGA DE DATOS ===
// ====================================================================

/// 🛡️ CLASE ENVOLTORIA DE AUTENTICACIÓN
/// Escucha el UsuarioProfileProvider para decidir qué mostrar.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  
  // Estado para controlar la carga inicial (si hay token al inicio)
  bool _isInitialLoading = true;
  
  @override
  void initState() {
    super.initState();
    // ⚠️ Importante: Cargar el perfil o verificar la sesión al inicio
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAuth();
    });
  }

  Future<void> _initializeAuth() async {
    final profileProvider = Provider.of<UsuarioProfileProvider>(context, listen: false);
    
    // Intenta cargar el perfil si hay un token guardado
    await profileProvider.cargarPerfil(); 
    
    setState(() {
      _isInitialLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<UsuarioProfileProvider>(context);

    // 1. Mostrar indicador de carga mientras se verifica el token inicial
    if (_isInitialLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(semanticsLabel: 'Verificando sesión')),
      );
    }

    // 2. Si el perfil se cargó con éxito (está autenticado)
    if (profileProvider.usuario != null) {
      return const HomePage(); 
    }

    // 3. Si no hay usuario (token expiró o no existe), mostrar login
    return const LoginPage();
  }
}


// ====================================================================
// === PÁGINAS (HOME y AUXILIARES) ===
// ====================================================================

/// 🏡 PÁGINA PRINCIPAL
class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<UsuarioProfileProvider>(context);
    
    // Si isLoading está activo, significa que se está reintentando cargar o actualizar
    if (profileProvider.isLoading && profileProvider.usuario == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Manejo de errores después de la carga inicial
    if (profileProvider.errorMessage != null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: Center(
              child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text('Error al cargar perfil: ${profileProvider.errorMessage}. Por favor, inicie sesión de nuevo.', style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
              )),
      );
    }
    
    final usuario = profileProvider.usuario;
    if (usuario == null) {
        // Redirigir al login si el usuario es nulo aquí (aunque AuthWrapper debería manejarlo)
        WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacementNamed('/login');
        });
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    // Usamos los campos del modelo Usuario
    final bool isAdmin = usuario.isAdmin;
    final String nombres = usuario.nombres;
    final String apellido1 = usuario.apellido1;
    final String correo = usuario.correoElectronico ?? "N/A";
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('AccesLab - Perfil'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Llamar directamente a AuthService para cerrar sesión y luego forzar recarga del perfil
              await authService.logout();
              // Actualizar el provider para reflejar que no hay usuario (intenta recargar o limpiar)
              await profileProvider.cargarPerfil();
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isAdmin ? Icons.security : Icons.person,
                  size: 100,
                  color: isAdmin ? Colors.red.shade700 : Colors.green,
                ),
                const SizedBox(height: 20),
                Text(
                  '¡Bienvenido, $nombres $apellido1!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          context,
                          icon: Icons.badge,
                          label: 'Rol Principal',
                          value: isAdmin ? 'ADMINISTRADOR' : 'ESTÁNDAR',
                          isAccent: isAdmin,
                        ),
                        _buildInfoRow(
                          context,
                          icon: Icons.email,
                          label: 'Correo',
                          value: correo,
                        ),
                        _buildInfoRow(
                            context,
                            icon: Icons.phone,
                            label: 'Teléfono',
                            value: usuario.numeroCelular ?? usuario.telefono ?? "N/A",
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Chip(
                            label: Text(
                              isAdmin ? 'ROL: ADMINISTRADOR' : 'ROL: ESTÁNDAR',
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: isAdmin ? Colors.red.shade400 : Colors.blue.shade400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para mostrar información
  Widget _buildInfoRow(BuildContext context, {required IconData icon, required String label, required String? value, bool isAccent = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: isAccent ? Colors.red.shade700 : Theme.of(context).colorScheme.primary),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label:',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  value ?? 'N/A',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}