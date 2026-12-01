import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/elemento.dart';
import '../models/nota.dart';
import '../ventanas_emergentes/color_rgb.dart';

class VistaNota extends StatefulWidget {
  final ElementoMapa elemento;

  const VistaNota({super.key, required this.elemento});

  @override
  State<VistaNota> createState() => _VistaNotaState();
}

class _VistaNotaState extends State<VistaNota> {
  late TextEditingController _hojaController;
  int _indice = 0;

  @override
  void initState() {
    super.initState();
    if (widget.elemento.hojas.isEmpty) {
      widget.elemento.hojas.add(HojaNota(id: 'hoja_1', titulo: 'Hoja 1'));
    }
    _hojaController =
        TextEditingController(text: widget.elemento.hojas[0].contenido);
  }

  @override
  void dispose() {
    _hojaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.elemento.colorBase;
    final hoja = widget.elemento.hojas[_indice];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('HOJAS DEL DOCUMENTO',
            style: TextStyle(
                color: ColoresApp.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < widget.elemento.hojas.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(widget.elemento.hojas[i].titulo),
                    selected: i == _indice,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    selectedColor: ColoresApp.primario,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: i == _indice ? Colors.white : ColoresApp.textoPrincipal,
                    ),
                    onSelected: (_) {
                      setState(() {
                        hoja.contenido = _hojaController.text;
                        _indice = i;
                        _hojaController.text = widget.elemento.hojas[i].contenido;
                      });
                    },
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    hoja.contenido = _hojaController.text;
                    final num = widget.elemento.hojas.length + 1;
                    widget.elemento.hojas.add(
                      HojaNota(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        titulo: 'Hoja $num',
                      ),
                    );
                    _indice = widget.elemento.hojas.length - 1;
                    _hojaController.text = '';
                  });
                },
                icon: const Icon(Icons.add, size: 15),
                label: const Text('Nueva hoja'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: ColoresApp.borde),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.format_bold,
                    size: 20, color: hoja.negrita ? color : ColoresApp.textoSecundario),
                onPressed: () => setState(() => hoja.negrita = !hoja.negrita),
              ),
              IconButton(
                icon: const Icon(Icons.text_decrease, size: 19),
                onPressed: () {
                  if (hoja.tamanoFuente > 12) setState(() => hoja.tamanoFuente -= 2);
                },
              ),
              Text('${hoja.tamanoFuente.round()}', style: const TextStyle(fontSize: 12)),
              IconButton(
                icon: const Icon(Icons.text_increase, size: 19),
                onPressed: () {
                  if (hoja.tamanoFuente < 28) setState(() => hoja.tamanoFuente += 2);
                },
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  final nuevo = await showDialog<Color>(
                    context: context,
                    builder: (_) => PaletaRgbDialog(
                      colorInicial: Color(hoja.colorTexto),
                      titulo: 'Color del texto',
                    ),
                  );
                  if (nuevo != null && mounted) {
                    setState(() => hoja.colorTexto = nuevo.value);
                  }
                },
                icon: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Color(hoja.colorTexto),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: ColoresApp.bordeFuerte),
                  ),
                ),
                label: const Text('Color texto'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _hojaController,
          maxLines: 14,
          style: TextStyle(
            color: Color(hoja.colorTexto),
            fontSize: hoja.tamanoFuente,
            fontWeight: hoja.negrita ? FontWeight.bold : FontWeight.normal,
          ),
          decoration: InputDecoration(
            hintText: 'Redacte el contenido de ${hoja.titulo}...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          ),
          onChanged: (t) => hoja.contenido = t,
        ),
      ],
    );
  }
}