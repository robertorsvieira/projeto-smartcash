// lib/screens/tela_inicial.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/database_helper.dart';
import '../models/transacao.dart';
import '../models/usuario.dart';
import 'tela_adicionar_transacao.dart';
import 'tela_relatorios.dart';
import 'tela_renda_mensal.dart';
import 'tela_login.dart';

class TelaInicial extends StatefulWidget {
  final int usuarioId;
  const TelaInicial({super.key, required this.usuarioId});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  late Future<Usuario?> _usuarioFuture;
  late Future<List<Transacao>> _transacoesFuture;
  late Future<double> _totalReceitasFuture;
  late Future<double> _totalDespesasFuture;

  @override
  void initState() {
    super.initState();
    _recarregarDados();
  }

  void _recarregarDados() {
    setState(() {
      _usuarioFuture =
          DatabaseHelper.instancia.obterUsuarioPorId(widget.usuarioId);
      _transacoesFuture =
          DatabaseHelper.instancia.obterTransacoesPorUsuario(widget.usuarioId);
      _totalReceitasFuture = DatabaseHelper.instancia
          .obterTotalPorTipoEUsuario('receita', widget.usuarioId);
      _totalDespesasFuture = DatabaseHelper.instancia
          .obterTotalPorTipoEUsuario('despesa', widget.usuarioId);
    });
  }

  void _confirmarLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text('Tem certeza que deseja sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => TelaLogin()),
                (route) => false,
              );
            },
            child: const Text('Sair'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<ThemeProvider>().isDarkMode;

    return Container(
      decoration: isDarkMode
          ? null
          : BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.green.shade50, Colors.white],
              ),
            ),
      child: Scaffold(
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.transparent,
        appBar: AppBar(
          title: const Text('SmartCash', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.green,
          centerTitle: false,
          elevation: 0,
          actions: [
            // Botão Logout
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () => _confirmarLogout(context),
              tooltip: 'Sair',
            ),
            // Botão Alternar Tema
            IconButton(
              icon: Icon(
                isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: Colors.white,
              ),
              onPressed: () {
                context.read<ThemeProvider>().toggleTheme();
              },
              tooltip: 'Alternar Tema',
            ),
            // Botão Renda Mensal
            IconButton(
              icon: const Icon(Icons.attach_money, color: Colors.white),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TelaRendaMensal(usuarioId: widget.usuarioId),
                  ),
                );
                _recarregarDados();
              },
              tooltip: 'Definir renda mensal',
            ),
            // Botão Relatórios
            IconButton(
              icon: const Icon(Icons.bar_chart, color: Colors.white),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TelaRelatorios(usuarioId: widget.usuarioId),
                  ),
                );
                _recarregarDados();
              },
              tooltip: 'Relatórios',
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async => _recarregarDados(),
          child: FutureBuilder(
            future: Future.wait([
              _usuarioFuture,
              _transacoesFuture,
              _totalReceitasFuture,
              _totalDespesasFuture,
            ]),
            builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text('Erro ao carregar dados: ${snapshot.error}'),
                );
              }
              final usuario = snapshot.data![0] as Usuario?;
              final transacoes = snapshot.data![1] as List<Transacao>;
              final totalReceitas = snapshot.data![2] as double;
              final totalDespesas = snapshot.data![3] as double;
              final saldo = totalReceitas - totalDespesas;
              final rendaMensal = usuario?.rendaMensal ?? 0.0;
              final percentualGasto = rendaMensal > 0
                  ? (totalDespesas / rendaMensal).clamp(0.0, 1.0)
                  : 0.0;
              final saldoRestante = rendaMensal - totalDespesas;

              // Agrupa despesas por categoria para o gráfico
              Map<String, double> despesasPorCategoria = {};
              for (var t in transacoes.where((t) => t.tipo == 'despesa')) {
                despesasPorCategoria[t.categoria] =
                    (despesasPorCategoria[t.categoria] ?? 0) + t.valor;
              }

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Card principal
                    Card(
                      color: isDarkMode ? Colors.grey[850] : Colors.green[50],
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Olá, ${usuario?.nome ?? 'Usuário'}',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Acompanhe suas finanças',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text(
                                      'Saldo atual',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      'R\$ ${saldo.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: saldo >= 0
                                            ? (isDarkMode
                                                ? Colors.green[300]
                                                : Colors.green[800])
                                            : (isDarkMode
                                                ? Colors.red[300]
                                                : Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  children: [
                                    const Text(
                                      'Receitas',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    Text(
                                      'R\$ ${totalReceitas.toStringAsFixed(2)}',
                                      style:
                                          const TextStyle(color: Colors.green),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    const Text(
                                      'Despesas',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    Text(
                                      'R\$ ${totalDespesas.toStringAsFixed(2)}',
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (rendaMensal > 0) ...[
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Orçamento mensal',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    'R\$ ${rendaMensal.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: percentualGasto,
                                backgroundColor: Colors.grey[300],
                                color: percentualGasto > 0.9
                                    ? Colors.red
                                    : Colors.green,
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Gasto: ${(percentualGasto * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    'Restante: R\$ ${saldoRestante.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Gráfico de despesas
                    const Text(
                      'Gastos por categoria',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 32),
                    if (despesasPorCategoria.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'Nenhuma despesa registrada',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 220,
                        child: PieChart(
                          PieChartData(
                            sections: _gerarSectionsPizza(despesasPorCategoria),
                            centerSpaceRadius: 40,
                            sectionsSpace: 2,
                          ),
                        ),
                      ),
                    const SizedBox(height: 32),

                    // Últimas transações
                    const Text(
                      'Últimas movimentações',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (transacoes.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'Nenhuma transação ainda',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount:
                            transacoes.length > 5 ? 5 : transacoes.length,
                        itemBuilder: (ctx, idx) {
                          final t = transacoes[idx];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: Icon(
                                t.tipo == 'receita'
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                color: t.tipo == 'receita'
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              title: Text(t.titulo),
                              subtitle: Text(
                                '${t.categoria} • ${t.data.day}/${t.data.month}/${t.data.year}',
                              ),
                              trailing: Text(
                                'R\$ ${t.valor.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: t.tipo == 'receita'
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    TelaAdicionarTransacao(usuarioId: widget.usuarioId),
              ),
            );
            _recarregarDados();
          },
          backgroundColor: Colors.green,
          child: const Icon(Icons.add, color: Colors.white),
          tooltip: 'Adicionar transação',
        ),
      ),
    );
  }

  List<PieChartSectionData> _gerarSectionsPizza(Map<String, double> dados) {
    const cores = [
      Colors.green,
      Colors.red,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.amber,
      Colors.pink,
    ];
    final entradas = dados.entries.toList();
    return entradas.asMap().entries.map((e) {
      return PieChartSectionData(
        value: e.value.value,
        title: '${e.value.key}\nR\$${e.value.value.toStringAsFixed(0)}',
        radius: 100,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        color: cores[e.key % cores.length].shade400,
      );
    }).toList();
  }
}
