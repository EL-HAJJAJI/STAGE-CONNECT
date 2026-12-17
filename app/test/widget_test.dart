import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:app/main.dart';
import 'package:app/providers/app_state.dart';

void main() {
  testWidgets('StageConnect starts on the home screen', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AppState(), child: const MyApp()),
    );

    expect(find.text('StageConnect'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Opportunités récentes'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Opportunités récentes'), findsOneWidget);
  });

  testWidgets('Navigation displays the offers screen', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AppState(), child: const MyApp()),
    );

    await tester.tap(find.text('Explorer'));
    await tester.pumpAndSettle();

    expect(find.text('Intitulé, entreprise ou lieu...'), findsOneWidget);
  });

  testWidgets('filters apply and company profiles open from offer details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AppState(), child: const MyApp()),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Explorer'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Filtres'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.widgetWithText(FilterChip, 'Mobile'));
    await tester.tap(find.text('Afficher les offres'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('1 opportunité'), findsOneWidget);
    expect(find.text('Développeur mobile Flutter'), findsOneWidget);

    await tester.tap(find.text('Développeur mobile Flutter').first);
    await tester.pumpAndSettle();

    expect(find.text('Détail de l’offre'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('TechAtlas').first);
    await tester.pumpAndSettle();
    expect(find.text('Profil entreprise'), findsOneWidget);
    expect(find.text('Entreprise fictive de démonstration'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('application can be submitted and advanced through interview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AppState(), child: const MyApp()),
    );
    await tester.tap(find.text('Explorer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Développeur mobile Flutter').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Postuler à cette offre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer la candidature'));
    await tester.pumpAndSettle();

    expect(find.text('Candidature créée'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Candidatures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Développeur mobile Flutter').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Passer à l’entretien'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Passer à l’entretien'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Entretien'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('main navigation and settings fit a compact screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AppState(), child: const MyApp()),
    );
    expect(tester.takeException(), isNull);

    for (final section in ['Explorer', 'Candidatures', 'Favoris', 'Accueil']) {
      await tester.tap(find.text(section));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Screen: $section');
    }

    await tester.tap(find.text('H'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Profile screen');
    expect(find.text('Mon profil'), findsOneWidget);
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    expect(find.text('Rappels d’échéances'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Settings screen');
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes statistiques'));
    await tester.pumpAndSettle();
    expect(find.text('Analyses'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Analytics screen');
  });
}
