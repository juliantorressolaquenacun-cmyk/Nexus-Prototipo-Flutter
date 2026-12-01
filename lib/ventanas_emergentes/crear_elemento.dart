import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../estilo_principal/estilos_tipos.dart';
import '../models/elemento.dart';
import '../models/recurso_enlace.dart';
import '../models/tipos_elemento.dart';
import 'color_rgb.dart';

class CrearElementoDialog extends StatefulWidget {
  final TipoElemento tipoInicial;
  final double posicionX;
  final double posicionY;

  const CrearElementoDialog({
    super.key,
    required this.tipoInicial,
    required this.posicionX,
    required this.posicionY,
  });

  @override
  State<CrearElementoDialog> createState() => _CrearElementoDialogState();
}

class _CrearElementoDialogState extends State<CrearElementoDialog> {
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _rutaRecursoController = TextEditingController();

  PrioridadTarea _prioridad = PrioridadTarea.media;
  bool _recursoEsArchivo = false;
  int? _colorPersonalizado;

  @override
  void dispose() {
    _tituloController.dispose();
    _rutaRecursoController.dispose();
    super.dispose();
  }

  Color get _colorActual => _colorPersonalizado != null
      ? Color(_colorPersonalizado!)
      : colorTipo(widget.tipoInicial);

  void _guardar() {
    final titulo = _tituloController.text.trim();
    if (titulo.isEmpty) return;

    final List<ItemRecurso> listaRecursos = [];
    if (widget.tipoInicial == TipoElemento.recurso &&
        _rutaRecursoController.text.trim().isNotEmpty) {
      listaRecursos.add(
        ItemRecurso(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          titulo: titulo,
          urlORuta: _rutaRecursoController.text.trim(),
          esArchivo: _recursoEsArchivo,
        ),
      );
    }

    Navigator.pop(
      context,
      ElementoMapa(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        titulo: titulo,
        tipo: widget.tipoInicial,
        x: widget.posicionX,
        y: widget.posicionY,
        prioridad: _prioridad,
        colorPersonalizado: _colorPersonalizado,
        recursos: listaRecursos,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ColoresApp.tarjeta,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: const BorderSide(color: ColoresApp.borde),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(iconoTipo(widget.tipoInicial), color: _colorActual, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Nuevo: ${nombreTipo(widget.tipoInicial)}',
                      style: const TextStyle(
                        color: ColoresApp.textoPrincipal,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Tooltip(
                    message: 'Seleccionar color RGB',
                    child: InkWell(
                      onTap: () async {
                        final color = await showDialog<Color>(
                          context: context,
                          builder: (_) => PaletaRgbDialog(
                            colorInicial: _colorActual,
                            titulo: 'Color del elemento',
                          ),
                        );
                        if (color != null && mounted) {
                          setState(() => _colorPersonalizado = color.toARGB32());
                        }
                      },
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _colorActual,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: ColoresApp.bordeFuerte),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: Color(0xFFE2E8F0), height: 24),
              TextField(
                controller: _tituloController,
                autofocus: true,
                style: const TextStyle(color: ColoresApp.textoPrincipal, fontSize: 14),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _guardar(),
                decoration: InputDecoration(
                  labelText: 'Título',
                  filled: true,
                  fillColor: ColoresApp.superficieSuave,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
              if (widget.tipoInicial == TipoElemento.tarea) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Prioridad',
                        style: TextStyle(color: ColoresApp.textoSecundario, fontSize: 13)),
                    DropdownButton<PrioridadTarea>(
                      value: _prioridad,
                      dropdownColor: ColoresApp.tarjeta,
                      underline: const SizedBox.shrink(),
                      style: TextStyle(
                        color: _colorActual,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      items: PrioridadTarea.values.map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text(p.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (nuevo) {
                        if (nuevo != null) setState(() => _prioridad = nuevo);
                      },
                    ),
                  ],
                ),
              ],
              if (widget.tipoInicial == TipoElemento.recurso) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Sitio web', style: TextStyle(fontSize: 12)),
                      selected: !_recursoEsArchivo,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      selectedColor: _colorActual.withAlpha(35),
                      backgroundColor: const Color(0xFFF1F5F9),
                      onSelected: (_) => setState(() => _recursoEsArchivo = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Archivo', style: TextStyle(fontSize: 12)),
                      selected: _recursoEsArchivo,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      selectedColor: _colorActual.withAlpha(35),
                      backgroundColor: const Color(0xFFF1F5F9),
                      onSelected: (_) => setState(() => _recursoEsArchivo = true),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _rutaRecursoController,
                  style: const TextStyle(color: ColoresApp.textoPrincipal, fontSize: 13),
                  onSubmitted: (_) => _guardar(),
                  decoration: InputDecoration(
                    hintText: _recursoEsArchivo
                        ? 'Ruta o nombre del archivo (opcional)'
                        : 'https://... (opcional)',
                    filled: true,
                    fillColor: ColoresApp.superficieSuave,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: _guardar, child: const Text('Crear')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}