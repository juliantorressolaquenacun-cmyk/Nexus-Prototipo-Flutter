import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';

class PaletaRgbDialog extends StatefulWidget {
  final Color colorInicial;
  final String titulo;

  const PaletaRgbDialog({
    super.key,
    required this.colorInicial,
    this.titulo = 'Seleccionar color',
  });

  @override
  State<PaletaRgbDialog> createState() => _PaletaRgbDialogState();
}

class _PaletaRgbDialogState extends State<PaletaRgbDialog> {
  late int _r;
  late int _g;
  late int _b;

  static const List<Color> _coloresRapidos = [
    Color(0xFF1B263B),
    Color(0xFF1E40AF),
    Color(0xFF065F46),
    Color(0xFF92400E),
    Color(0xFF0E7490),
    Color(0xFF334155),
    Color(0xFFB91C1C),
    Color(0xFF0F172A),
  ];

  @override
  void initState() {
    super.initState();
    _r = (widget.colorInicial.r * 255).round();
    _g = (widget.colorInicial.g * 255).round();
    _b = (widget.colorInicial.b * 255).round();
  }

  Color get _colorActual => Color.fromARGB(255, _r, _g, _b);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ColoresApp.tarjeta,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: const BorderSide(color: ColoresApp.borde),
      ),
      title: Text(
        widget.titulo,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: ColoresApp.textoPrincipal,
        ),
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 44,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _colorActual,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ColoresApp.bordeFuerte),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'COLORES PREDEFINIDOS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: ColoresApp.textoSecundario,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _coloresRapidos.map((color) {
                return InkWell(
                  onTap: () {
                    setState(() {
                      _r = (color.r * 255).round();
                      _g = (color.g * 255).round();
                      _b = (color.b * 255).round();
                    });
                  },
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: ColoresApp.bordeFuerte),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _sliderRgb('R', _r, const Color(0xFFB91C1C), (v) => setState(() => _r = v)),
            _sliderRgb('G', _g, const Color(0xFF065F46), (v) => setState(() => _g = v)),
            _sliderRgb('B', _b, const Color(0xFF1E40AF), (v) => setState(() => _b = v)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar', style: TextStyle(color: ColoresApp.textoSecundario)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B263B),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            elevation: 0,
          ),
          onPressed: () => Navigator.pop(context, _colorActual),
          child: const Text('Aplicar'),
        ),
      ],
    );
  }

  Widget _sliderRgb(String etiqueta, int valor, Color colorActivo, ValueChanged<int> alMover) {
    return Row(
      children: [
        SizedBox(
          width: 18,
          child: Text(
            etiqueta,
            style: const TextStyle(fontWeight: FontWeight.w600, color: ColoresApp.textoPrincipal),
          ),
        ),
        Expanded(
          child: Slider(
            value: valor.toDouble(),
            min: 0,
            max: 255,
            activeColor: colorActivo,
            onChanged: (v) => alMover(v.round()),
          ),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$valor',
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12, color: ColoresApp.textoSecundario),
          ),
        ),
      ],
    );
  }
}