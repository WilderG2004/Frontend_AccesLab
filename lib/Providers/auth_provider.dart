import 'dart:async'; // ✅ AGREGAR ESTA LÍNEA
import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../models/usuario_model.dart';
import '../service/auth_service.dart';
import '../core/errors/exceptions.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  // Estado
  SessionData? _sessionData;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;
  bool _isInitializing = true; // ✅ AGREGAR ESTE CAMPO

  // Getters
  SessionData? get sessionData => _sessionData;
  Usuario? get usuario => _sessionData?.usuario;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _sessionData != null;
  bool get isAdmin => _sessionData?.esAdmin ?? false;
  bool get isInitialized => _isInitialized;
  String? get accessToken => _sessionData?.accessToken;

  // ============================================
  // INICIALIZAR (Verificar sesión guardada)
  // ============================================
  Future<void> initialize() async {
    if (_isInitialized) return;

    print('🔄 AuthProvider.initialize() - Iniciando...'); // ✅ AGREGAR LOG
    _isInitializing = true; // ✅ MARCAR COMO INICIALIZANDO
    _setLoading(true);
    
    try {
      final savedSession = await _authService.getSavedSession();
      if (savedSession != null) {
        print('🔑 Sesión guardada encontrada'); // ✅ AGREGAR LOG
        // Verificar que el token siga siendo válido
        try {
          final usuario = await _authService.getMe(savedSession.accessToken);
          _sessionData = savedSession.copyWith(usuario: usuario);
          print('✅ Usuario cargado desde sesión guardada: ${usuario.nombreCompleto}'); // ✅ AGREGAR LOG
        } catch (e) {
          print('⚠️  Token expirado, intentando refrescar...'); // ✅ AGREGAR LOG
          // Si el token no es válido, intentar refrescar
          try {
            final newAccessToken = await _authService.refreshToken(savedSession.refreshToken);
            final usuario = await _authService.getMe(newAccessToken);
            _sessionData = SessionData(
              accessToken: newAccessToken,
              refreshToken: savedSession.refreshToken,
              usuario: usuario,
            );
            print('✅ Token refrescado exitosamente'); // ✅ AGREGAR LOG
          } catch (e) {
            print('❌ Error al refrescar token: $e'); // ✅ AGREGAR LOG
            // Si falla el refresh, cerrar sesión
            await _authService.logout();
            _sessionData = null;
          }
        }
      } else {
        print('⚠️  No hay sesión guardada'); // ✅ AGREGAR LOG
      }
      _isInitialized = true;
    } catch (e) {
      debugPrint('❌ Error al inicializar sesión: $e');
      _sessionData = null;
      _isInitialized = true;
    } finally {
      _isInitializing = false; // ✅ MARCAR COMO FINALIZADO
      _setLoading(false);
      
      // ✅ AGREGAR: Notificar solo después de terminar la inicialización
      scheduleMicrotask(() {
        if (!_isInitializing) {
          notifyListeners();
        }
      });
      
      print('✅ AuthProvider.initialize() - Completado'); // ✅ AGREGAR LOG
    }
  }

  // ============================================
  // LOGIN
  // ============================================
  Future<bool> login(String username, String password) async {
    _clearError();
    _setLoading(true);

    try {
      final request = LoginRequest(
        username: username,
        password: password,
      );

      _sessionData = await _authService.login(request);
      _setLoading(false);
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Error inesperado: $e');
      _setLoading(false);
      return false;
    }
  }

  // ============================================
  // LOGOUT
  // ============================================
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _sessionData = null;
      _clearError();
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  // ============================================
  // ACTUALIZAR PERFIL
  // ============================================
  Future<bool> updateProfile(UpdateUsuarioRequest request) async {
    if (_sessionData == null) return false;

    _clearError();
    _setLoading(true);

    try {
      final updatedUsuario = await _authService.updateMe(
        request,
        _sessionData!.accessToken,
      );

      _sessionData = SessionData(
        accessToken: _sessionData!.accessToken,
        refreshToken: _sessionData!.refreshToken,
        usuario: updatedUsuario,
      );

      _setLoading(false);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Error al actualizar perfil: $e');
      _setLoading(false);
      return false;
    }
  }

  // ============================================
  // REFRESCAR TOKEN
  // ============================================
  Future<bool> refreshAccessToken() async {
    if (_sessionData == null) return false;

    try {
      final newAccessToken = await _authService.refreshToken(_sessionData!.refreshToken);
      
      _sessionData = SessionData(
        accessToken: newAccessToken,
        refreshToken: _sessionData!.refreshToken,
        usuario: _sessionData!.usuario,
      );

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error al refrescar token: $e');
      await logout();
      return false;
    }
  }

  // ============================================
  // RECARGAR DATOS DEL USUARIO
  // ============================================
  Future<void> reloadUser() async {
    if (_sessionData == null) return;

    try {
      final usuario = await _authService.getMe(_sessionData!.accessToken);
      _sessionData = SessionData(
        accessToken: _sessionData!.accessToken,
        refreshToken: _sessionData!.refreshToken,
        usuario: usuario,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error al recargar usuario: $e');
    }
  }

  // ============================================
  // MÉTODOS AUXILIARES
  // ============================================
  // ✅ MODIFICAR ESTE MÉTODO COMPLETO
  void _setLoading(bool value) {
    if (_isLoading == value) return; // ✅ Evitar cambios innecesarios
    
    _isLoading = value;
    
    // ✅ CAMBIO CRÍTICO: No notificar durante la inicialización
    if (!_isInitializing) {
      scheduleMicrotask(() {
        notifyListeners();
      });
    }
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // ============================================
  // VERIFICAR ROL ESPECÍFICO
  // ============================================
  bool hasRole(int rolId) {
    return usuario?.rolId == rolId;
  }

  // ============================================
  // OBTENER RUTA INICIAL SEGÚN ROL
  // ============================================
  String getInitialRoute() {
    if (usuario == null) return '/login';
    
    print('🔐 Verificando ruta para usuario: ${usuario!.username}');
    print('   - rolId: ${usuario!.rolId}');
    print('   - isAdmin: ${usuario!.isAdmin}');
    print('   - esAdmin getter: ${usuario!.esAdmin}');
    
    if (usuario!.esAdmin) {
      print('   ➜ Redirigiendo a /home (Admin)');
      return '/home';
    }
    
    print('   ➜ Redirigiendo a /home-usuario (Estudiante)');
    return '/home-usuario';
  }
}

// Extension para SessionData copyWith
extension SessionDataCopyWith on SessionData {
  SessionData copyWith({
    String? accessToken,
    String? refreshToken,
    Usuario? usuario,
  }) {
    return SessionData(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      usuario: usuario ?? this.usuario,
    );
  }
}