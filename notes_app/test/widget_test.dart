import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/main.dart';

void main() {
  testWidgets('Notes app renders its main screen', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('הפתקים שלי'), findsOneWidget);
  });
}
