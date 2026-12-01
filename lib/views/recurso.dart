import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../estilo_principal/colores_app.dart';
import '../models/elemento.dart';
import '../models/recurso_enlace.dart';
import '../ventanas_emergentes/agregar_recurso.dart';

class VistaRecurso extends StatefulWidget {
  final ElementoMapa elemento;
  final TextEditingController descripcionController;

  const VistaRecurso({
    super.key,
    required this.elemento,
    required this.descripcionController,
  });

  @override
  State<VistaRecurso> createState() => _VistaRecursoState();
}

class _VistaRecursoState extends State<VistaRecurso> {
  Future<void> _agregar({required bool esArchivo}) async {
    final nuevo = await showDialog<ItemRecurso>(
      context: context,
      builder: (_) => DialogoAgregarRecurso(esArchivo: esArchivo),
    );
    if (nuevo != null && mounted) {
      setState(() => widget.elemento.recursos.add(nuevo));
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.elemento.colorBase;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('ENLACES Y ARCHIVOS (${widget.elemento.recursos.length})',
                style: const TextStyle(
                    color: ColoresApp.textoSecundario,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _agregar(esArchivo: false),
                  icon: Icon(Icons.language, size: 16, color: color),
                  label: Text('+ Web', style: TextStyle(color: color)),
                ),
                TextButton.icon(
                  onPressed: () => _agregar(esArchivo: true),
                  icon: Icon(Icons.insert_drive_file_outlined, size: 16, color: color),
                  label: Text('+ Archivo', style: TextStyle(color: color)),
                ),
              ],
            ),
          ],
        ),
        if (widget.elemento.recursos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: ColoresApp.borde),
            ),
            child: const Text(
              'No hay recursos registrados. Use "+ Web" o "+ Archivo".',
              style: TextStyle(color: ColoresApp.textoTenue, fontSize: 13),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.elemento.recursos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, index) {
              final rec = widget.elemento.recursos[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: ColoresApp.borde),
                ),
                child: ListTile(
                  leading: Icon(
                    rec.esArchivo ? Icons.description_outlined : Icons.public,
                    color: color,
                  ),
                  title: Text(rec.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${rec.esArchivo ? 'Archivo' : 'Sitio web'} • ${rec.urlORuta}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: rec.urlORuta));
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copiado al portapapeles')),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 15),
                        label: const Text('Copiar', style: TextStyle(fontSize: 12)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () => setState(() => widget.elemento.recursos.removeAt(index)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        const SizedBox(height: 20),
        const Text('NOTAS DE REFERENCIA',
            style: TextStyle(
                color: ColoresApp.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: widget.descripcionController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Descripción de estos recursos...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
      ],
    );
  }
}