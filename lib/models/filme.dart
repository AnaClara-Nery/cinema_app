class Filme {
  final String? id; // gerado pela API
  final String titulo;
  final String genero;
  final int duracao; // em minutos

  Filme({this.id, required this.titulo, required this.genero, required this.duracao});

  factory Filme.fromJson(Map<String, dynamic> json) => Filme(
        id: json['id']?.toString(),
        titulo: (json['titulo'] ?? '').toString(),
        genero: (json['genero'] ?? '').toString(),
        duracao: int.tryParse(json['duracao'].toString()) ?? 0,
      );

  // O id não é enviado: a API gera no POST e ele vai na URL no PUT.
  Map<String, dynamic> toJson() => {
        'titulo': titulo,
        'genero': genero,
        'duracao': duracao,
      };
}
