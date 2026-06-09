// lib/screens/tela_renda_mensal.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/database_helper.dart';

class TelaRendaMensal extends StatefulWidget {
  final int usuarioId;
  const TelaRendaMensal({super.key, required this.usuarioId});

  @override
  State<TelaRendaMensal> createState() => _TelaRendaMensalState();
}

class _TelaRendaMensalState extends State<TelaRendaMensal> {
  final TextEditingController _rendaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _carregarRenda();
  }

  Future<void> _carregarRenda() async {
    final usuario =
        await DatabaseHelper.instancia.obterUsuarioPorId(widget.usuarioId);
    if (usuario != null) {
      _rendaController.text = usuario.rendaMensal.toStringAsFixed(2);
    }
  }

  Future<void> _salvarRenda() async {
    String texto = _rendaController.text.trim().replaceAll(',', '.');
    double? novaRenda = double.tryParse(texto);
    if (novaRenda == null || novaRenda < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Valor inválido. Use um número positivo (ex: 2500,00)'),
            backgroundColor: Colors.red),
      );
      return;
    }
    await DatabaseHelper.instancia
        .atualizarRendaMensal(widget.usuarioId, novaRenda);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Renda mensal atualizada!'),
            backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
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
          title: const Text('Renda Mensal'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Defina sua renda mensal total (salário, freelas, etc.)',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _rendaController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Renda mensal (R\$)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _salvarRenda,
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
    );
  }
}
