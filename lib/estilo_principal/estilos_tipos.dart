import 'package:flutter/material.dart';
import '../models/tipos_elemento.dart';

String nombreTipo(TipoElemento tipo) {
  switch (tipo) {
    case TipoElemento.carpeta:
      return 'Carpeta';
    case TipoElemento.meta:
      return 'Meta';
    case TipoElemento.tarea:
      return 'Tarea';
    case TipoElemento.nota:
      return 'Nota';
    case TipoElemento.recurso:
      return 'Recurso';
  }
}

Color colorTipo(TipoElemento tipo) {
  switch (tipo) {
    case TipoElemento.carpeta:
      return const Color(0xFF92400E);
    case TipoElemento.meta:
      return const Color(0xFF065F46);
    case TipoElemento.tarea:
      return const Color(0xFF1E40AF);
    case TipoElemento.nota:
      return const Color(0xFF334155);
    case TipoElemento.recurso:
      return const Color(0xFF0E7490);
  }
}

IconData iconoTipo(TipoElemento tipo) {
  switch (tipo) {
    case TipoElemento.carpeta:
      return Icons.folder_outlined;
    case TipoElemento.meta:
      return Icons.flag_outlined;
    case TipoElemento.tarea:
      return Icons.check_box_outlined;
    case TipoElemento.nota:
      return Icons.notes_rounded;
    case TipoElemento.recurso:
      return Icons.link_rounded;
  }
}