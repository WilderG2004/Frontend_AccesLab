// lib/models/reporte_model.dart

// ============================================
// MODELO PARA KPIs
// ============================================
class ReporteKPIs {
  final int usuariosActivos;
  final int prestamosActivos;
  final int reservasSemana;
  final int equiposFueraServicio;
  final String? comparacionMesAnterior;

  ReporteKPIs({
    required this.usuariosActivos,
    required this.prestamosActivos,
    required this.reservasSemana,
    required this.equiposFueraServicio,
    this.comparacionMesAnterior,
  });

  factory ReporteKPIs.fromJson(Map<String, dynamic> json) {
    return ReporteKPIs(
      usuariosActivos: json['usuarios_activos'] ?? 0,
      prestamosActivos: json['prestamos_activos'] ?? 0,
      reservasSemana: json['reservas_semana'] ?? 0,
      equiposFueraServicio: json['equipos_fuera_servicio'] ?? 0,
      comparacionMesAnterior: json['comparacion_mes_anterior'],
    );
  }

  // 🆕 Método para verificar si hay comparación disponible
  bool get tieneComparacion => comparacionMesAnterior != null && comparacionMesAnterior!.isNotEmpty;

  // 🆕 Método para obtener el total de actividades
  int get totalActividades => prestamosActivos + reservasSemana;
}

// ============================================
// MODELO PARA ACTIVIDAD MENSUAL
// ============================================
class ActividadMensual {
  final String mes;
  final int reservas;
  final int prestamos;
  final int? anio;

  ActividadMensual({
    required this.mes,
    required this.reservas,
    required this.prestamos,
    this.anio,
  });

  factory ActividadMensual.fromJson(Map<String, dynamic> json) {
    return ActividadMensual(
      mes: json['mes'] ?? '',
      reservas: json['reservas'] ?? 0,
      prestamos: json['prestamos'] ?? 0,
      anio: json['anio'],
    );
  }

  // 🆕 Total de actividades del mes
  int get total => reservas + prestamos;

  // 🆕 Mes formateado con año (si existe)
  String get mesFormateado {
    if (anio != null) {
      return '$mes $anio';
    }
    return mes;
  }
}

// ============================================
// MODELO PARA DISTRIBUCIÓN POR PROGRAMA
// ============================================
class DistribucionPrograma {
  final String nombrePrograma;
  final int cantidad;
  final double porcentaje;
  final int? programaId;

  DistribucionPrograma({
    required this.nombrePrograma,
    required this.cantidad,
    required this.porcentaje,
    this.programaId,
  });

  factory DistribucionPrograma.fromJson(Map<String, dynamic> json) {
    return DistribucionPrograma(
      nombrePrograma: json['programa'] ?? json['nombre_programa'] ?? 'Sin programa',
      cantidad: json['cantidad'] ?? 0,
      porcentaje: (json['porcentaje'] ?? 0).toDouble(),
      programaId: json['programa_id'],
    );
  }

  // 🆕 Porcentaje formateado
  String get porcentajeFormateado => '${porcentaje.toStringAsFixed(1)}%';
}

// ============================================
// MODELO PARA EQUIPOS MÁS USADOS
// ============================================
class EquipoMasUsado {
  final String nombreEquipo;
  final int horasUso;
  final int? objetoId;
  final double? porcentajeUso;

  EquipoMasUsado({
    required this.nombreEquipo,
    required this.horasUso,
    this.objetoId,
    this.porcentajeUso,
  });

  factory EquipoMasUsado.fromJson(Map<String, dynamic> json) {
    return EquipoMasUsado(
      nombreEquipo: json['equipo'] ?? json['nombre_equipo'] ?? 'Equipo sin nombre',
      horasUso: json['horas'] ?? json['horas_uso'] ?? 0,
      objetoId: json['objeto_id'],
      porcentajeUso: json['porcentaje_uso'] != null
          ? (json['porcentaje_uso'] as num).toDouble()
          : null,
    );
  }

  // 🆕 Horas formateadas
  String get horasFormateadas {
    if (horasUso < 1) return '< 1 hora';
    if (horasUso == 1) return '1 hora';
    return '$horasUso horas';
  }

  // 🆕 Porcentaje formateado
  String? get porcentajeFormateado {
    if (porcentajeUso == null) return null;
    return '${porcentajeUso!.toStringAsFixed(1)}%';
  }
}

// ============================================
// MODELO PARA HISTORIAL DE ACTIVIDAD
// ============================================
class HistorialActividad {
  final int? id;
  final DateTime fecha;
  final String tipo; // 'Reserva', 'Préstamo', 'Devolución'
  final String usuario;
  final String equipoOLaboratorio;
  final String estado;
  final int? solicitudId;

  HistorialActividad({
    this.id,
    required this.fecha,
    required this.tipo,
    required this.usuario,
    required this.equipoOLaboratorio,
    required this.estado,
    this.solicitudId,
  });

  factory HistorialActividad.fromJson(Map<String, dynamic> json) {
    // 🆕 Manejo mejorado de fecha
    DateTime parseFecha(dynamic fechaStr) {
      try {
        if (fechaStr is DateTime) return fechaStr;
        if (fechaStr is String) return DateTime.parse(fechaStr);
        return DateTime.now();
      } catch (e) {
        return DateTime.now();
      }
    }

    return HistorialActividad(
      id: json['id'],
      fecha: parseFecha(json['fecha'] ?? json['fecha_solicitud']),
      tipo: json['tipo'] ?? json['tipo_servicio'] ?? 'Actividad',
      usuario: json['usuario'] ?? 'Usuario desconocido',
      equipoOLaboratorio: json['equipo'] ?? json['laboratorio'] ?? json['asignatura'] ?? 'N/A',
      estado: json['estado'] ?? 'Pendiente',
      solicitudId: json['solicitud_id'],
    );
  }

  // Fecha formateada (YYYY-MM-DD HH:MM)
  String get fechaFormateada {
    return '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')} '
           '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  // 🆕 Fecha formateada corta (DD/MM/YYYY)
  String get fechaCorta {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  // 🆕 Hora formateada (HH:MM)
  String get horaFormateada {
    return '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  // 🆕 Tiempo relativo ("Hace 2 horas", "Hoy", etc.)
  String get tiempoRelativo {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);

    if (diferencia.inDays == 0) {
      if (diferencia.inHours == 0) {
        if (diferencia.inMinutes == 0) {
          return 'Ahora';
        }
        return 'Hace ${diferencia.inMinutes} min';
      }
      return 'Hace ${diferencia.inHours}h';
    } else if (diferencia.inDays == 1) {
      return 'Ayer';
    } else if (diferencia.inDays < 7) {
      return 'Hace ${diferencia.inDays} días';
    } else {
      return fechaCorta;
    }
  }
}

// ============================================
// MODELO PARA FILTROS DE REPORTE
// ============================================
class FiltroReporte {
  final DateTime? fechaDesde;
  final DateTime? fechaHasta;
  final String? tipoReporte;
  final int? programaId;
  final int? estadoId;

  FiltroReporte({
    this.fechaDesde,
    this.fechaHasta,
    this.tipoReporte,
    this.programaId,
    this.estadoId,
  });

  Map<String, dynamic> toQueryParams() {
    final Map<String, dynamic> params = {};
    
    if (fechaDesde != null) {
      params['fecha_desde'] = fechaDesde!.toIso8601String().split('T')[0];
    }
    if (fechaHasta != null) {
      params['fecha_hasta'] = fechaHasta!.toIso8601String().split('T')[0];
    }
    if (tipoReporte != null && tipoReporte!.isNotEmpty) {
      params['tipo_reporte'] = tipoReporte;
    }
    if (programaId != null) {
      params['programa_id'] = programaId.toString();
    }
    if (estadoId != null) {
      params['estado_id'] = estadoId.toString();
    }
    
    return params;
  }

  // 🆕 Verificar si hay filtros activos
  bool get hayFiltrosActivos {
    return fechaDesde != null || 
           fechaHasta != null || 
           tipoReporte != null || 
           programaId != null || 
           estadoId != null;
  }

  // 🆕 Copiar con modificaciones
  FiltroReporte copyWith({
    DateTime? fechaDesde,
    DateTime? fechaHasta,
    String? tipoReporte,
    int? programaId,
    int? estadoId,
  }) {
    return FiltroReporte(
      fechaDesde: fechaDesde ?? this.fechaDesde,
      fechaHasta: fechaHasta ?? this.fechaHasta,
      tipoReporte: tipoReporte ?? this.tipoReporte,
      programaId: programaId ?? this.programaId,
      estadoId: estadoId ?? this.estadoId,
    );
  }

  // 🆕 Descripción textual de los filtros
  String get descripcion {
    final List<String> partes = [];
    
    if (fechaDesde != null && fechaHasta != null) {
      partes.add('Del ${_formatearFecha(fechaDesde!)} al ${_formatearFecha(fechaHasta!)}');
    } else if (fechaDesde != null) {
      partes.add('Desde ${_formatearFecha(fechaDesde!)}');
    } else if (fechaHasta != null) {
      partes.add('Hasta ${_formatearFecha(fechaHasta!)}');
    }
    
    if (tipoReporte != null) {
      partes.add('Tipo: $tipoReporte');
    }
    
    if (programaId != null) {
      partes.add('Programa ID: $programaId');
    }
    
    if (estadoId != null) {
      partes.add('Estado ID: $estadoId');
    }
    
    return partes.isEmpty ? 'Sin filtros' : partes.join(' • ');
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }
}

// ============================================
// 🆕 MODELOS PARA ENTREGAS Y DEVOLUCIONES
// ============================================

/// Contiene el JSON de respuesta completo del endpoint 'entregas-devoluciones'
class ReporteEntregasData {
  final EntregasDevolucionesResumen resumen;
  final ProximasDevoluciones proximas;

  ReporteEntregasData({
    required this.resumen,
    required this.proximas,
  });

  factory ReporteEntregasData.fromJson(Map<String, dynamic> json) {
    return ReporteEntregasData(
      resumen: EntregasDevolucionesResumen.fromJson(json['resumen'] ?? {}),
      proximas: ProximasDevoluciones.fromJson(json['proximas_devoluciones'] ?? {}),
    );
  }
}

/// Modelo para los 4 KPIs de la pestaña
class EntregasDevolucionesResumen {
  final int entregasPendientes;
  final double porcentajeDevolucionesATiempo;
  final int devolucionesRetrasadas;
  final double promedioTiempoUsoDias;

  EntregasDevolucionesResumen({
    required this.entregasPendientes,
    required this.porcentajeDevolucionesATiempo,
    required this.devolucionesRetrasadas,
    required this.promedioTiempoUsoDias,
  });

  factory EntregasDevolucionesResumen.fromJson(Map<String, dynamic> json) {
    return EntregasDevolucionesResumen(
      entregasPendientes: json['entregas_pendientes'] ?? 0,
      porcentajeDevolucionesATiempo: (json['porcentaje_devoluciones_a_tiempo'] ?? 0.0).toDouble(),
      devolucionesRetrasadas: json['devoluciones_retrasadas'] ?? 0,
      promedioTiempoUsoDias: (json['promedio_tiempo_uso_dias'] ?? 0.0).toDouble(),
    );
  }
}

/// Modelo para el widget de "Próximas Devoluciones"
class ProximasDevoluciones {
  final int hoy;
  final int manana;
  final int estaSemana;

  ProximasDevoluciones({
    required this.hoy,
    required this.manana,
    required this.estaSemana,
  });

  factory ProximasDevoluciones.fromJson(Map<String, dynamic> json) {
    return ProximasDevoluciones(
      hoy: json['hoy'] ?? 0,
      manana: json['manana'] ?? 0,
      estaSemana: json['esta_semana'] ?? 0,
    );
  }
}