import 'package:calenar/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ru_RU', null);
  });

  testWidgets('Calendar adds and deletes an event', (tester) async {
    await tester.pumpWidget(const CalendarApp());
    await tester.pumpAndSettle();
    expect(find.text('Календарь'), findsOneWidget);
    expect(find.text('Нет мероприятий'), findsOneWidget);

    await tester.tap(find.byTooltip('Добавить мероприятие'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Встреча');
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    expect(find.text('Встреча'), findsOneWidget);

    await tester.tap(find.byTooltip('Удалить мероприятие'));
    await tester.pumpAndSettle();
    expect(find.text('Нет мероприятий'), findsOneWidget);
  });

  testWidgets('Calendar navigates months and returns to today', (tester) async {
    await tester.pumpWidget(const CalendarApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Следующий месяц'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сегодня'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Предыдущий месяц'));
    await tester.pumpAndSettle();
    expect(find.text('Нет мероприятий'), findsOneWidget);
  });
}
