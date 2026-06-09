class Usuario {
  final int? id;
  final String nome;
  final String email;
  final String senha;
  double rendaMensal;

  Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.senha,
    this.rendaMensal = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'senha': senha,
      'rendaMensal': rendaMensal,
    };
  }

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'],
      nome: map['nome'],
      email: map['email'],
      senha: map['senha'],
      rendaMensal: map['rendaMensal'],
    );
  }
}
