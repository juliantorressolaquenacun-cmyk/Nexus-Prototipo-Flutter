import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../estilo_principal/estilos_tipos.dart';
import '../models/elemento.dart';
import '../models/tipos_elemento.dart';

class NodoMapaCard extends StatelessWidget {
  final ElementoMapa elemento;
  final bool esOrigenConexion;
  final VoidCallback alTocar;
  final VoidCallback alTocarConectar;
  final VoidCallback? alCambiarTarea;

  const NodoMapaCard({
    super.key,
    required this.elemento,
    required this.esOrigenConexion,
    required this.alTocar,
    required this.alTocarConectar,
    this.alCambiarTarea,
  });

  @override
  Widget build(BuildContext context) {
    final color = elemento.colorBase;

    return GestureDetector(
      onTap: alTocar,
      child: Container(
        width: 210,
        height: 136,
        decoration: BoxDecoration(
          color: ColoresApp.tarjeta,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: esOrigenConexion ? ColoresApp.primario : ColoresApp.bordeFuerte,
            width: esOrigenConexion ? 2.0 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x140F172A), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 3, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(iconoTipo(elemento.tipo), color: color, size: 15),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            nombreTipo(elemento.tipo).toUpperCase(),
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: alTocarConectar,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: esOrigenConexion
                                  ? ColoresApp.primario
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Icon(
                              Icons.link,
                              size: 14,
                              color: esOrigenConexion
                                  ? Colors.white
                                  : ColoresApp.textoSecundario,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      elemento.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ColoresApp.textoPrincipal,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        decoration: elemento.tipo == TipoElemento.tarea &&
                                elemento.completada
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    const Spacer(),
                    _pie(color),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pie(Color color) {
    switch (elemento.tipo) {
      case TipoElemento.carpeta:
        return Text('${elemento.elementosInternos.length} elemento(s)',
            style: const TextStyle(color: ColoresApp.textoTenue, fontSize: 11));
      case TipoElemento.meta:
        return Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: elemento.progresoMeta / 100,
                minHeight: 4,
                backgroundColor: const Color(0xFFE2E8F0),
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            Text('${elemento.progresoMeta}%',
                style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        );
      case TipoElemento.tarea:
        return Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: Checkbox(
                value: elemento.completada,
                activeColor: color,
                onChanged: (_) => alCambiarTarea?.call(),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              elemento.completada ? 'Completada' : 'Pendiente',
              style: TextStyle(
                color: elemento.completada ? color : ColoresApp.textoTenue,
                fontSize: 11,
              ),
            ),
          ],
        );
      case TipoElemento.nota:
        return Text('${elemento.hojas.length} hoja(s)',
            style: const TextStyle(color: ColoresApp.textoTenue, fontSize: 11));
      case TipoElemento.recurso:
        return Text('${elemento.recursos.length} recurso(s)',
            style: const TextStyle(color: ColoresApp.textoTenue, fontSize: 11));
    }
  }
}