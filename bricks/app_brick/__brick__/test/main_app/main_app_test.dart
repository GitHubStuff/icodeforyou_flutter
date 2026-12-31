// programs/{{name.snakeCase()}}/test/main_app/main_app_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/main_app/main_app.dart' show MainApp;
import 'package:{{name.snakeCase()}}/startup/startup_durations.dart' show StartupDurations;
import 'package:{{name.snakeCase()}}/startup/startup_task.dart' show StartupTask;

void main() {
  testWidgets('goes from splash to spinner to the app', (tester) async {
    const durations = StartupDurations();
    final task = StartupTask(
      name: 'slow',
      run: () => Future.delayed(durations.splash + const Duration(seconds: 1)),
    );
    await tester.pumpWidget(MainApp(tasks: [task]));
    expect(find.byType(FlutterLogo), findsOneWidget);

    await tester.pump(durations.splash);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Hello World!'), findsOneWidget);
  });
}
