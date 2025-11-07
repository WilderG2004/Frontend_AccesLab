import 'usuario_model.dart';

// ============================================
// RESPUESTA DE LOGIN
// ============================================
class AuthResponse {
  final String accessToken;
  final String refreshToken;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access'] ?? '',
      refreshToken: json['refresh'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access': accessToken,
      'refresh': refreshToken,
    };
  }
}

// ============================================
// REQUEST DE LOGIN
// ============================================
class LoginRequest {
  final String username;
  final String password;

  LoginRequest({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}

// ============================================
// DATOS DE SESIÓN (Token + Usuario)
// ============================================
class SessionData {
  final String accessToken;
  final String refreshToken;
  final Usuario usuario;

  SessionData({
    required this.accessToken,
    required this.refreshToken,
    required this.usuario,
  });

  factory SessionData.fromJson(Map<String, dynamic> json) {
    return SessionData(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      usuario: Usuario.fromJson(json['usuario']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'usuario': usuario.toJson(),
    };
  }

  bool get esAdmin => usuario.esAdmin;
}