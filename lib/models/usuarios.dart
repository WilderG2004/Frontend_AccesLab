// -------------------------------------------------------------------
// --- CLASE DE UNIÓN (USUARIOS_ROLES) ---
// -------------------------------------------------------------------

class UsuariosRoles {
  final int usuarioId;
  final int rolId;

  UsuariosRoles({
    required this.usuarioId,
    required this.rolId,
  });

  // Deserialización: Crea la instancia desde el JSON recibido
  factory UsuariosRoles.fromJson(Map<String, dynamic> json) {
    return UsuariosRoles(
      usuarioId: json['USUARIO_ID'] as int,
      rolId: json['ROL_ID'] as int,
    );
  }

  // Serialización: Convierte la instancia a JSON para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      'USUARIO_ID': usuarioId,
      'ROL_ID': rolId,
    };
  }
}

// -------------------------------------------------------------------
// --- MODELO DE ASOCIACIÓN PARA PROGRAMAS (USUARIOS_PROGRAMAS) ---
// -------------------------------------------------------------------

class UsuariosProgramas {
  final int usuarioId;
  final int programaId;

  UsuariosProgramas({
    required this.usuarioId,
    required this.programaId,
  });

  // Deserialización: Crea la instancia desde el JSON recibido
  factory UsuariosProgramas.fromJson(Map<String, dynamic> json) {
    return UsuariosProgramas(
      usuarioId: json['USUARIO_ID'] as int,
      programaId: json['PROGRAMA_ID'] as int,
    );
  }

  // Serialización: Convierte la instancia a JSON para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      'USUARIO_ID': usuarioId,
      'PROGRAMA_ID': programaId,
    };
  }
}


// -------------------------------------------------------------------
// --- CLASE DE PERFIL (USUARIOS) ---
// -------------------------------------------------------------------

class Usuario {
  final int usuarioId; 
  final int tipoId; 
  final int? solicitanteId; 

  // Relaciones ManyToMany: Se manejarán como listas de IDs.
  // Si tu API devuelve los objetos completos de Rol/Programa, 
  // el tipo debería ser List<Rol> y List<Programa>
  final List<int> rolesIds; 
  final List<int> programasIds; 

  // Campos
  final String nombres;
  final String apellido1;
  final String? apellido2; 
  final String? correoElectronico; 
  final String? direccion; 
  final String? campus; 

  // DecimalField en Django se mapea a String o double/int en Dart
  final String? telefono; 
  final String? numeroCelular; 
  
  // Campo calculado (@property is_admin)
  final bool isAdmin; 


  Usuario({
    required this.usuarioId,
    required this.tipoId,
    this.solicitanteId,
    required this.nombres,
    required this.apellido1,
    this.apellido2,
    this.correoElectronico,
    this.direccion,
    this.telefono,
    this.numeroCelular,
    this.campus,
    required this.rolesIds,
    required this.programasIds,
    required this.isAdmin,
  });

  // --- Función auxiliar para parsear listas (útil para ManyToMany) ---
  static List<int> _parseIds(dynamic data) {
    if (data == null) return [];
    if (data is List) {
        // Asumiendo que el JSON devuelve una lista de enteros (IDs)
        return data.cast<int>(); 
    }
    return [];
  }

  // --- Método fromJson (Para recibir datos de la API) ---
  factory Usuario.fromJson(Map<String, dynamic> json) {
    // Manejo del campo OneToOne (Usuario_Id). Asumo que es un int plano o un objeto con 'id'/'pk'.
    final userPk = json['USUARIO_ID'] is Map 
        ? (json['USUARIO_ID']['pk'] ?? json['USUARIO_ID']['id']) as int 
        : json['USUARIO_ID'] as int;


    return Usuario(
      usuarioId: userPk,
      tipoId: json['TIPO_ID'] as int,
      solicitanteId: json['SOLICITANTE_ID'] as int?, 
      nombres: json['NOMBRES'] as String,
      apellido1: json['APELLIDO1'] as String,
      apellido2: json['APELLIDO2'] as String?,
      correoElectronico: json['CORREO_ELECTRONICO'] as String?,
      direccion: json['DIRECCION'] as String?,
      telefono: json['TELEFONO']?.toString(), 
      numeroCelular: json['NUMERO_CELULAR']?.toString(), 
      campus: json['CAMPUS'] as String?,
      
      // Uso de la función auxiliar para las relaciones ManyToMany
      rolesIds: _parseIds(json['Roles']), 
      programasIds: _parseIds(json['Programas']), 

      // Campo calculado
      isAdmin: json['is_admin'] as bool? ?? false, 
    );
  }

  // --- Método toJson (Para enviar datos a la API) ---
  Map<String, dynamic> toJson() {
    return {
      'TIPO_ID': tipoId,
      'SOLICITANTE_ID': solicitanteId,
      'NOMBRES': nombres,
      'APELLIDO1': apellido1,
      'APELLIDO2': apellido2,
      'CORREO_ELECTRONICO': correoElectronico,
      'DIRECCION': direccion,
      'TELEFONO': telefono,
      'NUMERO_CELULAR': numeroCelular,
      'CAMPUS': campus,
      // Para relaciones ManyToMany, enviamos listas de IDs
      'Roles': rolesIds,
      'Programas': programasIds,
    };
  }
}