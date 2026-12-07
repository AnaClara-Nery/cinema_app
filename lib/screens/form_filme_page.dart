import 'package:flutter/material.dart';
import '../models/filme.dart';
import '../services/filme_service.dart';

class FormFilmePage extends StatefulWidget {
  final Filme? filme; // null = cadastro, preenchido = edição
  const FormFilmePage({super.key, this.filme});

  @override
  State<FormFilmePage> createState() => _FormFilmePageState();
}

class _FormFilmePageState extends State<FormFilmePage> {
  final _formKey = GlobalKey<FormState>();
  final _service = FilmeService();
  late final TextEditingController _titulo;
  late final TextEditingController _genero;
  late final TextEditingController _duracao;
  bool _salvando = false;

  bool get _editando => widget.filme != null;

  @override
  void initState() {
    super.initState();
    _titulo = TextEditingController(text: widget.filme?.titulo ?? '');
    _genero = TextEditingController(text: widget.filme?.genero ?? '');
    _duracao = TextEditingController(text: widget.filme?.duracao.toString() ?? '');
  }

  @override
  void dispose() {
    _titulo.dispose();
    _genero.dispose();
    _duracao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);

    final filme = Filme(
      id: widget.filme?.id,
      titulo: _titulo.text.trim(),
      genero: _genero.text.trim(),
      duracao: int.parse(_duracao.text.trim()),
    );

    try {
      _editando ? await _service.atualizar(filme) : await _service.cadastrar(filme);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editando ? 'Filme atualizado.' : 'Filme cadastrado.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  String? _obrigatorio(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar filme' : 'Novo filme')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder()),
              validator: _obrigatorio,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _genero,
              decoration: const InputDecoration(labelText: 'Gênero', border: OutlineInputBorder()),
              validator: _obrigatorio,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _duracao,
              decoration:
                  const InputDecoration(labelText: 'Duração (min)', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (_obrigatorio(v) != null) return 'Campo obrigatório';
                final n = int.tryParse(v!.trim());
                if (n == null || n <= 0) return 'Informe um número inteiro positivo';
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox(
                      width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(_editando ? 'Salvar alterações' : 'Cadastrar'),
            ),
          ]),
        ),
      ),
    );
  }
}
