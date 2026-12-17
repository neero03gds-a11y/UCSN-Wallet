import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'trial.dart';

// Entry point for the generated CI application only.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SizedBox.shrink());
  const phase = String.fromEnvironment('WS03_PHASE');
  final output = Platform.isIOS
      ? await getApplicationDocumentsDirectory()
      : Directory(Platform.environment['WS03_RESULT_DIR']!);
  final resultFile = File('${output.path}/result.json');
  Directory? profile;
  var code = 1;
  Map<String, dynamic> result;
  try {
    final expected = phase == 'ios' ? 'ios' : 'windows';
    if (Platform.operatingSystem != expected)
      throw StateError('Unexpected operating system');
    final base = await getApplicationSupportDirectory();
    await base.create(recursive: true);
    profile = await base.createTemp('ws03-transfer-');
    final input = phase == 'create'
        ? null
        : jsonDecode(await rootBundle.loadString('assets/incoming.json'))
              as Map<String, dynamic>;
    result = await transferTrial(
      profile: profile,
      phase: phase,
      incoming: input,
    );
    result['platform'] = Platform.operatingSystem;
    code = 0;
  } catch (error) {
    result = {
      'error': error is StateError
          ? error.message
          : error.runtimeType.toString(),
    };
  } finally {
    if (profile != null) await profile.delete(recursive: true);
  }
  final pending = File('${resultFile.path}.tmp');
  await pending.writeAsString(jsonEncode(result), flush: true);
  await pending.rename(resultFile.path);
  if (Platform.isWindows) exit(code);
}
