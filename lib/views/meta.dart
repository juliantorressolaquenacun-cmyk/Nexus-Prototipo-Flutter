import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/elemento.dart';
import '../models/tipos_elemento.dart';
import '../ventanas_emergentes/nombre_simple.dart';

class VistaMeta extends StatefulWidget {
  final ElementoMapa elemento;
  final TextEditingController descripcionController;
  final VoidCallback alActualizar;

  const VistaMeta({
    super.key,
    required this.elemento,
    required this.descripcionController,
    required this.alActualizar,
  });

  @override
  State<VistaMeta> createState() => _VistaMetaState();
}

class _VistaMetaState extends State<VistaMeta> {
  Future<void> _agregarTarea() async {
    final nombre = await showDialog<String>(
      context: context,
      builder: (_) => const DialogoNombreSimple(
        titulo: 'Nueva tarea en la meta',
        etiqueta: 'Nombre de la tarea',
      ),
    );
    if (nombre == null || nombre.trim().isEmpty || !mounted) return;
    setState(() {
      widget.elemento.elementosInternos.add(
        ElementoMapa(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          titulo: nombre.trim(),
          tipo: TipoElemento.tarea,
        ),
      );
      widget.elemento.recalcularProgresoMeta();
    });
    widget.alActualizar();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.elemento.colorBase;
    final tareas = widget.elemento.elementosInternos
        .where((e) => e.tipo == TipoElemento.tarea)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('AVANCE Y ESTADO',
            style: TextStyle(
                color: ColoresApp.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: ColoresApp.borde),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text('Progreso: ${widget.elemento.progresoMeta}%',
                      style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: widget.elemento.progresoMeta / 100,
                      minHeight: 7,
                      color: color,
                      backgroundColor: const Color(0xFFE2E8F0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DropdownButton<EstadoMeta>(
                    value: widget.elemento.estadoMeta,
                    dropdownColor: Colors.white,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: EstadoMeta.enProgreso, child: Text('En progreso')),
                      DropdownMenuItem(value: EstadoMeta.cumplida, child: Text('Cumplida')),
                      DropdownMenuItem(value: EstadoMeta.enRiesgo, child: Text('En riesgo')),
                    ],
                    onChanged: (nuevo) {
                      if (nuevo == null) return;
                      setState(() {
                        widget.elemento.estadoMeta = nuevo;
                        widget.elemento.recalcularProgresoMeta();
                      });
                    },
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final fecha = await showDatePicker(
                        context: context,
                        initialDate: widget.elemento.fechaLimite ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (fecha != null && mounted) {
                        setState(() => widget.elemento.fechaLimite = fecha);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 15),
                    label: Text(widget.elemento.fechaLimite == null
                        ? 'Fecha límite'
                        : 'Límite: ${widget.elemento.fechaLimite!.day}/${widget.elemento.fechaLimite!.month}/${widget.elemento.fechaLimite!.year}'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('VISIÓN DE LA META',
            style: TextStyle(
                color: ColoresApp.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: widget.descripcionController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Objetivo principal...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('TAREAS ASOCIADAS (${tareas.length})',
                style: const TextStyle(
                    color: ColoresApp.textoSecundario,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
            TextButton.icon(
              onPressed: _agregarTarea,
              icon: Icon(Icons.add, size: 16, color: color),
              label: Text('Agregar tarea', style: TextStyle(color: color)),
            ),
          ],
        ),
        if (tareas.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: ColoresApp.borde),
            ),
            child: const Text('Agregue tareas para calcular el progreso.',
                style: TextStyle(color: ColoresApp.textoTenue, fontSize: 13)),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tareas.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, index) {
              final t = tareas[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: ColoresApp.borde),
                ),
                child: CheckboxListTile(
                  value: t.completada,
                  activeColor: color,
                  title: Text(
                    t.titulo,
                    style: TextStyle(
                      decoration: t.completada
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  secondary: IconButton(
                    icon: const Icon(Icons.close, size: 17),
                    onPressed: () {
                      setState(() {
                        widget.elemento.elementosInternos.removeWhere((e) => e.id == t.id);
                        widget.elemento.recalcularProgresoMeta();
                      });
                    },
                  ),
                  onChanged: (valor) {
                    setState(() {
                      t.completada = valor ?? false;
                      widget.elemento.recalcularProgresoMeta();
                    });
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}