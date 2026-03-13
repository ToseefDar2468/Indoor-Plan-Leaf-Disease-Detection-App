import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:indoor_plant_disease_detection_app/app/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('app theme builds successfully', () {
    final theme = buildAppTheme();

    expect(theme.colorScheme.primary.toARGB32(), isNonZero);
    expect(theme.textTheme.headlineSmall, isNotNull);
  });
}
