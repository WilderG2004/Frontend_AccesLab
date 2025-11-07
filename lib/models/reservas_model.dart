import 'usuario_model.dart';
import 'maestro_model.dart';

// ============================================
// ENTREGAS
// ============================================
class Entrega {
  final int entregaId;
  final DateTime fechaEntrega;
  final DateTime horaEntrega;
  final String observacionEntrega;
  final FrecuenciaServicio? frecuenciaServicio;
  final int? frecuenciaServicioId;

  Entrega({
    required this.entregaId,
    required this.fechaEntrega,
    required this.horaEntrega,
    required this.observacionEntrega,
    this.frecuenciaServicio,
    this.frecuenciaServicioId,
  });

  factory Entrega.fromJson(Map<String, dynamic> json) {
    return Entrega(
      entregaId: json['Entrega_Id'] ?? json['entrega_id'],
      fechaEntrega: DateTime.parse(json['Fecha_Entrega'] ?? json['fecha_entrega']),
      horaEntrega: DateTime.parse(json['Hora_Entrega'] ?? json['hora_entrega']),
      observacionEntrega: json['Observacion_Entrega'] ?? json['observacion_entrega'] ?? '',
      frecuenciaServicio: json['Frecuencia_Servicio_Id'] is Map
          ? FrecuenciaServicio.fromJson(json['Frecuencia_Servicio_Id'])
          : null,
      frecuenciaServicioId: json['Frecuencia_Servicio_Id'] is int
          ? json['Frecuencia_Servicio_Id']
          : json['frecuencia_servicio_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'Entrega_Id': entregaId,
    'Fecha_Entrega': fechaEntrega.toIso8601String(),
    'Hora_Entrega': horaEntrega.toIso8601String(),
    'Observacion_Entrega': observacionEntrega,
    'Frecuencia_Servicio_Id': frecuenciaServicioId ?? frecuenciaServicio?.frecuenciaServicioId,
  };
}

// ============================================
// DEVOLUCIONES
// ============================================
class Devolucion {
  final int devolucionId;
  final DateTime fechaDevolucion;
  final DateTime horaDevolucion;
  final String observacionesDevolucion;

  Devolucion({
    required this.devolucionId,
    required this.fechaDevolucion,
    required this.horaDevolucion,
    required this.observacionesDevolucion,
  });

  factory Devolucion.fromJson(Map<String, dynamic> json) {
    return Devolucion(
      devolucionId: json['Devolucion_Id'] ?? json['devolucion_id'],
      fechaDevolucion: DateTime.parse(json['Fecha_Devolucion'] ?? json['fecha_devolucion']),
      horaDevolucion: DateTime.parse(json['Hora_Devolucion'] ?? json['hora_devolucion']),
      observacionesDevolucion: json['Observaciones_Devolucion'] ?? json['observaciones_devolucion'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'Devolucion_Id': devolucionId,
    'Fecha_Devolucion': fechaDevolucion.toIso8601String(),
    'Hora_Devolucion': horaDevolucion.toIso8601String(),
    'Observaciones_Devolucion': observacionesDevolucion,
  };
}

// ============================================
// SOLICITUD (PRINCIPAL)
// ============================================
class Solicitud {
  final int? solicitudId;
  final DateTime fechaSolicitud;
  final String asignatura;
  final int nAsistentes;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final DateTime? horaInicio;
  final DateTime? horaFin;
  final String? observacionesSolicitud;
  
  // Relaciones (pueden ser objetos completos o solo IDs)
  final Usuario? usuario;
  final int? usuarioId;
  
  final TipoServicio? tipoServicio;
  final int? tipoServicioId;
  
  final Entrega? entrega;
  final int? entregaId;
  
  final Devolucion? devolucion;
  final int? devolucionId;
  
  final Estado? estado;
  final int? estadoId;
  
  final Laboratorio? laboratorio;
  final int? laboratorioId;
  
  final HorarioLaboratorio? horario;
  final int? horarioId;
  
  final List<SolicitudObjeto>? objetosSolicitados;
  final List<Usuario>? integrantesSolicitud;

  Solicitud({
    this.solicitudId,
    required this.fechaSolicitud,
    required this.asignatura,
    required this.nAsistentes,
    this.fechaInicio,
    this.fechaFin,
    this.horaInicio,
    this.horaFin,
    this.observacionesSolicitud,
    this.usuario,
    this.usuarioId,
    this.tipoServicio,
    this.tipoServicioId,
    this.entrega,
    this.entregaId,
    this.devolucion,
    this.devolucionId,
    this.estado,
    this.estadoId,
    this.laboratorio,
    this.laboratorioId,
    this.horario,
    this.horarioId,
    this.objetosSolicitados,
    this.integrantesSolicitud,
  });

  factory Solicitud.fromJson(Map<String, dynamic> json) {
    // Helper para parsear fechas/horas que pueden venir en diferentes formatos
    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.parse(value.toString());
      } catch (e) {
        print('Error parsing datetime: $value');
        return null;
      }
    }

    return Solicitud(
      solicitudId: json['Solicitud_Id'] ?? json['solicitud_id'],
      fechaSolicitud: DateTime.parse(json['Fecha_solicitud'] ?? json['fecha_solicitud']),
      asignatura: json['Asignatura'] ?? json['asignatura'] ?? '',
      nAsistentes: json['N_asistentes'] ?? json['n_asistentes'] ?? 0,
      fechaInicio: parseDateTime(json['Fecha_Inicio'] ?? json['fecha_inicio']),
      fechaFin: parseDateTime(json['Fecha_Fin'] ?? json['fecha_fin']),
      horaInicio: parseDateTime(json['Hora_Inicio'] ?? json['hora_inicio']),
      horaFin: parseDateTime(json['Hora_Fin'] ?? json['hora_fin']),
      observacionesSolicitud: json['Observaciones_Solicitud'] ?? json['observaciones_solicitud'],
      
      // Usuario: puede ser un objeto Map o un int (ID)
      usuario: json['Usuario_Id'] is Map 
          ? Usuario.fromJson(json['Usuario_Id'])
          : null,
      usuarioId: json['Usuario_Id'] is int 
          ? json['Usuario_Id'] 
          : json['usuario_id'],
      
      // TipoServicio: puede ser un objeto Map o un int (ID)
      tipoServicio: json['Tipo_Servicio_Id'] is Map 
          ? TipoServicio.fromJson(json['Tipo_Servicio_Id'])
          : null,
      tipoServicioId: json['Tipo_Servicio_Id'] is int 
          ? json['Tipo_Servicio_Id']
          : json['tipo_servicio_id'],
      
      // Entrega: puede ser un objeto Map o un int (ID)
      entrega: json['Entrega_Id'] is Map 
          ? Entrega.fromJson(json['Entrega_Id'])
          : null,
      entregaId: json['Entrega_Id'] is int 
          ? json['Entrega_Id']
          : json['entrega_id'],
      
      // Devolucion: puede ser un objeto Map o un int (ID)
      devolucion: json['Devolucion_Id'] is Map 
          ? Devolucion.fromJson(json['Devolucion_Id'])
          : null,
      devolucionId: json['Devolucion_Id'] is int 
          ? json['Devolucion_Id']
          : json['devolucion_id'],
      
      // Estado: puede ser un objeto Map o un int (ID)
      estado: json['Estado_Id'] is Map 
          ? Estado.fromJson(json['Estado_Id'])
          : null,
      estadoId: json['Estado_Id'] is int 
          ? json['Estado_Id']
          : json['estado_id'],
      
      // Laboratorio: puede ser un objeto Map o un int (ID)
      laboratorio: json['Laboratorio_Id'] is Map 
          ? Laboratorio.fromJson(json['Laboratorio_Id'])
          : null,
      laboratorioId: json['Laboratorio_Id'] is int 
          ? json['Laboratorio_Id']
          : json['laboratorio_id'],
      
      // Horario: puede ser un objeto Map o un int (ID)
      horario: json['Horario_Id'] is Map 
          ? HorarioLaboratorio.fromJson(json['Horario_Id'])
          : null,
      horarioId: json['Horario_Id'] is int 
          ? json['Horario_Id']
          : json['horario_id'],
      
      // Listas relacionadas
      objetosSolicitados: json['solicitudes_objetos_set'] != null 
          ? (json['solicitudes_objetos_set'] as List)
              .map((o) => SolicitudObjeto.fromJson(o))
              .toList()
          : null,
      integrantesSolicitud: json['usuarios_asociados'] != null 
          ? (json['usuarios_asociados'] as List)
              .map((u) => Usuario.fromJson(u))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'Fecha_solicitud': fechaSolicitud.toIso8601String().split('T')[0],
      'Asignatura': asignatura,
      'N_asistentes': nAsistentes,
    };

    if (solicitudId != null) data['Solicitud_Id'] = solicitudId;
    if (fechaInicio != null) data['Fecha_Inicio'] = fechaInicio!.toIso8601String().split('T')[0];
    if (fechaFin != null) data['Fecha_Fin'] = fechaFin!.toIso8601String().split('T')[0];
    if (horaInicio != null) data['Hora_Inicio'] = horaInicio!.toIso8601String();
    if (horaFin != null) data['Hora_Fin'] = horaFin!.toIso8601String();
    if (observacionesSolicitud != null) data['Observaciones_Solicitud'] = observacionesSolicitud;
    
    // Enviar siempre IDs, no objetos completos
    data['Usuario_Id'] = usuarioId ?? usuario?.id;
    data['Tipo_Servicio_Id'] = tipoServicioId ?? tipoServicio?.tipoServicioId;
    data['Estado_Id'] = estadoId ?? estado?.estadoId ?? 1; // Por defecto: Pendiente
    data['Laboratorio_Id'] = laboratorioId ?? laboratorio?.laboratorioId;
    data['Horario_Id'] = horarioId ?? horario?.horarioId;
    
    if (entregaId != null) data['Entrega_Id'] = entregaId;
    if (devolucionId != null) data['Devolucion_Id'] = devolucionId;
    
    return data;
  }
  
  // Getters de ayuda para acceder a los datos de forma segura
  String get laboratorioNombre => laboratorio?.nombreLaboratorio ?? 'Laboratorio #$laboratorioId';
  String get estadoNombre => estado?.nombreEstado ?? 'Estado #$estadoId';
  String get tipoServicioNombre => tipoServicio?.nombreTipoServicio ?? 'Servicio #$tipoServicioId';
}

// ============================================
// SOLICITUD-OBJETO (DETALLE)
// ============================================
class SolicitudObjeto {
  final int? solicitudObjetoId;
  final int cantidadObjetos;
  final Objeto? objeto;
  final int? objetoId;
  final int? solicitudId;

  SolicitudObjeto({
    this.solicitudObjetoId,
    required this.cantidadObjetos,
    this.objeto,
    this.objetoId,
    this.solicitudId,
  });

  factory SolicitudObjeto.fromJson(Map<String, dynamic> json) {
    return SolicitudObjeto(
      solicitudObjetoId: json['Solicitud_Objetos_Id'] ?? json['solicitud_objetos_id'],
      cantidadObjetos: json['Cantidad_Objetos'] ?? json['cantidad_objetos'] ?? 0,
      objeto: json['Objetos_Id'] is Map 
          ? Objeto.fromJson(json['Objetos_Id'])
          : null,
      objetoId: json['Objetos_Id'] is int 
          ? json['Objetos_Id']
          : json['objetos_id'],
      solicitudId: json['Solicitud_Id'] is int
          ? json['Solicitud_Id']
          : json['solicitud_id'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'Cantidad_Objetos': cantidadObjetos,
    };
    
    if (solicitudObjetoId != null) data['Solicitud_Objetos_Id'] = solicitudObjetoId;
    if (objetoId != null || objeto != null) {
      data['Objetos_Id'] = objetoId ?? objeto?.objetoId;
    }
    if (solicitudId != null) data['Solicitud_Id'] = solicitudId;
    
    return data;
  }
  
  String get objetoNombre => objeto?.nombreObjeto ?? 'Objeto #$objetoId';
}