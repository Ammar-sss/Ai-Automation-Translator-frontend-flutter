import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('splash fallback logo is included in Flutter assets', () async {
    final image = await rootBundle.load('assets/images/splash_logo.png');

    expect(image.lengthInBytes, greaterThan(0));
  });
}
