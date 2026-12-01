import 'conexion.dart';
import 'elemento.dart';
import 'rutina.dart';
import 'tipos_elemento.dart';

class DatosApp {
  final List<ElementoMapa> elementos = [];
  final List<ConexionMapa> conexiones = [];
  final List<Rutina> rutinas = [];

  List<ElementoMapa> elementosDeTipo(TipoElemento tipo) =>
      elementos.where((e) => e.tipo == tipo).toList();

  List<ElementoMapa> get tareasPendientes => elementos
      .where((e) => e.tipo == TipoElemento.tarea && !e.completada)
      .toList();
}