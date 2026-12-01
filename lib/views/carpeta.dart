import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../estilo_principal/estilos_tipos.dart';
import '../interfazes/detalle_elemento.dart';
import '../models/elemento.dart';
import '../models/tipos_elemento.dart';
import '../ventanas_emergentes/nombre_simple.dart';

class VistaCarpeta extends StatefulWidget {
  final ElementoMapa elemento;
  final TextEditingController descripcionController;
  final VoidCallback alActualizar;

  const VistaCarpeta({
    super.key,
    required this.elemento,
    required this.descripcionController,
    required this.alActualizar,
  });

  @override
  State<VistaCarpeta> createState() => _VistaCarpetaState();
}

class _VistaCarpetaState extends State<VistaCarpeta> {
  final TextEditingController _buscadorController = TextEditingController();
  String _filtro = 'TODOS';

  @override
  void dispose() {
    _buscadorController.dispose();
    super.dispose();
  }

  Future<void> _crearDentro(TipoElemento tipo) async {
    final nombre = await showDialog<String>(
      context: context,
      builder: (_) => DialogoNombreSimple(
        titulo: 'Crear ${nombreTipo(tipo)} dentro',
        etiqueta: 'Nombre de la ${nombreTipo(tipo).toLowerCase()}',
      ),
    );
    if (nombre == null || nombre.trim().isEmpty || !mounted) return;
    setState(() {
      widget.elemento.elementosInternos.add(
        ElementoMapa(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          titulo: nombre.trim(),
          tipo: tipo,
        ),
      );
    });
    widget.alActualizar();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.elemento.colorBase;
    final texto = _buscadorController.text.toLowerCase();
    final listaFiltrada = widget.elemento.elementosInternos.where((item) {
      final coincideTipo = _filtro == 'TODOS' || item.tipo.name == _filtro;
      final coincideTexto =
          texto.isEmpty || item.titulo.toLowerCase().contains(texto);
      return coincideTipo && coincideTexto;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('DESCRIPCIÓN',
            style: TextStyle(
                color: ColoresApp.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: widget.descripcionController,
          maxLines: 2,
          decoration: InputDecoration(
            hintText: 'Descripción de la carpeta (opcional)',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CONTENIDO (${widget.elemento.elementosInternos.length})',
              style: const TextStyle(
                  color: ColoresApp.textoSecundario,
                  fontSize: 11,
                  fontWeight: FontWeight.w700),
            ),
            PopupMenuButton<TipoElemento>(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              onSelected: _crearDentro,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: ColoresApp.primario,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 15, color: Colors.white),
                    SizedBox(width: 5),
                    Text('Agregar aquí',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ),
              itemBuilder: (_) => const [
                PopupMenuItem(value: TipoElemento.meta, child: Text('Nueva Meta')),
                PopupMenuItem(value: TipoElemento.tarea, child: Text('Nueva Tarea')),
                PopupMenuItem(value: TipoElemento.nota, child: Text('Nueva Nota')),
                PopupMenuItem(value: TipoElemento.recurso, child: Text('Nuevo Recurso')),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _buscadorController,
                decoration: InputDecoration(
                  hintText: 'Buscar dentro...',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ColoresApp.borde),
              ),
              child: DropdownButton<String>(
                value: _filtro,
                dropdownColor: Colors.white,
                underline: const SizedBox.shrink(),
                items: [
                  const DropdownMenuItem(value: 'TODOS', child: Text('Todos')),
                  DropdownMenuItem(value: TipoElemento.meta.name, child: const Text('Metas')),
                  DropdownMenuItem(value: TipoElemento.tarea.name, child: const Text('Tareas')),
                  DropdownMenuItem(value: TipoElemento.nota.name, child: const Text('Notas')),
                  DropdownMenuItem(value: TipoElemento.recurso.name, child: const Text('Recursos')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _filtro = v);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (listaFiltrada.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: ColoresApp.borde),
            ),
            child: Column(
              children: [
                Icon(Icons.folder_open_outlined, color: color, size: 28),
                const SizedBox(height: 8),
                const Text('Carpeta vacía',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(onPressed: () => _crearDentro(TipoElemento.meta), child: const Text('+ Meta')),
                    OutlinedButton(onPressed: () => _crearDentro(TipoElemento.tarea), child: const Text('+ Tarea')),
                    OutlinedButton(onPressed: () => _crearDentro(TipoElemento.nota), child: const Text('+ Nota')),
                    OutlinedButton(onPressed: () => _crearDentro(TipoElemento.recurso), child: const Text('+ Recurso')),
                  ],
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: listaFiltrada.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, index) {
              final item = listaFiltrada[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: ColoresApp.borde),
                ),
                child: ListTile(
                  leading: Icon(iconoTipo(item.tipo), color: item.colorBase),
                  title: Text(item.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(nombreTipo(item.tipo), style: TextStyle(color: item.colorBase, fontSize: 12)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: () {
                      setState(() {
                        widget.elemento.elementosInternos.removeWhere((e) => e.id == item.id);
                      });
                      widget.alActualizar();
                    },
                  ),
                  onTap: () async {
                    final res = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalleElementoScreen(elemento: item),
                      ),
                    );
                    if (!mounted) return;
                    setState(() {
                      if (res == 'eliminar') {
                        widget.elemento.elementosInternos.removeWhere((e) => e.id == item.id);
                      }
                    });
                    widget.alActualizar();
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}