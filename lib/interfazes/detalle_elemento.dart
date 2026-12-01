import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../estilo_principal/estilos_tipos.dart';
import '../models/elemento.dart';
import '../models/tipos_elemento.dart';
import '../ventanas_emergentes/color_rgb.dart';
import '../views/carpeta.dart';
import '../views/meta.dart';
import '../views/nota.dart';
import '../views/recurso.dart';
import '../views/tarea.dart';

class DetalleElementoScreen extends StatefulWidget {
  final ElementoMapa elemento;

  const DetalleElementoScreen({super.key, required this.elemento});

  @override
  State<DetalleElementoScreen> createState() => _DetalleElementoScreenState();
}

class _DetalleElementoScreenState extends State<DetalleElementoScreen> {
  late TextEditingController _tituloController;
  late TextEditingController _descripcionController;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.elemento.titulo);
    _descripcionController =
        TextEditingController(text: widget.elemento.descripcion);
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _guardar() {
    final titulo = _tituloController.text.trim();
    if (titulo.isNotEmpty) widget.elemento.titulo = titulo;
    widget.elemento.descripcion = _descripcionController.text;
    widget.elemento.recalcularProgresoMeta();
  }

  Future<void> _confirmarEliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: const Text('Eliminar elemento'),
        content: Text('¿Confirma eliminar "${widget.elemento.titulo}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ColoresApp.peligro),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar == true && mounted) Navigator.pop(context, 'eliminar');
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.elemento.colorBase;

    return Scaffold(
      backgroundColor: ColoresApp.fondo,
      appBar: AppBar(
        title: Row(
          children: [
            Icon(iconoTipo(widget.elemento.tipo), color: Colors.white, size: 19),
            const SizedBox(width: 8),
            Text(nombreTipo(widget.elemento.tipo)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final nuevo = await showDialog<Color>(
                context: context,
                builder: (_) => PaletaRgbDialog(
                  colorInicial: color,
                  titulo: 'Color del elemento',
                ),
              );
              if (nuevo != null && mounted) {
                setState(() => widget.elemento.colorPersonalizado = nuevo.value);
              }
            },
            icon: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Colors.white),
              ),
            ),
            label: const Text('Color', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TÍTULO',
                    style: TextStyle(
                        color: ColoresApp.textoSecundario,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                TextField(
                  controller: _tituloController,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 20),
                _vistaPorTipo(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: ColoresApp.borde)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: ColoresApp.peligro),
                  onPressed: _confirmarEliminar,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Eliminar'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    _guardar();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check, size: 17),
                  label: const Text('Guardar y volver'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _vistaPorTipo() {
    switch (widget.elemento.tipo) {
      case TipoElemento.carpeta:
        return VistaCarpeta(
          elemento: widget.elemento,
          descripcionController: _descripcionController,
          alActualizar: () => setState(() {}),
        );
      case TipoElemento.meta:
        return VistaMeta(
          elemento: widget.elemento,
          descripcionController: _descripcionController,
          alActualizar: () => setState(() {}),
        );
      case TipoElemento.tarea:
        return VistaTarea(
          elemento: widget.elemento,
          descripcionController: _descripcionController,
        );
      case TipoElemento.nota:
        return VistaNota(elemento: widget.elemento);
      case TipoElemento.recurso:
        return VistaRecurso(
          elemento: widget.elemento,
          descripcionController: _descripcionController,
        );
    }
  }
}