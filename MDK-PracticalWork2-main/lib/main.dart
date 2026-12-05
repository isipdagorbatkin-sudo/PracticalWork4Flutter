import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Заметки')),
        body: const NotesWidget(),
      ),
    );
  }
}

class Note {
  Note(this.text);

  String text;
  bool important = false;
}

class NotesWidget extends StatefulWidget {
  const NotesWidget({super.key});

  @override
  State<NotesWidget> createState() => _NotesWidgetState();
}

class _NotesWidgetState extends State<NotesWidget> {
  final TextEditingController _controller = TextEditingController();
  final List<Note> _notes = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addNote() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Введите текст заметки')));
      return;
    }

    setState(() {
      _notes.add(Note(text));
      _controller.clear();
    });
  }

  void _viewNote(Note note) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Заметка'),
        content: SelectableText(note.text),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  Future<void> _editNote(Note note) async {
    final formKey = GlobalKey<FormState>();
    var text = note.text;
    final newText = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактирование'),
        scrollable: true,
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: note.text,
            minLines: 2,
            maxLines: 6,
            decoration: const InputDecoration(labelText: 'Текст заметки'),
            onChanged: (value) => text = value,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Заметка не может быть пустой';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, text.trim());
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (newText != null && mounted) {
      setState(() => note.text = newText);
    }
  }

  Widget _noteCard(Note note) {
    return Dismissible(
      key: ObjectKey(note),
      direction: note.important
          ? DismissDirection.horizontal
          : DismissDirection.endToStart,
      background: Container(
        color: Colors.amber.shade100,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.star_outline),
      ),
      secondaryBackground: Container(
        color: Colors.red.shade100,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          setState(() => note.important = false);
          return false;
        }
        return true;
      },
      onDismissed: (_) => setState(() => _notes.remove(note)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _viewNote(note),
        onDoubleTap: () => setState(() => note.important = true),
        onLongPress: () => _editNote(note),
        child: Card(
          color: note.important ? Colors.amber.shade100 : null,
          child: ListTile(
            title: Text(
              note.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: note.important ? const Icon(Icons.star) : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Введите текст заметки',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        ElevatedButton(onPressed: _addNote, child: const Text('Сохранить')),
        Expanded(
          child: ListView.builder(
            itemCount: _notes.length,
            itemBuilder: (context, index) => _noteCard(_notes[index]),
          ),
        ),
      ],
    );
  }
}
