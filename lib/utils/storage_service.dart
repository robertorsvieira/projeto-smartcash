import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/usuario.dart';
import '../models/transacao.dart';

class StorageService {
  static const String _usuariosKey = 'usuarios';
  static const String _transacoesKey = 'transacoes';

  static Future<void> salvarUsuarios(List<Usuario> usuarios) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> usuariosJson = usuarios
        .map((u) => jsonEncode({
              'id': u.id,
              'nome': u.nome,
              'email': u.email,
              'senha': u.senha,
              'rendaMensal': u.rendaMensal,
            }))
        .toList();
    await prefs.setStringList(_usuariosKey, usuariosJson);
  }

  static Future<List<Usuario>> carregarUsuarios() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? usuariosJson = prefs.getStringList(_usuariosKey);
    if (usuariosJson == null) return [];
    return usuariosJson.map((json) {
      final Map<String, dynamic> map = jsonDecode(json);
      return Usuario(
        id: map['id'],
        nome: map['nome'],
        email: map['email'],
        senha: map['senha'],
        rendaMensal: map['rendaMensal']?.toDouble() ?? 0.0,
      );
    }).toList();
  }

  static Future<void> salvarTransacoes(List<Transacao> transacoes) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> transacoesJson = transacoes
        .map((t) => jsonEncode({
              'id': t.id,
              'titulo': t.titulo,
              'valor': t.valor,
              'data': t.data.toIso8601String(),
              'tipo': t.tipo,
              'categoria': t.categoria,
              'usuarioId': t.usuarioId,
            }))
        .toList();
    await prefs.setStringList(_transacoesKey, transacoesJson);
  }

  static Future<List<Transacao>> carregarTransacoes() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? transacoesJson = prefs.getStringList(_transacoesKey);
    if (transacoesJson == null) return [];
    return transacoesJson.map((json) {
      final Map<String, dynamic> map = jsonDecode(json);
      return Transacao(
        id: map['id'],
        titulo: map['titulo'],
        valor: map['valor'].toDouble(),
        data: DateTime.parse(map['data']),
        tipo: map['tipo'],
        categoria: map['categoria'],
        usuarioId: map['usuarioId'],
      );
    }).toList();
  }
}
