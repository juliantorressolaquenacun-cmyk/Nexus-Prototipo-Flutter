import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/datos_app.dart';
import '../models/elemento.dart';
import '../models/tipos_elemento.dart';
import '../services/api_service.dart';

class TareasPanel extends StatelessWidget {
  final DatosApp datos;
  final ApiService api;
  final VoidCallback alCerrar;
  final VoidCallback alCambiar;
  final ValueChanged<ElementoMapa> alEnfocarElemento;
  final ValueChanged<ElementoMapa> alAbrirDetalle;

  const TareasPanel({
    super.key,
    required this.datos,
    required this.api,
    required this.alCerrar,
    required this.alCambiar,
    required this.alEnfocarElemento,
    required this.alAbrirDetalle,
  });

  @override
  Widget build(BuildContext context) {
    final tareas = datos.elementosDeTipo(TipoElemento.tarea);

    return Container(
      width: 320,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: ColoresApp.borde),
        boxShadow: const [BoxShadow(color: Color(0x180F172A), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.checklist_rounded, color: Color(0xFF1E40AF), size: 19),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Tareas del mapa',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              IconButton(icon: const Icon(Icons.close, size: 18), onPressed: alCerrar),
            ],
          ),
          const Divider(color: Color(0xFFE2E8F0)),
          Expanded(
            child: tareas.isEmpty
                ? const Center(
                    child: Text('No hay tareas en el mapa.',
                        style: TextStyle(color: ColoresApp.textoTenue, fontSize: 13)),
                  )
                : ListView.separated(
                    itemCount: tareas.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, index) {
                      final t = tareas[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: ColoresApp.superficieSuave,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: ColoresApp.borde),
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: t.completada,
                            activeColor: const Color(0xFF1E40AF),
                            onChanged: (v) {
                              t.completada = v ?? false;
                              api.actualizarElemento(t);
                              alCambiar();
                            },
                          ),
                          title: Text(
                            t.titulo,
                            style: TextStyle(
                              fontSize: 14,
                              decoration: t.completada
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          subtitle: Text('Prioridad: ${t.prioridad.name.toUpperCase()}',
                              style: const TextStyle(color: ColoresApp.textoTenue, fontSize: 11)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.my_location, size: 17),
                                onPressed: () => alEnfocarElemento(t),
                              ),
                              IconButton(
                                icon: const Icon(Icons.open_in_new, size: 17),
                                onPressed: () => alAbrirDetalle(t),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}