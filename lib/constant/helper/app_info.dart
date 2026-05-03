
import 'package:riverpod/legacy.dart';
import 'package:riverpod/riverpod.dart';

final versionProvider = StateProvider<String>((ref) {
  return '0.0.0';
});
