import 'package:flutter/material.dart';
import '../estilo_principal/estilos_tipos.dart';
import 'nota.dart';
import 'recurso_enlace.dart';
import 'tipos_elemento.dart';

class ElementoMapa {
  final String id;
  String titulo;
  final TipoElemento tipo;
  String descripcion;
  double x;
  double y;

  bool completada;
  PrioridadTarea prioridad;
  EstadoMeta estadoMeta;
  int progresoMeta;
  DateTime? fechaLimite;
  int? colorPersonalizado;

  List<HojaNota> hojas;
  List<ItemRecurso> recursos;
  List<ElementoMapa> elementosInternos;

  ElementoMapa({
    required this.id,
    required this.titulo,
    required this.tipo,
    this.descripcion = '',
    this.x = 120,
    this.y = 120,
    this.completada = false,
    this.prioridad = PrioridadTarea.media,
    this.estadoMeta = EstadoMeta.enProgreso,
    this.progresoMeta = 0,
    this.fechaLimite,
    this.colorPersonalizado,
    List<HojaNota>? hojas,
    List<ItemRecurso>? recursos,
    List<ElementoMapa>? elementosInternos,
  })  : hojas = hojas ?? [HojaNota(id: 'hoja_1', titulo: 'Hoja 1')],
        recursos = recursos ?? [],
        elementosInternos = elementosInternos ?? [];

  Color get colorBase {
    if (colorPersonalizado != null) return Color(colorPersonalizado!);
    return colorTipo(tipo);
  }

  void recalcularProgresoMeta() {
    if (tipo != TipoElemento.meta) return;
    final tareas =
        elementosInternos.where((e) => e.tipo == TipoElemento.tarea).toList();
    if (tareas.isEmpty) {
      progresoMeta = estadoMeta == EstadoMeta.cumplida ? 100 : 0;
      return;
    }
    final hechas = tareas.where((t) => t.completada).length;
    progresoMeta = ((hechas / tareas.length) * 100).round();
    if (progresoMeta == 100) estadoMeta = EstadoMeta.cumplida;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'tipo': tipo.name,
        'descripcion': descripcion,
        'x': x,
        'y': y,
        'completada': completada,
        'prioridad': prioridad.name,
        'estado_meta': estadoMeta.name,
        'progreso_meta': progresoMeta,
        'fecha_limite': fechaLimite?.toIso8601String().split('T').first,
        'color_personalizado': colorPersonalizado,
        'hojas': hojas.map((h) => h.toJson()).toList(),
        'recursos': recursos.map((r) => r.toJson()).toList(),
        'elementos_internos':
            elementosInternos.map((e) => e.toJson()).toList(),
      };

  factory ElementoMapa.fromJson(Map<String, dynamic> json) {
    final tipoParsed = TipoElemento.values.firstWhere(
      (t) => t.name == json['tipo'],
      orElse: () => TipoElemento.nota,
    );
    final prioParsed = PrioridadTarea.values.firstWhere(
      (p) => p.name == json['prioridad'],
      orElse: () => PrioridadTarea.media,
    );
    final estadoParsed = EstadoMeta.values.firstWhere(
      (e) => e.name == json['estado_meta'],
      orElse: () => EstadoMeta.enProgreso,
    );

    final hojasRaw = (json['hojas'] as List?) ?? [];
    final recursosRaw = (json['recursos'] as List?) ?? [];
    final internosRaw = (json['elementos_internos'] as List?) ?? [];

    return ElementoMapa(
      id: (json['id'] ?? '').toString(),
      titulo: json['titulo'] ?? 'Sin título',
      tipo: tipoParsed,
      descripcion: json['descripcion'] ?? '',
      x: (json['x'] as num?)?.toDouble() ?? 120,
      y: (json['y'] as num?)?.toDouble() ?? 120,
      completada: json['completada'] ?? false,
      prioridad: prioParsed,
      estadoMeta: estadoParsed,
      progresoMeta: json['progreso_meta'] ?? 0,
      fechaLimite: json['fecha_limite'] != null
          ? DateTime.tryParse(json['fecha_limite'].toString())
          : null,
      colorPersonalizado: json['color_personalizado'],
      hojas: hojasRaw.isEmpty
          ? [HojaNota(id: 'hoja_1', titulo: 'Hoja 1')]
          : hojasRaw.map((h) => HojaNota.fromJson(h)).toList(),
      recursos: recursosRaw.map((r) => ItemRecurso.fromJson(r)).toList(),
      elementosInternos:
          internosRaw.map((e) => ElementoMapa.fromJson(e)).toList(),
    );
  }
}