import 'package:flutter_test/flutter_test.dart';
import 'package:finfold_admin/admin_app.dart';

void main() {
  testWidgets('Finfold admin app builds', (tester) async {
    await tester.pumpWidget(const FinfoldAdminApp());
    expect(find.text('Finfold'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
