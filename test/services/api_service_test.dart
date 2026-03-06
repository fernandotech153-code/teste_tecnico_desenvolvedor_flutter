import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:http/http.dart' as http;
import 'package:teste_tecnico_desenvolvedor_flutter/models/post_model.dart';
import 'package:teste_tecnico_desenvolvedor_flutter/services/api_service.dart';

// O MockClient pode ficar aqui ou ser importado da pasta mocks
class MockClient extends Mock implements http.Client {}

void main() {
  late ApiService apiService;
  late MockClient mockClient;

  setUpAll(() {
    registerFallbackValue(Uri());
  });

  setUp(() {
    mockClient = MockClient();
    apiService = ApiService(client: mockClient);
  });

  test('Deve retornar sucesso ao buscar posts', () async {

    const jsonDeSucesso = '[{"id": 1, "title": "Teste", "body": "corpo"}]';
    
    final respostaFake = http.Response(jsonDeSucesso, 200);

    when(() => mockClient.get(any())).thenAnswer((_) async => respostaFake);

    final result = await apiService.fetchPosts();

    expect(result.first.id, equals(1));
    expect(result.first.title, equals('Teste'));
    expect(result.first.body, equals('corpo'));
  });

  test('Deve inserir um novo post com sucesso', () async {
    final novoPost = Post(id: 1, title: 'Novo', body: 'Conteúdo');

    // O Mock responde 201 (Created) para simular que a inserção funcionou
    when(() => mockClient.post(
      any(), 
      body: any(named: 'body'), 
      headers: any(named: 'headers'),
    )).thenAnswer((_) async => http.Response('{"id": 101}', 201));

    final result = await apiService.createPost(novoPost);

    expect(result, isNotNull); // Valida se a inserção "criou" algo
  });
}
