import 'maestro_model.dart';

// ============================================
// MODELO DE USUARIO COMPLETO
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

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      nombres: json['nombres'] ?? '',
      apellido1: json['apellido1'] ?? '',
      apellido2: json['apellido2'],
      direccion: json['direccion'],
      telefono: json['telefono']?.toString(),
      numeroCelular: json['numero_celular']?.toString(),
      campus: json['campus'],
      
      // Relaciones
      tipoIdentificacion: json['tipo_id'] is Map 
          ? TipoIdentificacion.fromJson(json['tipo_id'])
          : null,
      tipoId: json['tipo_id'] is int ? json['tipo_id'] : null,
      tipoSolicitante: json['solicitante_id'] is Map
          ? TipoSolicitante.fromJson(json['solicitante_id'])
          : null,
      solicitanteId: json['solicitante_id'] is int ? json['solicitante_id'] : null,
      
      rolId: json['rol_id'],
      rolNombre: json['rol_nombre'],
      tipoIdNombre: json['tipo_id_nombre'],
      isAdmin: json['is_admin'],
      
      programas: json['programas'] != null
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

  bool get esAdmin => rolId == 1 || isAdmin == true;

  @override
  String toString() => nombreCompleto;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Usuario &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  // Método para copiar con cambios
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
// MODELO PARA CREAR/ACTUALIZAR USUARIO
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

  Map<String, dynamic> toJson() {
    return {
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
}

// ============================================
// MODELO PARA ACTUALIZAR USUARIO
// ============================================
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

// ============================================
// MODELO DE USUARIO-PROGRAMA
// ============================================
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
      usuarioId: json['usuario_id'],
      programaId: json['programa_id'],
      nombrePrograma: json['nombre_programa'],
      nombreUsuario: json['nombre_usuario'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usuario_id': usuarioId,
      'programa_id': programaId,
    };
  }
}