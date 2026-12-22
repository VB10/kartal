import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';

class MockAssetBundle extends Mock implements AssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final file = File(key);
    final content = await file.readAsString();
    return content;
  }
}
