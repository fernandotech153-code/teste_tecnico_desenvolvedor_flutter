import 'package:flutter/material.dart';
import '../models/post_model.dart';

class PostFormWidget extends StatefulWidget {
  final Function(Post) onSave;

  const PostFormWidget({super.key, required this.onSave});

  @override
  State<PostFormWidget> createState() => _PostFormWidgetState();
}

class _PostFormWidgetState extends State<PostFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final newPost = Post(
        title: _titleController.text,
        body: _bodyController.text,
      );
      widget.onSave(newPost);
      _titleController.clear();
      _bodyController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Título'),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Informe o título';
              if (value.length > 50) return 'Máximo 50 caracteres';
              return null;
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _bodyController,
            decoration: const InputDecoration(labelText: 'Descrição'),
            maxLines: 3,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Informe a descrição';
              return null;
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _submit,
            child: const Text('Adicionar Post'),
          ),
        ],
      ),
    );
  }
}
