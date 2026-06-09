import '../models/usuario.dart';
import '../models/transacao.dart';
import '../utils/database_helper.dart'; // agora usando DatabaseHelper

class DataRepository {
  // ==================== USUÁRIOS ====================
  static Future<List<Usuario>> getUsuarios() async {
    // O DatabaseHelper não tem um método para listar todos, então vamos buscar do cache.
    // Como é um app pequeno, podemos manter em memória ou buscar via email vazio?
    // Melhor: implementar um método no DatabaseHelper para listar todos.
    // Por enquanto, vamos retornar lista vazia (você pode implementar depois).
    // Mas para não quebrar, vou deixar como pendência.
    // Na prática, você pode adicionar um método getAllUsuarios no DatabaseHelper.
    throw UnimplementedError(
        'Implemente getAllUsuarios no DatabaseHelper se necessário');
  }

  static Future<void> addUsuario(Usuario usuario) async {
    await DatabaseHelper.instancia.inserirUsuario(usuario);
  }

  static Future<Usuario?> obterUsuarioPorEmail(String email) async {
    return await DatabaseHelper.instancia.obterUsuarioPorEmail(email);
  }

  static Future<Usuario?> obterUsuarioPorId(int id) async {
    return await DatabaseHelper.instancia.obterUsuarioPorId(id);
  }

  static Future<void> atualizarRendaMensal(
      int usuarioId, double novaRenda) async {
    await DatabaseHelper.instancia.atualizarRendaMensal(usuarioId, novaRenda);
  }

  // ==================== TRANSAÇÕES ====================
  static Future<List<Transacao>> getTransacoes() async {
    // DatabaseHelper não tem método para todas (apenas por usuário)
    // Se precisar de todas, adicione um método no DatabaseHelper.
    throw UnimplementedError('Use getTransacoesPorUsuario');
  }

  static Future<void> addTransacao(Transacao transacao) async {
    await DatabaseHelper.instancia.inserirTransacao(transacao);
  }

  static Future<List<Transacao>> getTransacoesPorUsuario(int usuarioId) async {
    return await DatabaseHelper.instancia.obterTransacoesPorUsuario(usuarioId);
  }

  static Future<List<Transacao>> getTransacoesPorTipo(
      int usuarioId, String tipo) async {
    return await DatabaseHelper.instancia
        .obterTransacoesPorTipo(tipo, usuarioId);
  }

  static Future<double> getTotalPorTipoEUsuario(
      int usuarioId, String tipo) async {
    return await DatabaseHelper.instancia
        .obterTotalPorTipoEUsuario(tipo, usuarioId);
  }
}
