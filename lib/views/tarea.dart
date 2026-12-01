import 'dart:async';
import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/elemento.dart';
import '../models/tipos_elemento.dart';

class VistaTarea extends StatefulWidget {
  final ElementoMapa elemento;
  final TextEditingController descripcionController;

  const VistaTarea({
    super.key,
    required this.elemento,
    required this.descripcionController,
  });

  @override
  State<VistaTarea> createState() => _VistaTareaState();
}

class _VistaTareaState extends State<VistaTarea> {
  Timer? _timer;
  int _segundos = 25 * 60;
  bool _activo = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.elemento.colorBase;
    final min = (_segundos ~/ 60).toString().padLeft(2, '0');
    final seg = (_segundos % 60).toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('ESTADO Y PRIORIDAD',
            style: TextStyle(
                color: ColoresApp.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: ColoresApp.borde),
          ),
          child: Row(
            children: [
              Checkbox(
                value: widget.elemento.completada,
                activeColor: color,
                onChanged: (v) => setState(() => widget.elemento.completada = v ?? false),
              ),
              Text(widget.elemento.completada ? 'Completada' : 'Pendiente'),
              const Spacer(),
              DropdownButton<PrioridadTarea>(
                value: widget.elemento.prioridad,
                dropdownColor: Colors.white,
                underline: const SizedBox.shrink(),
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
                items: PrioridadTarea.values
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.name.toUpperCase())))
                    .toList(),
                onChanged: (n) {
                  if (n != null) setState(() => widget.elemento.prioridad = n);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('TEMPORIZADOR DE ENFOQUE (25 MIN)',
            style: TextStyle(
                color: ColoresApp.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: ColoresApp.borde),
          ),
          child: Row(
            children: [
              Icon(Icons.timer_outlined, color: color, size: 20),
              const SizedBox(width: 10),
              Text('$min:$seg',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: color),
                onPressed: () {
                  if (_activo) {
                    _timer?.cancel();
                    setState(() => _activo = false);
                  } else {
                    setState(() => _activo = true);
                    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
                      if (!mounted) return;
                      setState(() {
                        if (_segundos > 0) {
                          _segundos--;
                        } else {
                          _timer?.cancel();
                          _activo = false;
                        }
                      });
                    });
                  }
                },
                child: Text(_activo ? 'Pausar' : 'Iniciar'),
              ),
              const SizedBox(width: 6),
              TextButton(
                onPressed: () {
                  _timer?.cancel();
                  setState(() {
                    _activo = false;
                    _segundos = 25 * 60;
                  });
                },
                child: const Text('Reiniciar'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('OBSERVACIONES',
            style: TextStyle(
                color: ColoresApp.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: widget.descripcionController,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: 'Notas o especificaciones...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
      ],
    );
  }
}