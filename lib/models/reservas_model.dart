import 'usuario_model.dart';
import 'maestro_model.dart';

// ============================================
// HELPER DE SEGURIDAD (Igual que en Usuario)
// ============================================
int parseIntSafe(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    if (value.isEmpty || value.toLowerCase() == 'null') return 0;
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

// Helper para fechas nulas o mal formadas
DateTime? parseDateTimeSafe(dynamic value) {
  if (value == null) return null;
  try {
    return DateTime.parse(value.toString());
  } catch (e) {
    return null;
  }
}

// 🔥 NUEVO: Helper para fechas REQUERIDAS con fallback
DateTime parseDateTimeRequired(dynamic value) {
  if (value == null) return DateTime.now();
  try {
    return DateTime.parse(value.toString());
  } catch (e) {
    print('⚠️ Error parseando fecha: $value - usando DateTime.now()');
    return DateTime.now();
  }
}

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
      entregaId: parseIntSafe(json['Entrega_Id'] ?? json['entrega_id']),
      fechaEntrega: parseDateTimeRequired(json['Fecha_Entrega'] ?? json['fecha_entrega']),
      horaEntrega: parseDateTimeRequired(json['Hora_Entrega'] ?? json['hora_entrega']),
      observacionEntrega: json['Observacion_Entrega'] ?? json['observacion_entrega'] ?? '',
      frecuenciaServicio: json['Frecuencia_Servicio_Id'] is Map
          ? FrecuenciaServicio.fromJson(json['Frecuencia_Servicio_Id'])
          : null,
      frecuenciaServicioId: parseIntSafe(json['Frecuencia_Servicio_Id'] ?? json['frecuencia_servicio_id']),
    );
  }

  Map<String, dynamic> toJson() => {
    'Entrega_Id': entregaId,
    'Fecha_Entrega': fechaEntrega.toIso8601String(),
    'Hora_Entrega': horaEntrega.toIso8601String(),
    'Observacion_Entrega': observacionEntrega,
    'Frecuencia_Servicio_Id': frecuenciaServicioId,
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
      devolucionId: parseIntSafe(json['Devolucion_Id'] ?? json['devolucion_id']),
      fechaDevolucion: parseDateTimeRequired(json['Fecha_Devolucion'] ?? json['fecha_devolucion']),
      horaDevolucion: parseDateTimeRequired(json['Hora_Devolucion'] ?? json['hora_devolucion']),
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
// SOLICITUD (PRINCIPAL) - VERSIÓN BLINDADA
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
  
  // Campo nuevo para el nombre plano que envía el backend
  final String? nombreSolicitante; 

  // Relaciones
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
    this.nombreSolicitante,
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
    // 🔥 LOGGING para detectar campos problemáticos
    print('📋 Parseando Solicitud desde JSON:');
    print('   - Keys disponibles: ${json.keys.toList()}');
    
    // Buscar campos null que puedan causar problemas
    final nullFields = json.entries
        .where((e) => e.value == null)
        .map((e) => e.key)
        .toList();
    if (nullFields.isNotEmpty) {
      print('   ⚠️ Campos NULL: $nullFields');
    }
    
    // 🔥 DEBUG: Mostrar campos de estado
    if (json.containsKey('estado_nombre')) {
      print('   🔍 estado_nombre: ${json['estado_nombre']}');
    }
    if (json.containsKey('estado_id')) {
      print('   🔍 estado_id: ${json['estado_id']}');
    }
    if (json.containsKey('Estado_Id')) {
      print('   🔍 Estado_Id: ${json['Estado_Id']}');
    }

    // 1. Laboratorio
    Laboratorio? labObj;
    int? laboratorioIdParsed;
    try {
      if (json['Laboratorio_Id'] is Map) {
        labObj = Laboratorio.fromJson(json['Laboratorio_Id']);
        laboratorioIdParsed = labObj.laboratorioId;
      } else if (json['laboratorio_nombre'] != null && json['laboratorio_nombre'].toString().isNotEmpty) {
        laboratorioIdParsed = parseIntSafe(json['laboratorio_id'] ?? json['Laboratorio_Id']);
        labObj = Laboratorio(
          laboratorioId: laboratorioIdParsed,
          nombreLaboratorio: json['laboratorio_nombre'],
          capacidad: 0, 
          ubicacion: '',
        );
      } else {
        laboratorioIdParsed = parseIntSafe(json['laboratorio_id'] ?? json['Laboratorio_Id']);
      }
    } catch (e) {
      print('   ⚠️ Error parseando Laboratorio: $e');
      laboratorioIdParsed = parseIntSafe(json['laboratorio_id'] ?? json['Laboratorio_Id']);
    }

    // 2. Estado - VERSIÓN MEJORADA CON INFERENCIA
    Estado? estadoObj;
    int? estadoIdParsed;
    
    try {
      if (json['Estado_Id'] is Map) {
        estadoObj = Estado.fromJson(json['Estado_Id']);
        estadoIdParsed = estadoObj.estadoId;
      } else {
        // 🔥 Intentar obtener el ID de múltiples fuentes
        estadoIdParsed = parseIntSafe(
          json['estado_id'] ?? 
          json['Estado_Id'] ?? 
          json['Estado_id'] ??
          json['estadoId']
        );
        
        // Si hay nombre de estado, crear el objeto
        if (json['estado_nombre'] != null && json['estado_nombre'].toString().isNotEmpty) {
          final nombreEstado = json['estado_nombre'].toString();
          
          // 🔥 Si NO hay ID numérico (es 0), inferir del nombre
          if (estadoIdParsed == 0) {
            final nombreLower = nombreEstado.toLowerCase();
            if (nombreLower.contains('pendiente')) estadoIdParsed = 1;
            else if (nombreLower.contains('aprobad')) estadoIdParsed = 2;
            else if (nombreLower.contains('rechazad')) estadoIdParsed = 3;
            else if (nombreLower.contains('cancelad')) estadoIdParsed = 4;
            else if (nombreLower.contains('finaliz')) estadoIdParsed = 5;
            
            print('   🔍 Estado inferido del nombre "$nombreEstado": ID $estadoIdParsed');
          }
          
          estadoObj = Estado(
            estadoId: estadoIdParsed,
            nombreEstado: nombreEstado,
          );
        }
      }
    } catch (e) {
      print('   ⚠️ Error parseando Estado: $e');
      estadoIdParsed = parseIntSafe(
        json['estado_id'] ?? 
        json['Estado_Id'] ?? 
        json['Estado_id'] ??
        json['estadoId']
      );
    }

    // 3. Tipo Servicio
    TipoServicio? servicioObj;
    int? tipoServicioIdParsed;
    try {
      if (json['Tipo_Servicio_Id'] is Map) {
        servicioObj = TipoServicio.fromJson(json['Tipo_Servicio_Id']);
        tipoServicioIdParsed = servicioObj.tipoServicioId;
      } else {
        tipoServicioIdParsed = parseIntSafe(json['tipo_servicio_id'] ?? json['Tipo_Servicio_Id']);
        if (json['tipo_servicio_nombre'] != null && json['tipo_servicio_nombre'].toString().isNotEmpty) {
          servicioObj = TipoServicio(
            tipoServicioId: tipoServicioIdParsed,
            nombreTipoServicio: json['tipo_servicio_nombre'],
          );
        }
      }
    } catch (e) {
      print('   ⚠️ Error parseando TipoServicio: $e');
      tipoServicioIdParsed = parseIntSafe(json['tipo_servicio_id'] ?? json['Tipo_Servicio_Id']);
    }

    // 4. Usuario
    Usuario? usuarioObj;
    int? usuarioIdParsed;
    try {
      usuarioIdParsed = parseIntSafe(json['Usuario_Id'] ?? json['usuario_id']);
      if (json['Usuario_Id'] is Map) {
        usuarioObj = Usuario.fromJson(json['Usuario_Id']);
      }
    } catch (e) {
      print('   ⚠️ Error parseando Usuario: $e');
      usuarioIdParsed = parseIntSafe(json['Usuario_Id'] ?? json['usuario_id']);
    }

    // 5. Horario
    HorarioLaboratorio? horarioObj;
    int? horarioIdParsed;
    try {
      horarioIdParsed = parseIntSafe(json['horario_id'] ?? json['Horario_Id']);
      if (json['Horario_Id'] is Map) {
        horarioObj = HorarioLaboratorio.fromJson(json['Horario_Id']);
      }
    } catch (e) {
      print('   ⚠️ Error parseando Horario: $e');
    }

    // 6. Entrega
    Entrega? entregaObj;
    int? entregaIdParsed;
    try {
      entregaIdParsed = parseIntSafe(json['Entrega_Id'] ?? json['entrega_id']);
      if (json['Entrega_Id'] is Map) {
        entregaObj = Entrega.fromJson(json['Entrega_Id']);
      }
    } catch (e) {
      print('   ⚠️ Error parseando Entrega: $e');
    }

    // 7. Devolución
    Devolucion? devolucionObj;
    int? devolucionIdParsed;
    try {
      devolucionIdParsed = parseIntSafe(json['Devolucion_Id'] ?? json['devolucion_id']);
      if (json['Devolucion_Id'] is Map) {
        devolucionObj = Devolucion.fromJson(json['Devolucion_Id']);
      }
    } catch (e) {
      print('   ⚠️ Error parseando Devolucion: $e');
    }

    // 8. Objetos solicitados
    List<SolicitudObjeto>? objetosLista;
    try {
      if (json['objetos_solicitados_detalle'] != null) {
        objetosLista = (json['objetos_solicitados_detalle'] as List)
            .map((o) => SolicitudObjeto.fromJson(o))
            .toList();
      } else if (json['solicitudes_objetos_set'] != null) {
        objetosLista = (json['solicitudes_objetos_set'] as List)
            .map((o) => SolicitudObjeto.fromJson(o))
            .toList();
      }
    } catch (e) {
      print('   ⚠️ Error parseando objetos solicitados: $e');
    }

    // 9. Integrantes
    List<Usuario>? integrantesLista;
    try {
      if (json['integrantes_asociados'] != null) {
        integrantesLista = (json['integrantes_asociados'] as List)
            .map((u) => Usuario.fromJson(u))
            .toList();
      } else if (json['usuarios_asociados'] != null) {
        integrantesLista = (json['usuarios_asociados'] as List)
            .map((u) => Usuario.fromJson(u))
            .toList();
      }
    } catch (e) {
      print('   ⚠️ Error parseando integrantes: $e');
    }

    // 🔥 PARSEO PRINCIPAL CON VALORES POR DEFECTO SEGUROS
    try {
      final solicitud = Solicitud(
        solicitudId: parseIntSafe(json['Solicitud_Id'] ?? json['solicitud_id']),
        fechaSolicitud: parseDateTimeRequired(json['Fecha_solicitud'] ?? json['fecha_solicitud']),
        asignatura: (json['Asignatura'] ?? json['asignatura'] ?? '').toString(),
        nAsistentes: parseIntSafe(json['N_asistentes'] ?? json['n_asistentes']),
        
        fechaInicio: parseDateTimeSafe(json['Fecha_Inicio'] ?? json['fecha_inicio']),
        fechaFin: parseDateTimeSafe(json['Fecha_Fin'] ?? json['fecha_fin']),
        horaInicio: parseDateTimeSafe(json['Hora_Inicio'] ?? json['hora_inicio']),
        horaFin: parseDateTimeSafe(json['Hora_Fin'] ?? json['hora_fin']),
        
        observacionesSolicitud: json['Observaciones_Solicitud'] ?? json['observaciones_solicitud'],
        nombreSolicitante: json['nombre_solicitante']?.toString(),

        // Usuario
        usuarioId: usuarioIdParsed,
        usuario: usuarioObj,
        
        // Relaciones procesadas arriba (usando IDs parseados)
        tipoServicioId: tipoServicioIdParsed,
        tipoServicio: servicioObj,
        
        estadoId: estadoIdParsed, // 🔥 ID PARSEADO O INFERIDO
        estado: estadoObj,
        
        laboratorioId: laboratorioIdParsed,
        laboratorio: labObj,
        
        horarioId: horarioIdParsed,
        horario: horarioObj,
        
        // Entrega y Devolución
        entrega: entregaObj,
        entregaId: entregaIdParsed,
        
        devolucion: devolucionObj,
        devolucionId: devolucionIdParsed,
        
        // Listas
        objetosSolicitados: objetosLista,
        integrantesSolicitud: integrantesLista,
      );

      print('   ✅ Solicitud parseada: ID ${solicitud.solicitudId}, Estado: ${solicitud.estadoNombre} (ID: ${solicitud.estadoId})');
      return solicitud;
      
    } catch (e, stackTrace) {
      print('   ❌ ERROR CRÍTICO parseando Solicitud: $e');
      print('   ❌ Stack trace: $stackTrace');
      print('   ❌ JSON completo: $json');
      rethrow;
    }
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
    
    // Enviar siempre IDs
    if (usuarioId != null) data['Usuario_Id'] = usuarioId;
    if (tipoServicioId != null) data['Tipo_Servicio_Id'] = tipoServicioId;
    if (estadoId != null) data['Estado_Id'] = estadoId;
    if (laboratorioId != null) data['Laboratorio_Id'] = laboratorioId;
    if (horarioId != null) data['Horario_Id'] = horarioId;
    
    if (entregaId != null) data['Entrega_Id'] = entregaId;
    if (devolucionId != null) data['Devolucion_Id'] = devolucionId;
    
    return data;
  }

  // 🔥🔥 GETTERS BLINDADOS PARA EL HOME Y RESERVAS 🔥🔥

  String get estadoNombre {
    if (estado?.nombreEstado != null) return estado!.nombreEstado;
    // Mapeo manual de estados comunes si no hay objeto
    if (estadoId == 1) return 'Pendiente';
    if (estadoId == 2) return 'Aprobada';
    if (estadoId == 3) return 'Rechazada';
    if (estadoId == 4) return 'Cancelada';
    if (estadoId == 5) return 'Finalizada';
    if (estadoId != null && estadoId! > 0) return 'Estado #$estadoId';
    return 'Sin estado';
  }

  String get laboratorioNombre {
    if (laboratorio?.nombreLaboratorio != null) return laboratorio!.nombreLaboratorio;
    if (laboratorioId != null && laboratorioId! > 0) return 'Laboratorio #$laboratorioId';
    return 'Sin laboratorio';
  }

  String get tipoServicioNombre {
    if (tipoServicio?.nombreTipoServicio != null) return tipoServicio!.nombreTipoServicio;
    if (tipoServicioId != null && tipoServicioId! > 0) return 'Servicio #$tipoServicioId';
    return 'Sin tipo de servicio';
  }

  String get nombreSolicitanteDisplay {
    if (nombreSolicitante != null && nombreSolicitante!.isNotEmpty) return nombreSolicitante!;
    if (usuario?.nombreCompleto != null) return usuario!.nombreCompleto;
    if (usuarioId != null && usuarioId! > 0) return 'Usuario #$usuarioId';
    return 'Usuario desconocido';
  }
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
      solicitudObjetoId: parseIntSafe(json['Solicitud_Objetos_Id'] ?? json['solicitud_objetos_id']),
      cantidadObjetos: parseIntSafe(json['Cantidad_Objetos'] ?? json['cantidad_objetos']),
      objeto: json['Objetos_Id'] is Map ? Objeto.fromJson(json['Objetos_Id']) : null,
      objetoId: parseIntSafe(json['Objetos_Id'] ?? json['objetos_id']),
      solicitudId: parseIntSafe(json['Solicitud_Id'] ?? json['solicitud_id']),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'Cantidad_Objetos': cantidadObjetos,
    };
    if (solicitudObjetoId != null) data['Solicitud_Objetos_Id'] = solicitudObjetoId;
    if (objetoId != null) data['Objetos_Id'] = objetoId;
    if (solicitudId != null) data['Solicitud_Id'] = solicitudId;
    return data;
  }

  String get objetoNombre => objeto?.nombreObjeto ?? (objetoId != null ? 'Objeto #$objetoId' : 'Objeto desconocido');
}