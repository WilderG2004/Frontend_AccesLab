// Archivo maestro_model.dart

// ============================================
// TIPO DE IDENTIFICACIÓN
// ============================================
class TipoIdentificacion {
  final int tipoId;
  final String nombreTipoIdentificacion;

  TipoIdentificacion({
    required this.tipoId,
    required this.nombreTipoIdentificacion,
  });

  factory TipoIdentificacion.fromJson(Map<String, dynamic> json) {
    return TipoIdentificacion(
      tipoId: json['Tipo_Id'] ?? json['tipo_id'],
      nombreTipoIdentificacion: json['Nombre_Tipo_Identificacion'] ?? 
                                json['nombre_tipo_identificacion'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Tipo_Id': tipoId,
      'Nombre_Tipo_Identificacion': nombreTipoIdentificacion,
    };
  }

  @override
  String toString() => nombreTipoIdentificacion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TipoIdentificacion &&
          runtimeType == other.runtimeType &&
          tipoId == other.tipoId;

  @override
  int get hashCode => tipoId.hashCode;
}

// ============================================
// TIPO DE SOLICITANTE
// ============================================
class TipoSolicitante {
  final int solicitanteId;
  final String nombreSolicitante;

  TipoSolicitante({
    required this.solicitanteId,
    required this.nombreSolicitante,
  });

  factory TipoSolicitante.fromJson(Map<String, dynamic> json) {
    return TipoSolicitante(
      solicitanteId: json['Solicitante_Id'] ?? json['solicitante_id'],
      nombreSolicitante: json['Nombre_Solicitante'] ?? 
                         json['nombre_solicitante'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Solicitante_Id': solicitanteId,
      'Nombre_Solicitante': nombreSolicitante,
    };
  }

  @override
  String toString() => nombreSolicitante;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TipoSolicitante &&
          runtimeType == other.runtimeType &&
          solicitanteId == other.solicitanteId;

  @override
  int get hashCode => solicitanteId.hashCode;
}

// ============================================
// ROLES
// ============================================
class Rol {
  final int rolId;
  final String nombreRol;

  Rol({required this.rolId, required this.nombreRol});

  factory Rol.fromJson(Map<String, dynamic> json) {
    return Rol(
      rolId: json['Rol_Id'] ?? json['rol_id'],
      nombreRol: json['Nombre_Roles'] ?? json['nombre_roles'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Rol_Id': rolId,
      'Nombre_Roles': nombreRol,
    };
  }

  @override
  String toString() => nombreRol;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Rol &&
          runtimeType == other.runtimeType &&
          rolId == other.rolId;

  @override
  int get hashCode => rolId.hashCode;
}

// ============================================
// FACULTADES
// ============================================
class Facultad {
  final int facultadId;
  final String nombreFacultad;

  Facultad({required this.facultadId, required this.nombreFacultad});

  factory Facultad.fromJson(Map<String, dynamic> json) {
    return Facultad(
      facultadId: json['Facultad_Id'] ?? json['facultad_id'],
      nombreFacultad: json['Nombre_Facultad'] ?? json['nombre_facultad'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Facultad_Id': facultadId,
      'Nombre_Facultad': nombreFacultad,
    };
  }

  @override
  String toString() => nombreFacultad;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Facultad &&
          runtimeType == other.runtimeType &&
          facultadId == other.facultadId;

  @override
  int get hashCode => facultadId.hashCode;
}

// ============================================
// PROGRAMAS
// ============================================
class Programa {
  final int programaId;
  final String nombrePrograma;
  final Facultad? facultad;
  final int? facultadId;

  Programa({
    required this.programaId,
    required this.nombrePrograma,
    this.facultad,
    this.facultadId,
  });

  factory Programa.fromJson(Map<String, dynamic> json) {
    return Programa(
      programaId: json['Programa_Id'] ?? json['programa_id'],
      nombrePrograma: json['Nombre_Programa'] ?? json['nombre_programa'] ?? '',
      facultad: json['Facultad_Id'] is Map 
          ? Facultad.fromJson(json['Facultad_Id'])
          : null,
      facultadId: json['Facultad_Id'] is int 
          ? json['Facultad_Id'] 
          : json['facultad_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Programa_Id': programaId,
      'Nombre_Programa': nombrePrograma,
      'Facultad_Id': facultadId ?? facultad?.facultadId,
    };
  }

  @override
  String toString() => nombrePrograma;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Programa &&
          runtimeType == other.runtimeType &&
          programaId == other.programaId;

  @override
  int get hashCode => programaId.hashCode;
}

// ============================================
// ESTADOS
// ============================================
class Estado {
  final int estadoId;
  final String nombreEstado;

  Estado({required this.estadoId, required this.nombreEstado});

  factory Estado.fromJson(Map<String, dynamic> json) {
    return Estado(
      estadoId: json['Estado_Id'] ?? json['estado_id'],
      nombreEstado: json['Nombre_Estado'] ?? json['nombre_estado'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Estado_Id': estadoId,
      'Nombre_Estado': nombreEstado,
    };
  }

  @override
  String toString() => nombreEstado;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Estado &&
          runtimeType == other.runtimeType &&
          estadoId == other.estadoId;

  @override
  int get hashCode => estadoId.hashCode;
}

// ============================================
// CATEGORÍAS
// ============================================
class Categoria {
  final int categoriaId;
  final String nombreCategoria;

  Categoria({required this.categoriaId, required this.nombreCategoria});

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      categoriaId: json['Categoria_Id'] ?? json['categoria_id'],
      nombreCategoria: json['Nombre_Categoria'] ?? json['nombre_categoria'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Categoria_Id': categoriaId,
      'Nombre_Categoria': nombreCategoria,
    };
  }

  @override
  String toString() => nombreCategoria;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Categoria &&
          runtimeType == other.runtimeType &&
          categoriaId == other.categoriaId;

  @override
  int get hashCode => categoriaId.hashCode;
}

// ============================================
// OBJETOS (General)
// ============================================
class Objeto {
  final int objetoId;
  final String nombreObjeto;
  final Categoria? categoria;
  final int? categoriaId;
  final String? descripcion;
  final int? cantStock;
  final String? imagenUrl;
  final bool activo;

  Objeto({
    required this.objetoId,
    required this.nombreObjeto,
    this.categoria,
    this.categoriaId,
    this.descripcion,
    this.cantStock,
    this.imagenUrl,
    this.activo = true,
  });

  factory Objeto.fromJson(Map<String, dynamic> json) {
    return Objeto(
      objetoId: json['Objetos_Id'] ?? json['objetos_id'],
      nombreObjeto: json['Nombre_Objetos'] ?? json['nombre_objetos'] ?? '',
      categoria: json['Categoria_Id'] is Map 
          ? Categoria.fromJson(json['Categoria_Id'])
          : null,
      categoriaId: json['Categoria_Id'] is int 
          ? json['Categoria_Id']
          : json['categoria_id'],
      descripcion: json['Descripcion'] ?? json['descripcion'],
      cantStock: json['Cant_Stock'] ?? json['cant_stock'],
      imagenUrl: json['Imagen_Url'] ?? json['imagen_url'],
      activo: json['Activo'] ?? json['activo'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Objetos_Id': objetoId,
      'Nombre_Objetos': nombreObjeto,
      'Categoria_Id': categoriaId ?? categoria?.categoriaId,
      'Descripcion': descripcion,
      'Cant_Stock': cantStock,
      'Imagen_Url': imagenUrl,
      'Activo': activo,
    };
  }

  bool get disponible => (cantStock ?? 0) > 0 && activo;

  @override
  String toString() => nombreObjeto;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Objeto &&
          runtimeType == other.runtimeType &&
          objetoId == other.objetoId;

  @override
  int get hashCode => objetoId.hashCode;
}

// ============================================
// OBJETOS SOLICITADOS (Para la Reserva) 👈 CLASE AÑADIDA/CORREGIDA
// Esta clase resuelve los errores en tu 'reserva_Page'
// ============================================
class ObjetoSolicitado {
  final int? objetoId; // Id si es un objeto existente, null si es nuevo
  final String nombreObjeto;
  final int cantidad; // El getter 'cantidad' que faltaba
  final String? descripcionObjeto; // La descripción opcional para objetos nuevos

  ObjetoSolicitado({
    this.objetoId,
    required this.nombreObjeto,
    required this.cantidad,
    this.descripcionObjeto,
  });

  // Puedes añadir un factory constructor si necesitas deserializar ObjetoSolicitado desde JSON
  factory ObjetoSolicitado.fromJson(Map<String, dynamic> json) {
    return ObjetoSolicitado(
      objetoId: json['objetos_id'],
      nombreObjeto: json['nombre_objeto'] ?? '',
      cantidad: json['Cantidad_Objetos'] ?? json['cantidad'] ?? 0,
      descripcionObjeto: json['descripcion_objeto'],
    );
  }

  // Se añade un método toJson, necesario para el mapeo que haces en _crearSolicitud
  Map<String, dynamic> toJson() {
    return {
      if (objetoId != null) 'objetos_id': objetoId,
      'nombre_objeto': nombreObjeto,
      'Cantidad_Objetos': cantidad,
      if (descripcionObjeto != null) 'descripcion_objeto': descripcionObjeto,
    };
  }

  @override
  String toString() => '$nombreObjeto (x$cantidad)';
}


// ============================================
// LABORATORIOS
// ============================================
class Laboratorio {
  final int laboratorioId;
  final String nombreLaboratorio;
  final int capacidad;
  final String ubicacion;

  Laboratorio({
    required this.laboratorioId,
    required this.nombreLaboratorio,
    required this.capacidad,
    required this.ubicacion,
  });

  factory Laboratorio.fromJson(Map<String, dynamic> json) {
    return Laboratorio(
      laboratorioId: json['Laboratorio_Id'] ?? json['laboratorio_id'],
      nombreLaboratorio: json['Nombre_Laboratorio'] ?? json['nombre_laboratorio'] ?? '',
      capacidad: json['Capacidad'] ?? json['capacidad'] ?? 0,
      ubicacion: json['Ubicacion'] ?? json['ubicacion'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Laboratorio_Id': laboratorioId,
      'Nombre_Laboratorio': nombreLaboratorio,
      'Capacidad': capacidad,
      'Ubicacion': ubicacion,
    };
  }

  @override
  String toString() => nombreLaboratorio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Laboratorio &&
          runtimeType == other.runtimeType &&
          laboratorioId == other.laboratorioId;

  @override
  int get hashCode => laboratorioId.hashCode;
}

// ============================================
// HORARIOS DE LABORATORIO
// ============================================
class HorarioLaboratorio {
  final int horarioId;
  final Laboratorio? laboratorio;
  final int? laboratorioId;
  final String diaSemana;
  final DateTime horaInicio;
  final DateTime horaFin;

  HorarioLaboratorio({
    required this.horarioId,
    this.laboratorio,
    this.laboratorioId,
    required this.diaSemana,
    required this.horaInicio,
    required this.horaFin,
  });

  factory HorarioLaboratorio.fromJson(Map<String, dynamic> json) {
    return HorarioLaboratorio(
      horarioId: json['Horario_Id'] ?? json['horario_id'],
      laboratorio: json['Laboratorio_Id'] is Map 
          ? Laboratorio.fromJson(json['Laboratorio_Id'])
          : null,
      laboratorioId: json['Laboratorio_Id'] is int 
          ? json['Laboratorio_Id']
          : json['laboratorio_id'],
      diaSemana: json['Dia_Semana'] ?? json['dia_semana'] ?? '',
      horaInicio: DateTime.parse(json['Hora_Inicio'] ?? json['hora_inicio']),
      horaFin: DateTime.parse(json['Hora_Fin'] ?? json['hora_fin']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Horario_Id': horarioId,
      'Laboratorio_Id': laboratorioId ?? laboratorio?.laboratorioId,
      'Dia_Semana': diaSemana,
      'Hora_Inicio': horaInicio.toIso8601String(),
      'Hora_Fin': horaFin.toIso8601String(),
    };
  }

  String get rangoHorario {
    final inicio = '${horaInicio.hour.toString().padLeft(2, '0')}:${horaInicio.minute.toString().padLeft(2, '0')}';
    final fin = '${horaFin.hour.toString().padLeft(2, '0')}:${horaFin.minute.toString().padLeft(2, '0')}';
    return '$inicio - $fin';
  }

  @override
  String toString() => '$diaSemana $rangoHorario';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HorarioLaboratorio &&
          runtimeType == other.runtimeType &&
          horarioId == other.horarioId;

  @override
  int get hashCode => horarioId.hashCode;
}

// ============================================
// TIPO DE SERVICIO
// ============================================
class TipoServicio {
  final int tipoServicioId;
  final String nombreTipoServicio;

  TipoServicio({required this.tipoServicioId, required this.nombreTipoServicio});

  factory TipoServicio.fromJson(Map<String, dynamic> json) {
    return TipoServicio(
      tipoServicioId: json['Tipo_Servicio_Id'] ?? json['tipo_servicio_id'],
      nombreTipoServicio: json['Nombre_Tipo_Servicio'] ?? json['nombre_tipo_servicio'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Tipo_Servicio_Id': tipoServicioId,
      'Nombre_Tipo_Servicio': nombreTipoServicio,
    };
  }

  @override
  String toString() => nombreTipoServicio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TipoServicio &&
          runtimeType == other.runtimeType &&
          tipoServicioId == other.tipoServicioId;

  @override
  int get hashCode => tipoServicioId.hashCode;
}

// ============================================
// FRECUENCIA DE SERVICIO
// ============================================
class FrecuenciaServicio {
  final int frecuenciaServicioId;
  final String nombreFrecuenciaServicio;

  FrecuenciaServicio({
    required this.frecuenciaServicioId,
    required this.nombreFrecuenciaServicio,
  });

  factory FrecuenciaServicio.fromJson(Map<String, dynamic> json) {
    return FrecuenciaServicio(
      frecuenciaServicioId: json['Frecuencia_Servicio_Id'] ?? json['frecuencia_servicio_id'],
      nombreFrecuenciaServicio: json['Nombre_Frecuencia_Servicio'] ?? 
                               json['nombre_frecuencia_servicio'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Frecuencia_Servicio_Id': frecuenciaServicioId,
      'Nombre_Frecuencia_Servicio': nombreFrecuenciaServicio,
    };
  }

  @override
  String toString() => nombreFrecuenciaServicio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrecuenciaServicio &&
          runtimeType == other.runtimeType &&
          frecuenciaServicioId == other.frecuenciaServicioId;

  @override
  int get hashCode => frecuenciaServicioId.hashCode;
}