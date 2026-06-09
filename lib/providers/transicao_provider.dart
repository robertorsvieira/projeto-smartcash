import 'package:flutter/material.dart';
import '../models/transacao.dart';
import '../utils/database_helper.dart';

class TransacaoProvider extends ChangeNotifier {
  List<Transacao> _transacoes = [];
  bool _carregando = false;
  int? _usuarioId;

  // Filtros (opcional)
  int _anoFiltro = DateTime.now().year;
  int _mesFiltro = DateTime.now().month;

  // Getters
  List<Transacao> get transacoes => _transacoes;
  bool get carregando => _carregando;

  double get totalReceitas => _transacoes
      .where((t) => t.tipo == 'receita')
      .fold(0.0, (sum, t) => sum + t.valor);

  double get totalDespesas => _transacoes
      .where((t) => t.tipo == 'despesa')
      .fold(0.0, (sum, t) => sum + t.valor);

  double get saldo => totalReceitas - totalDespesas;

  Map<String, double> get despesasPorCategoria {
    final map = <String, double>{};
    for (var t in _transacoes.where((t) => t.tipo == 'despesa')) {
      map[t.categoria] = (map[t.categoria] ?? 0) + t.valor;
    }
    return map;
  }

  List<Transacao> get transacoesFiltradasPorMesAno {
    return _transacoes
        .where((t) => t.data.year == _anoFiltro && t.data.month == _mesFiltro)
        .toList();
  }

  // Métodos
  Future<void> carregar(int usuarioId) async {
    _usuarioId = usuarioId;
    _carregando = true;
    notifyListeners();
    try {
      _transacoes =
          await DatabaseHelper.instancia.obterTransacoesPorUsuario(usuarioId);
    } catch (e) {
      _transacoes = [];
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> adicionar(Transacao transacao) async {
    if (_usuarioId == null) return;
    await DatabaseHelper.instancia.inserirTransacao(transacao);
    await carregar(_usuarioId!); // recarrega após adicionar
  }

  void setFiltro(int ano, int mes) {
    _anoFiltro = ano;
    _mesFiltro = mes;
    notifyListeners();
  }
}
