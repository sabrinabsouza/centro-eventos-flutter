import 'package:flutter/material.dart';
import 'models/evento.dart';
import 'services/evento_service.dart';

void main() {
runApp(const CentroEventosApp());
}

class CentroEventosApp extends StatelessWidget {
const CentroEventosApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
  title: 'Centro de Eventos',
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
    useMaterial3: true,
  ),
  home: const EventosPage(),
);
}
}

class EventosPage extends StatefulWidget {
const EventosPage({super.key});

@override
State<EventosPage> createState() => _EventosPageState();
}

class _EventosPageState extends State<EventosPage> {
final EventoService _service = EventoService();

List<Evento> _eventos = [];
bool _carregando = true;
String? _erro;

@override
void initState() {
super.initState();
_carregarEventos();
}

Future<void> _carregarEventos() async {
setState(() {
  _carregando = true;
  _erro = null;
});

try {
  final lista = await _service.listarEventos();
  setState(() {
    _eventos = lista;
    _carregando = false;
  });
} catch (e) {
  setState(() {
    _erro = 'Erro ao buscar eventos: $e';
    _carregando = false;
  });
}
}

void _mostrarMensagem(String mensagem, {bool erro = false}) {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(mensagem),
    backgroundColor: erro ? Colors.red.shade700 : Colors.green.shade700,
  ),
);
}

Future<void> _abrirFormulario({Evento? eventoExistente}) async {
final formKey = GlobalKey<FormState>();
final nomeController = TextEditingController(text: eventoExistente?.nome ?? '');
final localController = TextEditingController(text: eventoExistente?.local ?? '');
final capacidadeController = TextEditingController(
  text: eventoExistente != null ? eventoExistente.capacidade.toString() : '',
);

final salvou = await showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (dialogContext) {
    bool enviando = false;

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(eventoExistente == null ? 'Novo Evento' : 'Editar Evento'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nomeController,
                    decoration: const InputDecoration(
                      labelText: 'Nome do Evento',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o nome do evento';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: localController,
                    decoration: const InputDecoration(
                      labelText: 'Local',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o local';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: capacidadeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Capacidade (int)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final numero = int.tryParse((value ?? '').trim());
                      if (numero == null || numero <= 0) {
                        return 'Informe um numero inteiro maior que zero';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: enviando ? null : () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: enviando
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;

                      setDialogState(() => enviando = true);

                      final nome = nomeController.text.trim();
                      final local = localController.text.trim();
                      final capacidade = int.parse(capacidadeController.text.trim());

                      try {
                        if (eventoExistente == null) {
                          await _service.criarEvento(
                            nome: nome,
                            local: local,
                            capacidade: capacidade,
                          );
                        } else {
                          await _service.atualizarEvento(
                            id: eventoExistente.id,
                            nome: nome,
                            local: local,
                            capacidade: capacidade,
                          );
                        }

                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (e) {
                        setDialogState(() => enviando = false);
                        _mostrarMensagem('Falha ao salvar: $e', erro: true);
                      }
                    },
              child: Text(enviando ? 'Salvando...' : 'Salvar'),
            ),
          ],
        );
      },
    );
  },
);

nomeController.dispose();
localController.dispose();
capacidadeController.dispose();

if (salvou == true) {
  _mostrarMensagem(
    eventoExistente == null
        ? 'Evento cadastrado com sucesso!'
        : 'Evento atualizado com sucesso!',
  );
  await _carregarEventos();
}
}

Future<void> _confirmarExclusao(Evento evento) async {
final confirmar = await showDialog<bool>(
  context: context,
  builder: (dialogContext) {
    return AlertDialog(
      title: const Text('Confirmar exclusao'),
      content: Text(
        'Deseja realmente excluir o evento "${evento.nome}" em "${evento.local}"?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Excluir'),
        ),
      ],
    );
  },
);

if (confirmar == true) {
  try {
    await _service.excluirEvento(evento.id);
    _mostrarMensagem('Evento excluido com sucesso!');
    await _carregarEventos();
  } catch (e) {
    _mostrarMensagem('Erro ao excluir evento: $e', erro: true);
  }
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
  appBar: AppBar(
    title: const Text('Centro de Eventos'),
    actions: [
      IconButton(
        onPressed: _carregarEventos,
        icon: const Icon(Icons.refresh),
        tooltip: 'Atualizar lista',
      ),
    ],
  ),
  floatingActionButton: FloatingActionButton.extended(
    onPressed: () => _abrirFormulario(),
    icon: const Icon(Icons.add),
    label: const Text('Cadastrar'),
  ),
  body: _buildCorpo(),
);
}

Widget _buildCorpo() {
if (_carregando) {
  return const Center(child: CircularProgressIndicator());
}

if (_erro != null) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _erro!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _carregarEventos,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    ),
  );
}

if (_eventos.isEmpty) {
  return const Center(
    child: Text('Nenhum evento cadastrado ate o momento.'),
  );
}

return RefreshIndicator(
  onRefresh: _carregarEventos,
  child: ListView.builder(
    padding: const EdgeInsets.only(bottom: 88, top: 8),
    itemCount: _eventos.length,
    itemBuilder: (context, index) {
      final evento = _eventos[index];
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: ListTile(
          title: Text(
            evento.nome,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            'Local: ${evento.local}\nCapacidade: ${evento.capacidade}',
          ),
          isThreeLine: true,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Editar',
                onPressed: () => _abrirFormulario(eventoExistente: evento),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                tooltip: 'Excluir',
                onPressed: () => _confirmarExclusao(evento),
              ),
            ],
          ),
        ),
      );
    },
  ),
);
}
}
