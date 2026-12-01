class ItemRecurso {
  String id;
  String titulo;
  String urlORuta;
  bool esArchivo;
  String descripcion;

  ItemRecurso({
    required this.id,
    required this.titulo,
    this.urlORuta = '',
    this.esArchivo = false,
    this.descripcion = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'urlORuta': urlORuta,
        'esArchivo': esArchivo,
        'descripcion': descripcion,
      };

  factory ItemRecurso.fromJson(Map<String, dynamic> json) => ItemRecurso(
        id: (json['id'] ?? '').toString(),
        titulo: json['titulo'] ?? '',
        urlORuta: json['urlORuta'] ?? '',
        esArchivo: json['esArchivo'] ?? false,
        descripcion: json['descripcion'] ?? '',
      );
}