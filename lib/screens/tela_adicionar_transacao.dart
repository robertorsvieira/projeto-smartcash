// lib/screens/tela_adicionar_transacao.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/database_helper.dart';
import '../models/transacao.dart';

class TelaAdicionarTransacao extends StatefulWidget {
  final int usuarioId;
  const TelaAdicionarTransacao({super.key, required this.usuarioId});

  @override
  State<TelaAdicionarTransacao> createState() => _TelaAdicionarTransacaoState();
}

class _TelaAdicionarTransacaoState extends State<TelaAdicionarTransacao> {
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _valorController = TextEditingController();
  DateTime _dataSelecionada = DateTime.now();
  String _tipoSelecionado = 'despesa'; // 'receita' ou 'despesa'
  String _categoriaSelecionada = 'Alimentação';

  final List<String> _categoriasDespesa = [
    'Alimentação',
    'Transporte',
    'Moradia',
    'Lazer',
    'Saúde',
    'Educação',
    'Compras',
    'Outros'
  ];
  final List<String> _categoriasReceita = [
    'Salário',
    'Freelance',
    'Investimentos',
    'Presente',
    'Reembolso',
    'Outros'
  ];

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
          title: const Text('Nova Transação'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tipo (receita/despesa) - segmentado
                const Text('Tipo',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'despesa',
                      label: Text('Despesa'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                    ButtonSegment(
                      value: 'receita',
                      label: Text('Receita'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                  ],
                  selected: {_tipoSelecionado},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() {
                      _tipoSelecionado = newSelection.first;
                      if (_tipoSelecionado == 'despesa') {
                        _categoriaSelecionada = _categoriasDespesa.first;
                      } else {
                        _categoriaSelecionada = _categoriasReceita.first;
                      }
                    });
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected))
                        return Colors.green;
                      return isDarkMode ? Colors.grey[700] : Colors.grey[200];
                    }),
                    foregroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected))
                        return Colors.white;
                      return isDarkMode ? Colors.white70 : Colors.black87;
                    }),
                  ),
                ),
                const SizedBox(height: 20),

                // Título
                TextField(
                  controller: _tituloController,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 16),

                // Valor
                TextField(
                  controller: _valorController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Valor (R\$)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
                const SizedBox(height: 16),

                // Data
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Data'),
                  subtitle: Text(
                      '${_dataSelecionada.day}/${_dataSelecionada.month}/${_dataSelecionada.year}'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _dataSelecionada,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => _dataSelecionada = picked);
                    }
                  },
                ),
                const SizedBox(height: 8),

                // Categoria
                const Text('Categoria',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _categoriaSelecionada,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: (_tipoSelecionado == 'despesa'
                          ? _categoriasDespesa
                          : _categoriasReceita)
                      .map((cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null)
                      setState(() => _categoriaSelecionada = value);
                  },
                ),
                const SizedBox(height: 32),

                // Botão salvar
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _salvarTransacao,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Salvar', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _salvarTransacao() async {
    // Validações
    if (_tituloController.text.trim().isEmpty) {
      _mostrarErro('Preencha o título');
      return;
    }
    final valorTexto = _valorController.text.trim().replaceAll(',', '.');
    final valor = double.tryParse(valorTexto);
    if (valor == null || valor <= 0) {
      _mostrarErro('Valor inválido. Use um número positivo (ex: 10,50)');
      return;
    }

    final transacao = Transacao(
      titulo: _tituloController.text.trim(),
      valor: valor,
      data: _dataSelecionada,
      tipo: _tipoSelecionado,
      categoria: _categoriaSelecionada,
      usuarioId: widget.usuarioId,
    );

    try {
      await DatabaseHelper.instancia.inserirTransacao(transacao);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Transação salva com sucesso!'),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context); // volta para a tela anterior
      }
    } catch (e) {
      _mostrarErro('Erro ao salvar: $e');
    }
  }

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }
}
