class Transacao {
  final int? id;
  final String titulo;
  final double valor;
  final DateTime data;
  final String tipo; // "receita" ou "despesa"
  final String categoria;
  final int usuarioId; // novo campo obrigatório

  Transacao({
    this.id,
    required this.titulo,
    required this.valor,
    required this.data,
    required this.tipo,
    required this.categoria,
    required this.usuarioId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'valor': valor,
      'data': data.toIso8601String(),
      'tipo': tipo,
      'categoria': categoria,
      'usuarioId': usuarioId,
    };
  }

  factory Transacao.fromMap(Map<String, dynamic> map) {
    return Transacao(
      id: map['id'],
      titulo: map['titulo'],
      valor: map['valor'],
      data: DateTime.parse(map['data']),
      tipo: map['tipo'],
      categoria: map['categoria'],
      usuarioId: map['usuarioId'],
    );
  }
}
