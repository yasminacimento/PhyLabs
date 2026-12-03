// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:phylabs/main.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('login abre como tela inicial e permite acessar o cadastro', (
    tester,
  ) async {
    await tester.pumpWidget(const PhyLabsApp());
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);

    await tester.ensureVisible(find.text('Criar conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();

    expect(find.text('Crie sua conta'), findsOneWidget);
    expect(find.text('Nome completo'), findsOneWidget);
    expect(find.text('Confirmar senha'), findsOneWidget);
  });

  testWidgets('login permite abrir recuperação de senha', (tester) async {
    await tester.pumpWidget(const PhyLabsApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Esqueci minha senha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esqueci minha senha'));
    await tester.pumpAndSettle();

    expect(find.text('Recuperar acesso'), findsOneWidget);
    expect(find.text('Enviar instruções'), findsOneWidget);

    await tester.tap(find.text('Enviar instruções'));
    await tester.pumpAndSettle();
    expect(find.text('Informe seu e-mail.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'aluno@phylabs.com');
    await tester.tap(find.text('Enviar instruções'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'A recuperação ainda não está conectada a um serviço de autenticação.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('acesso de demonstração abre a tela inicial', (tester) async {
    await tester.pumpWidget(const PhyLabsApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'teste');
    await tester.enterText(find.byType(TextFormField).at(1), 'teste');
    await tester.ensureVisible(find.text('Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Teste'), findsOneWidget);
    expect(find.text('Seu progresso'), findsOneWidget);
    expect(find.text('Continuar de onde parou?'), findsOneWidget);
    expect(find.text('Início'), findsOneWidget);
  });

  testWidgets('catálogo lista matérias e abre as aulas do assunto', (
    tester,
  ) async {
    await tester.pumpWidget(const PhyLabsApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'teste');
    await tester.enterText(find.byType(TextFormField).at(1), 'teste');
    await tester.ensureVisible(find.text('Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Matérias'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cinemática'), findsOneWidget);
    expect(find.text('Termologia'), findsOneWidget);

    await tester.ensureVisible(find.text('Óptica'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Óptica'));
    await tester.pumpAndSettle();

    expect(find.text('Aulas disponíveis'), findsOneWidget);
    expect(
      find.text('Aula 1 - Princípios da óptica geométrica'),
      findsOneWidget,
    );
    expect(find.text('Aula 4 - Instrumentos ópticos'), findsOneWidget);
  });

  testWidgets('videoaulas filtram por matéria e registram conclusão', (
    tester,
  ) async {
    await _openHome(tester);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Videoaulas').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Óptica');
    await tester.pumpAndSettle();
    expect(find.text('4 aulas encontradas'), findsOneWidget);
    expect(find.text('Princípios da óptica geométrica'), findsOneWidget);

    await tester.tap(find.text('Princípios da óptica geométrica'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marcar como concluída'));
    await tester.pumpAndSettle();

    expect(find.text(' de 48 aulas concluídas'), findsOneWidget);
  });

  testWidgets('atividades cobrem matérias e explicam as respostas', (
    tester,
  ) async {
    await _openHome(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Atividades'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('12 matérias'), findsOneWidget);
    expect(find.text('24 questões'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Eletrodinâmica');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();

    expect(find.text('Questão 1 de 2'), findsOneWidget);
    expect(find.text('I = V ÷ R'), findsOneWidget);
    await _scrollQuizToBottom(tester);
    await tester.tap(find.text('3 A'));
    await _scrollQuizToBottom(tester);
    await tester.tap(find.text('Conferir resposta'));
    await tester.pumpAndSettle();
    expect(find.text('Correto!'), findsOneWidget);
    expect(find.textContaining('18 V ÷ 6 Ω = 3 A'), findsOneWidget);

    await _scrollQuizToBottom(tester);
    await tester.tap(find.text('Próxima questão'));
    await tester.pumpAndSettle();
    expect(find.text('Questão 2 de 2'), findsOneWidget);
    expect(find.text('Rₑq = R₁ + R₂ (série)'), findsOneWidget);
    await _scrollQuizToBottom(tester);
    await tester.tap(find.text('8 Ω'));
    await _scrollQuizToBottom(tester);
    await tester.tap(find.text('Conferir resposta'));
    await tester.pumpAndSettle();
    await _scrollQuizToBottom(tester);
    await tester.tap(find.text('Ver resultado'));
    await tester.pumpAndSettle();

    expect(find.text('Desafio concluído!'), findsOneWidget);
    expect(find.text('Você acertou 2 de 2 questões (100%).'), findsOneWidget);
  });

  testWidgets('preferências alteram tema, texto e som de atividades', (
    tester,
  ) async {
    await _openHome(tester);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurações').first);
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );

    await tester.ensureVisible(find.text('Grande'));
    await tester.tap(find.text('Grande'));
    await tester.pumpAndSettle();
    expect(
      MediaQuery.textScalerOf(tester.element(find.byType(Scaffold))).scale(10),
      11.5,
    );

    await tester.ensureVisible(find.text('Som ao responder'));
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('settings.darkMode'), isFalse);
    expect(preferences.getString('settings.textSize'), 'large');
    expect(preferences.getBool('settings.quizSounds'), isTrue);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sobre').first);
    await tester.pumpAndSettle();
    expect(find.text('PhyLabs 1.0.0'), findsOneWidget);
  });
}

Future<void> _openHome(WidgetTester tester) async {
  await tester.pumpWidget(const PhyLabsApp());
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), 'teste');
  await tester.enterText(find.byType(TextFormField).at(1), 'teste');
  await tester.ensureVisible(find.text('Entrar'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
}

Future<void> _scrollQuizToBottom(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).last, const Offset(0, -700));
  await tester.pumpAndSettle();
}
