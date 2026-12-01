import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/datos_app.dart';
import '../models/rutina.dart';
import '../services/api_service.dart';
import '../ventanas_emergentes/rutina.dart';

class RutinasPanel extends StatefulWidget {
  final DatosApp datos;
  final ApiService api;
  final VoidCallback alCerrar;
  final VoidCallback alCambiar;

  const RutinasPanel({
    super.key,
    required this.datos,
    required this.api,
    required this.alCerrar,
    required this.alCambiar,
  });

  @override
  State<RutinasPanel> createState() => _RutinasPanelState();
}

class _RutinasPanelState extends State<RutinasPanel> {
  final List<String> _letras = const ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  String _formatoHora(int h, int m) =>
      '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

  String _textoDias(List<int> dias) {
    if (dias.length == 7) return 'Todos los días';
    return dias.map((d) => _letras[d - 1]).join(', ');
  }

  Future<void> _alternar(Rutina r) async {
    final hoy = DateTime.now();
    final clave = '${hoy.year}-${hoy.month}-${hoy.day}';
    setState(() {
      if (r.completadaHoy()) {
        r.ultimaFechaCompletada = null;
        if (r.racha > 0) r.racha--;
      } else {
        r.ultimaFechaCompletada = clave;
        r.racha++;
      }
    });
    await widget.api.actualizarRutina(r);
    widget.alCambiar();
  }

  Future<void> _abrirFormulario({Rutina? existente}) async {
    final resultado = await showDialog<Rutina>(
      context: context,
      builder: (_) => DialogoRutina(rutina: existente),
    );
    if (resultado == null || !mounted) return;

    if (existente == null) {
      final guardada = await widget.api.crearRutina(resultado);
      if (mounted) setState(() => widget.datos.rutinas.add(guardada ?? resultado));
    } else {
      setState(() {
        existente.titulo = resultado.titulo;
        existente.hora = resultado.hora;
        existente.minuto = resultado.minuto;
        existente.diasSemana = resultado.diasSemana;
      });
      await widget.api.actualizarRutina(existente);
    }
    widget.alCambiar();
  }

  @override
  Widget build(BuildContext context) {
    final rutinas = widget.datos.rutinas;

    return Container(
      width: 330,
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
              const Icon(Icons.repeat_rounded, color: ColoresApp.primario, size: 19),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Rutinas',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              TextButton.icon(
                onPressed: () => _abrirFormulario(),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Nueva'),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: widget.alCerrar,
              ),
            ],
          ),
          const Divider(color: Color(0xFFE2E8F0)),
          Expanded(
            child: rutinas.isEmpty
                ? const Center(
                    child: Text(
                      'No hay rutinas.\nPulsa "+ Nueva" para agregar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ColoresApp.textoTenue, fontSize: 13),
                    ),
                  )
                : ListView.separated(
                    itemCount: rutinas.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final r = rutinas[index];
                      final hecha = r.completadaHoy();
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ColoresApp.superficieSuave,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: ColoresApp.borde),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: hecha,
                                  activeColor: ColoresApp.primario,
                                  onChanged: (_) => _alternar(r),
                                ),
                                Expanded(
                                  child: Text(
                                    r.titulo,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      decoration: hecha
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 17),
                                  onPressed: () => _abrirFormulario(existente: r),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: ColoresApp.peligro, size: 17),
                                  onPressed: () async {
                                    await widget.api.eliminarRutina(r.id);
                                    if (!mounted) return;
                                    setState(() => rutinas.removeAt(index));
                                    widget.alCambiar();
                                  },
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                '${_formatoHora(r.hora, r.minuto)} • ${_textoDias(r.diasSemana)} • Racha: ${r.racha}',
                                style: const TextStyle(color: ColoresApp.textoTenue, fontSize: 12),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Recordatorio de rutina: ${r.titulo}'),
                                      backgroundColor: ColoresApp.primario,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.notifications_active_outlined, size: 14),
                                label: const Text('Probar aviso', style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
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