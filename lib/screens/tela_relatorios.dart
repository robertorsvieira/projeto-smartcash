// lib/screens/tela_relatorios.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/database_helper.dart';
import '../models/transacao.dart';

class TelaRelatorios extends StatefulWidget {
  final int usuarioId;
  const TelaRelatorios({super.key, required this.usuarioId});

  @override
  State<TelaRelatorios> createState() => _TelaRelatoriosState();
}

class _TelaRelatoriosState extends State<TelaRelatorios> {
  List<Transacao> _transacoes = [];
  Map<String, double> _despesasPorCategoria = {};
  Map<String, double> _receitasPorCategoria = {};
  double _totalDespesas = 0;
  double _totalReceitas = 0;

  int _anoSelecionado = DateTime.now().year;
  int _mesSelecionado = DateTime.now().month;
  List<int> _anosDisponiveis = [];

  @override
  void initState() {
    super.initState();
    _carregarAnos();
    _carregarDados();
  }

  Future<void> _carregarAnos() async {
    final todas = await DatabaseHelper.instancia
        .obterTransacoesPorUsuario(widget.usuarioId);
    final anos = todas.map((t) => t.data.year).toSet().toList();
    anos.sort();
    setState(() {
      _anosDisponiveis = anos.isEmpty ? [DateTime.now().year] : anos;
      if (!_anosDisponiveis.contains(_anoSelecionado)) {
        _anoSelecionado = _anosDisponiveis.last;
      }
    });
  }

  Future<void> _carregarDados() async {
    final todas = await DatabaseHelper.instancia
        .obterTransacoesPorUsuario(widget.usuarioId);
    final filtradas = todas.where((t) {
      return t.data.year == _anoSelecionado && t.data.month == _mesSelecionado;
    }).toList();

    Map<String, double> despesas = {};
    Map<String, double> receitas = {};
    double totalDesp = 0;
    double totalRec = 0;

    for (var t in filtradas) {
      if (t.tipo == 'despesa') {
        despesas[t.categoria] = (despesas[t.categoria] ?? 0) + t.valor;
        totalDesp += t.valor;
      } else {
        receitas[t.categoria] = (receitas[t.categoria] ?? 0) + t.valor;
        totalRec += t.valor;
      }
    }

    setState(() {
      _despesasPorCategoria = despesas;
      _receitasPorCategoria = receitas;
      _totalDespesas = totalDesp;
      _totalReceitas = totalRec;
      _transacoes = filtradas;
    });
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
          title: const Text('Relatórios'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _carregarDados(),
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: isDarkMode ? Colors.grey[850] : Colors.green[50],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _mesSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Mês',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(12, (i) {
                        return DropdownMenuItem(
                          value: i + 1,
                          child: Text(_nomeMes(i + 1)),
                        );
                      }),
                      onChanged: (novoMes) {
                        if (novoMes != null) {
                          setState(() => _mesSelecionado = novoMes);
                          _carregarDados();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _anoSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Ano',
                        border: OutlineInputBorder(),
                      ),
                      items: _anosDisponiveis.map((ano) {
                        return DropdownMenuItem(
                          value: ano,
                          child: Text(ano.toString()),
                        );
                      }).toList(),
                      onChanged: (novoAno) {
                        if (novoAno != null) {
                          setState(() => _anoSelecionado = novoAno);
                          _carregarDados();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _cardResumo('Receitas', _totalReceitas, Colors.green,
                            isDarkMode),
                        const SizedBox(width: 16),
                        _cardResumo(
                            'Despesas', _totalDespesas, Colors.red, isDarkMode),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Comparativo por Categoria',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    _construirGraficoBarras(isDarkMode),
                    const SizedBox(height: 24),
                    const Text(
                      'Distribuição das Despesas',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    if (_despesasPorCategoria.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text('Nenhuma despesa no período'),
                        ),
                      )
                    else
                      SizedBox(
                        height: 250,
                        child: PieChart(
                          PieChartData(
                            sections: _construirSectoresPizza(),
                            centerSpaceRadius: 40,
                            sectionsSpace: 2,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    const Text(
                      'Movimentações do Período',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (_transacoes.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text('Nenhuma transação'),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _transacoes.length,
                        itemBuilder: (ctx, idx) {
                          final t = _transacoes[idx];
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
                                  '${t.categoria} • ${t.data.day}/${t.data.month}/${t.data.year}'),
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
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.pop(context),
          backgroundColor: Colors.green,
          child: const Icon(Icons.home, color: Colors.white),
          tooltip: 'Voltar ao início',
        ),
      ),
    );
  }

  Widget _cardResumo(
      String titulo, double valor, MaterialColor cor, bool isDarkMode) {
    return Expanded(
      child: Card(
        color: isDarkMode ? Colors.grey[800] : cor[50],
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(titulo,
                  style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 8),
              Text(
                'R\$ ${valor.toStringAsFixed(2)}',
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold, color: cor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirGraficoBarras(bool isDarkMode) {
    Set<String> todasCategorias = {
      ..._despesasPorCategoria.keys,
      ..._receitasPorCategoria.keys,
    };
    if (todasCategorias.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Sem dados para exibir'),
        ),
      );
    }

    List<String> categorias = todasCategorias.toList();
    double maxValor = 0;
    for (var cat in categorias) {
      double desp = _despesasPorCategoria[cat] ?? 0;
      double rec = _receitasPorCategoria[cat] ?? 0;
      if (desp > maxValor) maxValor = desp;
      if (rec > maxValor) maxValor = rec;
    }
    if (maxValor == 0) maxValor = 100;

    return SizedBox(
      height: 300,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxValor * 1.1,
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                interval: 50,
                getTitlesWidget: (value, meta) {
                  int intValue = value.toInt();
                  if (intValue % 50 == 0 && intValue <= maxValor) {
                    return Text('R\$$intValue');
                  }
                  return const Text('');
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 80,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < categorias.length) {
                    return Transform.rotate(
                      angle: -0.4,
                      child: Text(
                        categorias[index],
                        style: const TextStyle(fontSize: 10),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(categorias.length, (i) {
            double receita = _receitasPorCategoria[categorias[i]] ?? 0;
            double despesa = _despesasPorCategoria[categorias[i]] ?? 0;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: receita,
                  color: Colors.green,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: despesa,
                  color: Colors.red,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
              barsSpace: 4,
            );
          }),
        ),
      ),
    );
  }

  List<PieChartSectionData> _construirSectoresPizza() {
    final List<Color> cores = [
      Colors.green.shade400,
      Colors.red.shade400,
      Colors.blue.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
      Colors.amber.shade400,
      Colors.pink.shade400,
    ];
    List<MapEntry<String, double>> entradas =
        _despesasPorCategoria.entries.toList();
    if (entradas.isEmpty) return [];

    return entradas.asMap().entries.map((e) {
      int idx = e.key;
      var entry = e.value;
      return PieChartSectionData(
        value: entry.value,
        title: '${entry.key}\nR\$${entry.value.toStringAsFixed(0)}',
        radius: 100,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        color: cores[idx % cores.length],
      );
    }).toList();
  }

  String _nomeMes(int mes) {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro'
    ];
    return meses[mes - 1];
  }
}
