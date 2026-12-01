import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';

class DialogoNombreSimple extends StatefulWidget {
  final String titulo;
  final String etiqueta;

  const DialogoNombreSimple({
    super.key,
    required this.titulo,
    required this.etiqueta,
  });

  @override
  State<DialogoNombreSimple> createState() => _DialogoNombreSimpleState();
}

class _DialogoNombreSimpleState extends State<DialogoNombreSimple> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ColoresApp.tarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      title: Text(widget.titulo,
          style: const TextStyle(color: ColoresApp.textoPrincipal)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: const TextStyle(color: ColoresApp.textoPrincipal),
        decoration: InputDecoration(
          labelText: widget.etiqueta,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Crear'),
        ),
      ],
    );
  }
}