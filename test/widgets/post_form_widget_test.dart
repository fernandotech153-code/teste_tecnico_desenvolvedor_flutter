import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teste_tecnico_desenvolvedor_flutter/models/post_model.dart';
import 'package:teste_tecnico_desenvolvedor_flutter/widgets/post_form_widget.dart';

void main() {
  group('PostFormWidget Tests', () {
    testWidgets('Deve preencher o formulário e disparar onSave', (WidgetTester tester) async {
      Post? capturedPost;

      // Renderiza o widget dentro de um MaterialApp
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: PostFormWidget(
            onSave: (post) {
              capturedPost = post;
            },
          ),
        ),
      ));

      // 1. Localiza os campos de texto
      final titleField = find.byType(TextFormField).at(0);
      final bodyField = find.byType(TextFormField).at(1);
      final submitButton = find.byType(ElevatedButton);

      // 2. Simula a digitação do usuário
      await tester.enterText(titleField, 'Título do Teste');
      await tester.enterText(bodyField, 'Corpo do Teste');
      
      // Fecha o teclado (importante para evitar erros de foco)
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(); 

      // 3. Simula o clique no botão
      await tester.tap(submitButton);
      await tester.pump(); // Aguarda a reconstrução do frame

      // 4. Verificações (Asserts)
      expect(capturedPost, isNotNull);
      expect(capturedPost!.title, 'Título do Teste');
      expect(capturedPost!.body, 'Corpo do Teste');
    });

    testWidgets('Não deve chamar onSave se os campos estiverem vazios', (WidgetTester tester) async {
      bool called = false;

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: PostFormWidget(onSave: (_) => called = true),
        ),
      ));

      // Tenta clicar sem digitar nada
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(called, isFalse);
    });
  });
}
