import 'package:flutter/material.dart';
import '../models/filme.dart';
import '../services/filme_service.dart';
import 'form_filme_page.dart';

class ListaFilmesPage extends StatefulWidget {
  const ListaFilmesPage({super.key});

  @override
  State<ListaFilmesPage> createState() => _ListaFilmesPageState();
}

class _ListaFilmesPageState extends State<ListaFilmesPage> {
  final _service = FilmeService();
  List<Filme> _filmes = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final lista = await _service.listar();
      setState(() => _filmes = lista);
    } catch (e) {
      setState(() => _erro = 'Falha ao carregar filmes. Verifique a API.');
      _mensagem('Erro ao carregar: $e');
    } finally {
      setState(() => _carregando = false);
    }
  }

  void _mensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _abrirFormulario([Filme? filme]) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormFilmePage(filme: filme)),
    );
    if (salvou == true) _carregar();
  }

  Future<void> _confirmarExclusao(Filme filme) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir filme'),
        content: Text('Deseja excluir "${filme.titulo}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmar != true) return;

    try {
      await _service.excluir(filme.id!);
      _mensagem('Filme excluído.');
      _carregar();
    } catch (e) {
      _mensagem('Erro ao excluir: $e');
    }
  }

  Widget _corpo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_erro!),
          const SizedBox(height: 12),
          FilledButton(onPressed: _carregar, child: const Text('Tentar novamente')),
        ]),
      );
    }
    if (_filmes.isEmpty) return const Center(child: Text('Nenhum filme cadastrado.'));

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        itemCount: _filmes.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final f = _filmes[i];
          return ListTile(
            leading: const Icon(Icons.movie),
            title: Text(f.titulo),
            subtitle: Text('Gênero: ${f.genero}  •  Duração: ${f.duracao} min'),
            onTap: () => _abrirFormulario(f),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  icon: const Icon(Icons.edit), tooltip: 'Editar', onPressed: () => _abrirFormulario(f)),
              IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: 'Excluir',
                  onPressed: () => _confirmarExclusao(f)),
            ]),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filmes'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _carregar)],
      ),
      body: _corpo(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        tooltip: 'Novo filme',
        child: const Icon(Icons.add),
      ),
    );
  }
}
