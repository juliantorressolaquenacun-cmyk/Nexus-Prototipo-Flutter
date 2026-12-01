import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/recurso_enlace.dart';

class DialogoAgregarRecurso extends StatefulWidget {
  final bool esArchivo;

  const DialogoAgregarRecurso({super.key, required this.esArchivo});

  @override
  State<DialogoAgregarRecurso> createState() => _DialogoAgregarRecursoState();
}

class _DialogoAgregarRecursoState extends State<DialogoAgregarRecurso> {
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _rutaController = TextEditingController();

  @override
  void dispose() {
    _tituloController.dispose();
    _rutaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ColoresApp.tarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      title: Text(
        widget.esArchivo ? 'Agregar archivo' : 'Agregar sitio web',
        style: const TextStyle(color: ColoresApp.textoPrincipal),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _tituloController,
            style: const TextStyle(color: ColoresApp.textoPrincipal),
            decoration: InputDecoration(
              labelText: 'Título',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _rutaController,
            style: const TextStyle(color: ColoresApp.textoPrincipal),
            decoration: InputDecoration(
              labelText: widget.esArchivo ? 'Ruta o nombre del archivo' : 'URL',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_tituloController.text.trim().isEmpty) return;
            Navigator.pop(
              context,
              ItemRecurso(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                titulo: _tituloController.text.trim(),
                urlORuta: _rutaController.text.trim(),
                esArchivo: widget.esArchivo,
              ),
            );
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}