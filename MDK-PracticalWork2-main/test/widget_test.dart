import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_2/main.dart';

void main() {
  testWidgets('Пять жестов на карточке заметки', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField), 'Другая заметка');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    const text = 'Первая строка\nВторая строка\nТретья строка';
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final note = find.text(text);

    await tester.tap(note);
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      text,
    );
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();

    await tester.tap(note);
    await tester.pump(kDoubleTapMinTime);
    await tester.tap(note);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.fling(note, const Offset(380, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsNothing);
    expect(note, findsOneWidget);

    await tester.longPress(note);
    await tester.pumpAndSettle();
    expect(find.text('Редактирование'), findsOneWidget);
    final editField = find.byType(TextFormField);
    expect(tester.widget<TextFormField>(editField).initialValue, text);

    final save = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Сохранить'),
    );
    await tester.enterText(editField, '   ');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Заметка не может быть пустой'), findsOneWidget);

    await tester.enterText(editField, 'Обновлённая заметка');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(note, findsNothing);
    final editedNote = find.text('Обновлённая заметка');
    expect(editedNote, findsOneWidget);

    await tester.fling(editedNote, const Offset(-380, 0), 1200);
    await tester.pumpAndSettle();
    expect(editedNote, findsNothing);
    expect(find.text('Другая заметка'), findsOneWidget);
  });

  testWidgets('Нельзя добавить заметку из пробелов', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(Card), findsNothing);
  });
}
