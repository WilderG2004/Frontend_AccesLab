import 'maestro_model.dart';

// ============================================
// MODELO DE USUARIO COMPLETO (BLINDADO)
// ============================================
class Usuario {
  final int id;
  final String username;
  final String email;
  final String nombres;
  final String apellido1;
  final String? apellido2;
  final String? direccion;
  final String? telefono;
  final String? numeroCelular;
  final String? campus;
  
  // Relaciones
  final TipoIdentificacion? tipoIdentificacion;
  final int? tipoId;
  final TipoSolicitante? tipoSolicitante;
  final int? solicitanteId;
  final Rol? rol;
  final int? rolId;
  final String? rolNombre;
  final String? tipoIdNombre;
  
  // Información adicional
  final bool? isAdmin;
  final List<Programa>? programas;

  Usuario({
    required this.id,
    required this.username,
    required this.email,
    required this.nombres,
    required this.apellido1,
    this.apellido2,
    this.direccion,
    this.telefono,
    this.numeroCelular,
    this.campus,
    this.tipoIdentificacion,
    this.tipoId,
    this.tipoSolicitante,
    this.solicitanteId,
    this.rol,
    this.rolId,
    this.rolNombre,
    this.tipoIdNombre,
    this.isAdmin,
    this.programas,
  });

  // ============================================================
  // 🔥 HELPER DE SEGURIDAD: ESTO SOLUCIONA EL ERROR "NULL IS NOT INT"
  // ============================================================
  static int parseIntSafe(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      if (value.isEmpty || value.toLowerCase() == 'null') return defaultValue;
      return int.tryParse(value) ?? defaultValue;
    }
    return defaultValue;
  }

  // Helper para booleanos seguros
  static bool parseBoolSafe(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }

  factory Usuario.fromJson(Map<String, dynamic> json) {
    // 1. Calcular ID del Rol de forma segura
    int safeRolId = 0;
    if (json['rol_id'] != null) {
      safeRolId = parseIntSafe(json['rol_id']);
    } else if (json['rol'] != null) {
      if (json['rol'] is Map) {
        safeRolId = parseIntSafe(json['rol']['id']);
      } else {
        safeRolId = parseIntSafe(json['rol']);
      }
    }
    // Fallback: si Rol_Id (PascalCase) viene del backend
    if (safeRolId == 0 && json['Rol_Id'] != null) {
      safeRolId = parseIntSafe(json['Rol_Id']);
    }

    // 2. Calcular Nombre del Rol
    String? safeRolNombre;
    if (json['rol_nombre'] != null) safeRolNombre = json['rol_nombre'].toString();
    else if (json['rol'] is Map && json['rol']['nombre'] != null) safeRolNombre = json['rol']['nombre'].toString();

    // 3. Calcular isAdmin de forma segura
    bool safeIsAdmin = parseBoolSafe(json['is_admin']) || parseBoolSafe(json['isAdmin']);
    // Si no es admin explícito pero el rol es 1, forzamos true
    if (!safeIsAdmin && safeRolId == 1) {
      safeIsAdmin = true;
    }

    return Usuario(
      // 🔥 BLINDAJE AQUÍ: Si el ID viene nulo, ponemos 0 en vez de crashear
      id: parseIntSafe(json['id'] ?? json['Usuario_Id'] ?? json['usuario_id']),
      
      username: json['username']?.toString() ?? json['Username']?.toString() ?? '',
      email: json['email']?.toString() ?? json['Email']?.toString() ?? '',
      nombres: json['nombres']?.toString() ?? json['Nombres']?.toString() ?? 'Sin Nombre',
      apellido1: json['apellido1']?.toString() ?? json['Apellido1']?.toString() ?? '',
      apellido2: json['apellido2']?.toString() ?? json['Apellido2']?.toString(),
      
      direccion: json['direccion']?.toString(),
      telefono: json['telefono']?.toString(),
      numeroCelular: json['numero_celular']?.toString(),
      campus: json['campus']?.toString(),
      
      // Manejo seguro de objetos anidados
      tipoIdentificacion: json['tipo_id'] is Map ? TipoIdentificacion.fromJson(json['tipo_id']) : null,
      
      // 🔥 BLINDAJE DE IDs
      tipoId: parseIntSafe(json['tipo_id'] ?? json['Tipo_Id']),
      
      tipoSolicitante: json['solicitante_id'] is Map ? TipoSolicitante.fromJson(json['solicitante_id']) : null,
      
      // 🔥 BLINDAJE DE IDs
      solicitanteId: parseIntSafe(json['solicitante_id']),
      
      rol: json['rol'] is Map ? Rol.fromJson(json['rol']) : null,
      rolId: safeRolId,
      rolNombre: safeRolNombre,
      
      tipoIdNombre: json['tipo_id_nombre']?.toString(),
      isAdmin: safeIsAdmin,
      
      programas: json['programas'] != null && json['programas'] is List
          ? (json['programas'] as List).map((p) => Programa.fromJson(p)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'nombres': nombres,
      'apellido1': apellido1,
      'apellido2': apellido2,
      'direccion': direccion,
      'telefono': telefono,
      'numero_celular': numeroCelular,
      'campus': campus,
      'tipo_id': tipoId,
      'solicitante_id': solicitanteId,
      'rol_id': rolId,
      'rol_nombre': rolNombre,
      'is_admin': isAdmin,
    };
  }

  // Getters útiles
  String get nombreCompleto {
    final nombre = '$nombres $apellido1';
    return apellido2 != null ? '$nombre $apellido2' : nombre;
  }

  String get iniciales {
    final primera = nombres.isNotEmpty ? nombres[0].toUpperCase() : '';
    final segunda = apellido1.isNotEmpty ? apellido1[0].toUpperCase() : '';
    return '$primera$segunda';
  }

  bool get esAdmin {
    if (isAdmin == true) return true;
    if (rolId == 1) return true;
    if (rolNombre?.toLowerCase() == 'admin' || rolNombre?.toLowerCase() == 'administrador') return true;
    return false;
  }

  String get rolDisplay {
    if (esAdmin) return 'Administrador';
    if (rolNombre != null && rolNombre!.isNotEmpty) return rolNombre!;
    if (rolId == 2) return 'Docente';
    if (rolId == 3) return 'Estudiante';
    return 'Usuario';
  }

  @override
  String toString() => nombreCompleto;

  // Método copyWith (sin cambios mayores, solo limpieza)
  Usuario copyWith({
    int? id,
    String? username,
    String? email,
    String? nombres,
    String? apellido1,
    String? apellido2,
    String? direccion,
    String? telefono,
    String? numeroCelular,
    String? campus,
    TipoIdentificacion? tipoIdentificacion,
    int? tipoId,
    TipoSolicitante? tipoSolicitante,
    int? solicitanteId,
    Rol? rol,
    int? rolId,
    String? rolNombre,
    String? tipoIdNombre,
    bool? isAdmin,
    List<Programa>? programas,
  }) {
    return Usuario(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      nombres: nombres ?? this.nombres,
      apellido1: apellido1 ?? this.apellido1,
      apellido2: apellido2 ?? this.apellido2,
      direccion: direccion ?? this.direccion,
      telefono: telefono ?? this.telefono,
      numeroCelular: numeroCelular ?? this.numeroCelular,
      campus: campus ?? this.campus,
      tipoIdentificacion: tipoIdentificacion ?? this.tipoIdentificacion,
      tipoId: tipoId ?? this.tipoId,
      tipoSolicitante: tipoSolicitante ?? this.tipoSolicitante,
      solicitanteId: solicitanteId ?? this.solicitanteId,
      rol: rol ?? this.rol,
      rolId: rolId ?? this.rolId,
      rolNombre: rolNombre ?? this.rolNombre,
      tipoIdNombre: tipoIdNombre ?? this.tipoIdNombre,
      isAdmin: isAdmin ?? this.isAdmin,
      programas: programas ?? this.programas,
    );
  }
}

// ============================================
// CLASES ADICIONALES (Requests & Programas)
// ============================================
class CreateUsuarioRequest {
  final String username;
  final String email;
  final String password;
  final String nombres;
  final String apellido1;
  final String? apellido2;
  final String? direccion;
  final String? telefono;
  final String? numeroCelular;
  final String? campus;
  final int tipoId;
  final int? solicitanteId;
  final int rolId;
  final bool isAdmin;

  CreateUsuarioRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.nombres,
    required this.apellido1,
    this.apellido2,
    this.direccion,
    this.telefono,
    this.numeroCelular,
    this.campus,
    required this.tipoId,
    this.solicitanteId,
    required this.rolId,
    this.isAdmin = false,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'email': email,
    'password': password,
    'nombres': nombres,
    'apellido1': apellido1,
    'apellido2': apellido2,
    'direccion': direccion,
    'telefono': telefono,
    'numero_celular': numeroCelular,
    'campus': campus,
    'tipo_id': tipoId,
    'solicitante_id': solicitanteId,
    'rol_id': rolId,
    'is_admin': isAdmin,
  };
}

class UpdateUsuarioRequest {
  final String? username;
  final String? email;
  final String? password;
  final String? nombres;
  final String? apellido1;
  final String? apellido2;
  final String? direccion;
  final String? telefono;
  final String? numeroCelular;
  final String? campus;
  final int? tipoId;
  final int? solicitanteId;
  final int? rolId;
  final bool? isAdmin;

  UpdateUsuarioRequest({
    this.username,
    this.email,
    this.password,
    this.nombres,
    this.apellido1,
    this.apellido2,
    this.direccion,
    this.telefono,
    this.numeroCelular,
    this.campus,
    this.tipoId,
    this.solicitanteId,
    this.rolId,
    this.isAdmin,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (username != null) data['username'] = username;
    if (email != null) data['email'] = email;
    if (password != null && password!.isNotEmpty) data['password'] = password;
    if (nombres != null) data['nombres'] = nombres;
    if (apellido1 != null) data['apellido1'] = apellido1;
    if (apellido2 != null) data['apellido2'] = apellido2;
    if (direccion != null) data['direccion'] = direccion;
    if (telefono != null) data['telefono'] = telefono;
    if (numeroCelular != null) data['numero_celular'] = numeroCelular;
    if (campus != null) data['campus'] = campus;
    if (tipoId != null) data['tipo_id'] = tipoId;
    if (solicitanteId != null) data['solicitante_id'] = solicitanteId;
    if (rolId != null) data['rol_id'] = rolId;
    if (isAdmin != null) data['is_admin'] = isAdmin;
    return data;
  }
}

class UsuarioPrograma {
  final int usuarioId;
  final int programaId;
  final String? nombrePrograma;
  final String? nombreUsuario;

  UsuarioPrograma({
    required this.usuarioId,
    required this.programaId,
    this.nombrePrograma,
    this.nombreUsuario,
  });

  factory UsuarioPrograma.fromJson(Map<String, dynamic> json) {
    return UsuarioPrograma(
      usuarioId: Usuario.parseIntSafe(json['usuario_id']),
      programaId: Usuario.parseIntSafe(json['programa_id']),
      nombrePrograma: json['nombre_programa'],
      nombreUsuario: json['nombre_usuario'],
    );
  }

  Map<String, dynamic> toJson() => {
    'usuario_id': usuarioId,
    'programa_id': programaId,
  };
}