import 'package:flutter/material.dart';
import 'package:teste_tecnico_desenvolvedor_flutter/services/local_storage_service.dart';
import '../models/post_model.dart';
import '../services/api_service.dart';
import '../widgets/post_form_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.title});
  final String title;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();
  List<Post> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    // 1. Carrega o que já temos no celular (Cache)
    final cachedPosts = await _localStorage.loadPosts();
    
    setState(() {
      _posts = cachedPosts; // Mostra o cache instantaneamente
      if (cachedPosts.isNotEmpty) _isLoading = false;
    });

    try {
      // 2. Busca os posts da API
      final apiPosts = await _apiService.fetchPosts();
      
      setState(() {
        // LÓGICA DE PLENO: Pegamos os posts da API e adicionamos
        // apenas os posts locais que possuem IDs que NÃO estão na API (novos)
        final apiIds = apiPosts.map((p) => p.id).toSet();
        final localOnly = _posts.where((p) => !apiIds.contains(p.id)).toList();

        // Unimos os locais criados por você com os oficiais da API
        _posts = [...localOnly, ...apiPosts];
        _isLoading = false;
      });

      // 3. Atualiza o cache com a lista mesclada
      await _localStorage.savePosts(_posts);
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSavePost(Post post) async {
    // 1. Pergunta ao usuário se ele confirma
    final confirmed = await _confirmSubmission();
    if (!confirmed) return; // Se não confirmou, encerra a função aqui

    // 2. Mostra o loading de processamento (Requisito de Boas Práticas)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // 3. Envia para a API (Requisito 2) [cite: 18]
      final newPost = await _apiService.createPost(post);
      Navigator.pop(context); // Fecha o loading

      if (newPost != null) {
        // 1. Primeiro atualizamos os dados (Independente da tela estar aberta ou não)
        _posts.insert(0, newPost);
        await _localStorage.savePosts(_posts); 

        // 2. AGORA checamos se a tela ainda existe para mexer na interface
        if (!mounted) return; 
        
        // 3. Se chegou aqui, a tela está aberta. Atualizamos o estado visual.
        setState(() {}); 
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post adicionado com sucesso!')),
        );
      }
    } catch (e) {
      Navigator.pop(context); // Fecha o loading em caso de erro
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao enviar post: $e')));
    }
  }

  Future<bool> _confirmSubmission() async {
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Confirmar Envio'),
                content: const Text(
                  'Deseja realmente adicionar este novo post?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false), // Cancela
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true), // Confirma
                    child: const Text('Confirmar'),
                  ),
                ],
              ),
        ) ??
        false; // Retorna false se o usuário tocar fora do diálogo
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              PostFormWidget(onSave: _handleSavePost),
              const Divider(height: 32, thickness: 2),
              const Text(
                "Listagem de Posts",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child:
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.builder(
                          itemCount: _posts.length,
                          itemBuilder: (context, index) {
                            final item = _posts[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text('${item.id ?? 'N'}'),
                                ),
                                title: Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(item.body),
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),
                                    ),
                                    builder:
                                        (context) => Padding(
                                          padding: const EdgeInsets.all(24.0),
                                          child: Column(
                                            mainAxisSize:
                                                MainAxisSize
                                                    .min, // Ajusta ao tamanho do conteúdo
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                item.body,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                ),
                                              ),
                                              const SizedBox(height: 20),
                                              Center(
                                                child: TextButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        context,
                                                      ),
                                                  child: const Text('Fechar'),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
