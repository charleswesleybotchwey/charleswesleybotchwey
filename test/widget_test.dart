import 'package:flutter_test/flutter_test.dart';
import 'package:remedial_progress_monitor/main.dart';

void main() {
  testWidgets('renders remedial tracker shell', (tester) async {
    await tester.pumpWidget(const RemedialTrackerApp());

    expect(find.text('BECE/WASSCE Remedial Tracker'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Students'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
  });
}
