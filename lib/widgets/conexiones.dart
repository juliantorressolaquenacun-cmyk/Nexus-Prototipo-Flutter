import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/conexion.dart';
import '../models/elemento.dart';

class MapaPainter extends CustomPainter {
  final List<ElementoMapa> elementos;
  final List<ConexionMapa> conexiones;

  MapaPainter({required this.elementos, required this.conexiones});

  Offset _centroTarjeta(ElementoMapa e) => Offset(e.x + 105, e.y + 68);

  ElementoMapa? _buscar(String id) {
    for (final e in elementos) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = ColoresApp.lineaConexion
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    for (final c in conexiones) {
      final a = _buscar(c.desdeId);
      final b = _buscar(c.hastaId);
      if (a == null || b == null) continue;
      canvas.drawLine(_centroTarjeta(a), _centroTarjeta(b), pincel);
    }
  }

  @override
  bool shouldRepaint(covariant MapaPainter oldDelegate) => true;
}