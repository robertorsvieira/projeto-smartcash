import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/usuario.dart';
import '../models/transacao.dart';

class DatabaseHelper {
  static final DatabaseHelper instancia = DatabaseHelper._init();
  static SharedPreferences? _prefs;

  DatabaseHelper._init();

  Future<SharedPreferences> get _sharedPrefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ==================== USUÁRIOS ====================
  Future<int> inserirUsuario(Usuario usuario) async {
    final prefs = await _sharedPrefs;
    final usuarios = await _getUsuarios();
    final novoId = usuarios.isEmpty
        ? 1
        : (usuarios.map((u) => u.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    final novoUsuario = Usuario(
      id: novoId,
      nome: usuario.nome,
      email: usuario.email,
      senha: usuario.senha,
      rendaMensal: usuario.rendaMensal,
    );
    usuarios.add(novoUsuario);
    await _saveUsuarios(usuarios);
    return novoId;
  }

  Future<Usuario?> obterUsuarioPorEmail(String email) async {
    final usuarios = await _getUsuarios();
    try {
      return usuarios.firstWhere((u) => u.email == email);
    } catch (e) {
      return null;
    }
  }

  Future<Usuario?> obterUsuarioPorId(int id) async {
    final usuarios = await _getUsuarios();
    try {
      return usuarios.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> atualizarRendaMensal(int usuarioId, double novaRenda) async {
    final usuarios = await _getUsuarios();
    final index = usuarios.indexWhere((u) => u.id == usuarioId);
    if (index != -1) {
      usuarios[index].rendaMensal = novaRenda;
      await _saveUsuarios(usuarios);
    }
  }

  // ==================== TRANSAÇÕES ====================
  Future<int> inserirTransacao(Transacao transacao) async {
    final transacoes = await _getTransacoes();
    final novoId = transacoes.isEmpty
        ? 1
        : (transacoes.map((t) => t.id ?? 0).reduce((a, b) => a > b ? a : b) +
            1);
    final nova = Transacao(
      id: novoId,
      titulo: transacao.titulo,
      valor: transacao.valor,
      data: transacao.data,
      tipo: transacao.tipo,
      categoria: transacao.categoria,
      usuarioId: transacao.usuarioId,
    );
    transacoes.add(nova);
    await _saveTransacoes(transacoes);
    return novoId;
  }

  Future<List<Transacao>> obterTransacoesPorUsuario(int usuarioId) async {
    final todas = await _getTransacoes();
    final filtradas = todas.where((t) => t.usuarioId == usuarioId).toList();
    filtradas.sort((a, b) => b.data.compareTo(a.data)); // mais recente primeiro
    return filtradas;
  }

  Future<List<Transacao>> obterTransacoesPorTipo(
      String tipo, int usuarioId) async {
    final todas = await obterTransacoesPorUsuario(usuarioId);
    return todas.where((t) => t.tipo == tipo).toList();
  }

  Future<double> obterTotalPorTipoEUsuario(String tipo, int usuarioId) async {
    final transacoes = await obterTransacoesPorUsuario(usuarioId);
    double total = 0.0;
    for (var t in transacoes) {
      if (t.tipo == tipo) {
        total += t.valor;
      }
    }
    return total;
  }

  // ==================== MÉTODOS PRIVADOS ====================
  Future<List<Usuario>> _getUsuarios() async {
    final prefs = await _sharedPrefs;
    final String? json = prefs.getString('usuarios');
    if (json == null) return [];
    final List<dynamic> list = jsonDecode(json);
    return list.map((item) => Usuario.fromMap(item)).toList();
  }

  Future<void> _saveUsuarios(List<Usuario> usuarios) async {
    final prefs = await _sharedPrefs;
    final List<Map<String, dynamic>> maps =
        usuarios.map((u) => u.toMap()).toList();
    await prefs.setString('usuarios', jsonEncode(maps));
  }

  Future<List<Transacao>> _getTransacoes() async {
    final prefs = await _sharedPrefs;
    final String? json = prefs.getString('transacoes');
    if (json == null) return [];
    final List<dynamic> list = jsonDecode(json);
    return list.map((item) => Transacao.fromMap(item)).toList();
  }

  Future<void> _saveTransacoes(List<Transacao> transacoes) async {
    final prefs = await _sharedPrefs;
    final List<Map<String, dynamic>> maps =
        transacoes.map((t) => t.toMap()).toList();
    await prefs.setString('transacoes', jsonEncode(maps));
  }
}
