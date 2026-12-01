
import 'package:flutter_test/flutter_test.dart';
import 'package:archive/main.dart';

void main() {
  testWidgets('ARCHIVE dashboard renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ArchiveApp());

    expect(find.text('ARCHIVE'), findsWidgets);
    expect(find.text('Memories'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Places'), findsOneWidget);
    expect(find.text('Interests'), findsOneWidget);
  });
}
