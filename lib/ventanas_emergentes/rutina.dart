import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/rutina.dart';

class DialogoRutina extends StatefulWidget {
  final Rutina? rutina;

  const DialogoRutina({super.key, this.rutina});

  @override
  State<DialogoRutina> createState() => _DialogoRutinaState();
}

class _DialogoRutinaState extends State<DialogoRutina> {
  late TextEditingController _tituloController;
  late TimeOfDay _hora;
  late List<int> _dias;
  final List<String> _letras = const ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.rutina?.titulo ?? '');
    _hora = TimeOfDay(
      hour: widget.rutina?.hora ?? 9,
      minute: widget.rutina?.minuto ?? 0,
    );
    _dias = List<int>.from(widget.rutina?.diasSemana ?? [1, 2, 3, 4, 5]);
  }

  @override
  void dispose() {
    _tituloController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ColoresApp.tarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      title: Text(
        widget.rutina == null ? 'Nueva rutina' : 'Editar rutina',
        style: const TextStyle(color: ColoresApp.textoPrincipal),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _tituloController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Nombre de la rutina',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () async {
                final elegida = await showTimePicker(
                  context: context,
                  initialTime: _hora,
                );
                if (elegida != null && mounted) setState(() => _hora = elegida);
              },
              icon: const Icon(Icons.access_time),
              label: Text(
                'Hora: ${_hora.hour.toString().padLeft(2, '0')}:${_hora.minute.toString().padLeft(2, '0')}',
              ),
            ),
            const SizedBox(height: 14),
            const Text('Días de la semana',
                style: TextStyle(color: ColoresApp.textoSecundario, fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: List.generate(7, (index) {
                final dia = index + 1;
                final activo = _dias.contains(dia);
                return FilterChip(
                  label: Text(_letras[index]),
                  selected: activo,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  selectedColor: ColoresApp.primario,
                  backgroundColor: const Color(0xFFF1F5F9),
                  labelStyle: TextStyle(
                    color: activo ? Colors.white : ColoresApp.textoPrincipal,
                  ),
                  onSelected: (marcado) {
                    setState(() {
                      if (marcado) {
                        _dias.add(dia);
                        _dias.sort();
                      } else if (_dias.length > 1) {
                        _dias.remove(dia);
                      }
                    });
                  },
                );
              }),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () {
            final titulo = _tituloController.text.trim();
            if (titulo.isEmpty) return;
            Navigator.pop(
              context,
              Rutina(
                id: widget.rutina?.id ?? '',
                titulo: titulo,
                hora: _hora.hour,
                minuto: _hora.minute,
                diasSemana: _dias,
                racha: widget.rutina?.racha ?? 0,
                ultimaFechaCompletada: widget.rutina?.ultimaFechaCompletada,
              ),
            );
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}