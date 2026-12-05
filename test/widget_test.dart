import 'package:flutter_test/flutter_test.dart';
import 'package:skill_exchange/main.dart';

void main() {
  testWidgets('Student Skill Exchange app renders title',
          (WidgetTester tester) async {
        await tester.pumpWidget(const SkillExchangeApp());

        expect(find.text('Student Skill Exchange'), findsOneWidget);
      });
}