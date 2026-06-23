import 'package:flutter/material.dart';
import '../models/endereco.dart';
import '../services/consulta_cep.dart';
import '../utils/cep_formatter.dart';

class Home extends StatefulWidget {
  const Home({super.key, required this.title});

  final String title;

  @override
  State<Home> createState() => _HomePageState();
}

class _HomePageState extends State<Home> {
  String cep = "";
  Endereco? endereco;
  String? erro;
  bool carregando = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: ListView(
          children: [
            tffCep(),
            const SizedBox(height: 16),
            btnConsultarCep(),
            const SizedBox(height: 24),
            resultadoWidget(),
          ],
        ),
      ),
    );
  }

  TextFormField tffCep() {
    return TextFormField(
      inputFormatters: [CepInputFormatter()],
      keyboardType: TextInputType.number,
      onChanged: (value) {
        setState(() {
          cep = value;
        });
      },
      decoration: const InputDecoration(
        labelText: "CEP",
        hintText: "00000-000",
      ),
    );
  }

  ElevatedButton btnConsultarCep() {
    return ElevatedButton(
      onPressed: () async {
        setState(() {
          carregando = true;
          endereco = null;
          erro = null;
        });

        final cepLimpo = cep.replaceAll('-', '');

        if (cepLimpo.length != 8) {
          setState(() {
            erro = "Digite um CEP válido com 8 números";
            carregando = false;
          });
          return;
        }

        try {
          final data = await ConsultaCep.fetchCep(cepLimpo);

          setState(() {
            endereco = data;
          });
        } catch (e) {
          setState(() {
            erro = "CEP inválido";
          });
        } finally {
          setState(() {
            carregando = false;
          });
        }
      },
      child: const Text("Consultar"),
    );
  }

  Widget resultadoWidget() {
    if (carregando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (erro != null) {
      return Text(
        erro!,
        style: const TextStyle(color: Colors.red),
      );
    }

    if (endereco != null) {
      final e = endereco!;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("CEP: ${e.cep}"),
          Text("Logradouro: ${e.logradouro}"),
          Text("Bairro: ${e.bairro}"),
          Text("Cidade: ${e.localidade}"),
          Text("UF: ${e.uf}"),
        ],
      );
    }

    return const SizedBox();
  }
}