import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final dir = Directory(Platform.environment['DENTAWISE_SHOTS'] ?? 'store-screenshots');
  dir.createSync(recursive: true);
  await integrationDriver(onScreenshot: (name, bytes, [args]) async {
    if (!RegExp(r'^[0-9]{2}-[a-z]+$').hasMatch(name)) return false;
    final file = File('${dir.path}/$name.png');
    await file.writeAsBytes(bytes, flush: true);
    return bytes.length > 1000;
  });
}
