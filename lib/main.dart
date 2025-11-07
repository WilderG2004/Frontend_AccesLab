import 'package:flutter/material.dart';
import 'package:login/Views/home_page.dart';
import 'package:provider/provider.dart';
import 'Providers/auth_provider.dart';
import 'Views/login_page.dart';
import 'Views/home_page_usuario.dart'; // Contiene DashboardPage
import 'Views/register_page.dart';
import 'Views/usuarios_page.dart';
import 'Views/laboratorios_page.dart';
import 'Views/objetos_page.dart';
import 'Views/reservas_page.dart';
import 'Views/reportes_pages.dart';
import 'Views/configuracion_pages.dart';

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
      ],
      child: MaterialApp(
        title: 'AccesLab',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginPage(),
          '/register': (context) => RegisterPage(),
          '/home': (context) => const DashboardPage(), // Admin - Este es el que está en home_page_usuario.dart (documento 3)
          '/home-usuario': (context) => const HomeUsuariosPage(), // Usuario - Este es el que está en home_page_usuario.dart (documento 4)
          '/usuarios': (context) => UsuariosPage(),
          '/laboratorios': (context) => LaboratoriosPage(),
          '/objetos': (context) => ObjetosPage(),
          '/reservas': (context) => ReservasPage(),
          '/reportes': (context) => ReportesPage(),
          '/configuracion': (context) => ConfiguracionPage(),
        },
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
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    await authProvider.initialize();

    if (!mounted) return;

    if (authProvider.isLoggedIn) {
      final initialRoute = authProvider.getInitialRoute();
      Navigator.of(context).pushReplacementNamed(initialRoute);
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.science,
              size: 100,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 24),
            Text(
              'AccesLab',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}