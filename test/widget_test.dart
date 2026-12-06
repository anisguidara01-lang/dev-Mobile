import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/app/app.dart';
import 'package:masrouf/app/providers.dart';
import 'package:masrouf/features/transactions/data/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences preferences;
  late MasroufDatabase database;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    database = MasroufDatabase(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  testWidgets('starts on the Masrouf dashboard with a local database', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        databaseProvider.overrideWithValue(database),
      ],
      child: const MasroufApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Masrouf'), findsOneWidget);
  });
}
