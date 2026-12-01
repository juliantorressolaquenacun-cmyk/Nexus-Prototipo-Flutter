import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../estilo_principal/estilos_tipos.dart';
import '../models/datos_app.dart';
import '../models/tipos_elemento.dart';
import '../services/api_service.dart';

class AjustesScreen extends StatefulWidget {
  final DatosApp datos;
  final ApiService api;

  const AjustesScreen({super.key, required this.datos, required this.api});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  Future<void> _limpiar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: const Text('Limpiar mapa'),
        content: const Text('Se eliminarán todos los elementos de PostgreSQL.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ColoresApp.peligro),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmar == true && mounted) {
      await widget.api.limpiarMapa();
      if (!mounted) return;
      setState(() {
        widget.datos.elementos.clear();
        widget.datos.conexiones.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondo,
      appBar: AppBar(title: const Text('Configuración')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: ColoresApp.borde),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.api.nombreUsuario ?? 'Usuario',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  Text('${widget.api.correoUsuario ?? ''} • PostgreSQL: Nexus_Prototipo',
                      style: const TextStyle(color: ColoresApp.textoTenue, fontSize: 12)),
                  const Divider(height: 24, color: Color(0xFFE2E8F0)),
                  _fila('Total de elementos', '${widget.datos.elementos.length}'),
                  _fila('Conexiones activas', '${widget.datos.conexiones.length}'),
                  _fila('Rutinas registradas', '${widget.datos.rutinas.length}'),
                  const Divider(height: 24, color: Color(0xFFE2E8F0)),
                  for (final tipo in TipoElemento.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(width: 10, height: 10, color: colorTipo(tipo)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(nombreTipo(tipo))),
                          Text('${widget.datos.elementosDeTipo(tipo).length}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColoresApp.peligro,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _limpiar,
                    icon: const Icon(Icons.delete_sweep_outlined),
                    label: const Text('Limpiar elementos del mapa'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      widget.api.cerrarSesion(widget.datos);
                      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
                    },
                    icon: const Icon(Icons.logout, size: 17),
                    label: const Text('Cerrar sesión'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: const TextStyle(color: ColoresApp.textoSecundario)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}