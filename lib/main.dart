import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:login/Providers/auth_provider.dart';
import 'package:login/Providers/reporte_provider.dart';
import 'package:login/Service/reporte_service.dart';
import 'package:login/Views/login_page.dart';
import 'package:login/Views/register_page.dart';
import 'package:login/Views/home_page.dart'; // Admin Dashboard
import 'package:login/Views/home_page_usuario.dart'; // Usuario Dashboard
import 'package:login/Views/usuarios_page.dart';
import 'package:login/Views/laboratorios_page.dart';
import 'package:login/Views/objetos_page.dart';
import 'package:login/Views/reservas_page.dart';
import 'package:login/Views/reportes_pages.dart';
import 'package:login/Views/configuracion_pages.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
  ChangeNotifierProvider(create: (_) => AuthProvider()),
  ChangeNotifierProxyProvider<AuthProvider, ReporteProvider>(
    create: (_) => ReporteProvider(
      reporteService: ReporteService(
        baseUrl: 'http://127.0.0.1:8000/api',
        getToken: () => '',
      ),
    ),
    update: (_, auth, reporte) {
      // Reutilizar la instancia existente de ReporteProvider y solo actualizar el token del servicio.
      if (reporte != null) {
        reporte.updateToken(auth.accessToken ?? '');
        return reporte;
      }

      // En caso de que aún no exista, crear una nueva instancia.
      return ReporteProvider(
        reporteService: ReporteService(
          baseUrl: 'http://127.0.0.1:8000/api',
          getToken: () => auth.accessToken ?? '',
        ),
      );
    },
  ),
],
      child: MaterialApp(
        title: 'AccesLab - UCC',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSwatch(
            primarySwatch: const MaterialColor(
              0xFF2C3E50,
              <int, Color>{
                50: Color(0xFFE4E8ED),
                100: Color(0xFFBCC6D3),
                200: Color(0xFF8F9EB4),
                300: Color(0xFF627595),
                400: Color(0xFF42567F),
                500: Color(0xFF2C3E50),
                600: Color(0xFF273748),
                700: Color(0xFF212E3E),
                800: Color(0xFF1B2635),
                900: Color(0xFF101925),
              },
            ),
          ).copyWith(
            secondary: const Color(0xFF4FC3C3),
          ),
          fontFamily: 'Roboto',
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: const SplashScreen(),
        
        // ============================================
        // ✅ CAMBIO CRÍTICO: Usar onGenerateRoute
        // ============================================
        // Esto asegura que todas las rutas tengan acceso
        // a los Providers definidos en MultiProvider
        onGenerateRoute: (settings) {
          debugPrint('📍 Navegando a: ${settings.name}');
          
          switch (settings.name) {
            case '/login':
              return MaterialPageRoute(
                builder: (_) => const LoginPage(),
                settings: settings,
              );
              
            case '/register':
              return MaterialPageRoute(
                builder: (_) => const RegisterPage(),
                settings: settings,
              );
              
            case '/home':
              return MaterialPageRoute(
                builder: (_) => const HomePage(),
                settings: settings,
              );
              
            case '/home-usuario':
              return MaterialPageRoute(
                builder: (_) => const HomeUsuariosPage(),
                settings: settings,
              );
              
            case '/usuarios':
              return MaterialPageRoute(
                builder: (_) => const UsuariosPage(),
                settings: settings,
              );
              
            case '/laboratorios':
              return MaterialPageRoute(
                builder: (_) => const LaboratoriosPage(),
                settings: settings,
              );
              
            case '/objetos':
              return MaterialPageRoute(
                builder: (_) => const ObjetosPage(),
                settings: settings,
              );
              
            case '/reservas':
              return MaterialPageRoute(
                builder: (_) => const ReservasPage(),
                settings: settings,
              );
              
            case '/reportes':
              return MaterialPageRoute(
                builder: (_) => const ReportesPage(),
                settings: settings,
              );
              
            case '/configuracion':
              return MaterialPageRoute(
                builder: (_) => const ConfiguracionPage(),
                settings: settings,
              );
              
            default:
              // Ruta por defecto si no se encuentra la ruta solicitada
              debugPrint('⚠️  Ruta no encontrada: ${settings.name}');
              return MaterialPageRoute(
                builder: (_) => const LoginPage(),
                settings: settings,
              );
          }
        },
        
        // ============================================
        // NOTA: Ya no usamos "routes: {}" porque
        // onGenerateRoute tiene prioridad y nos da
        // más control sobre la navegación
        // ============================================
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      // Inicializar y verificar sesión guardada
      await authProvider.initialize();
      
      // Pequeña espera para mostrar el splash (opcional)
      await Future.delayed(const Duration(milliseconds: 1500));

      if (!mounted) return;

      // Redirigir según estado de autenticación
      if (authProvider.isLoggedIn) {
        final initialRoute = authProvider.getInitialRoute();
        debugPrint('✅ Usuario logueado, redirigiendo a: $initialRoute');
        Navigator.of(context).pushReplacementNamed(initialRoute);
      } else {
        debugPrint('⚠️  Usuario no logueado, redirigiendo a /login');
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      debugPrint('❌ Error en inicialización: $e');
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C3E50),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo con animación
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4FC3C3),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4FC3C3).withOpacity(0.3),
                          blurRadius: 30,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.science,
                      color: Colors.white,
                      size: 80,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            
            // Título con fade in
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeIn,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: child,
                );
              },
              child: const Column(
                children: [
                  Text(
                    'AccesLab',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Sistema de Gestión de Laboratorios',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
            
            // Indicador de carga
            const SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4FC3C3)),
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 20),
            
            const Text(
              'Inicializando...',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.domain, color: Colors.white54, size: 20),
                SizedBox(width: 8),
                Text(
                  'Universidad Cooperativa de Colombia',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '© ${DateTime.now().year} AccesLab',
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}