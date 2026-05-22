import 'dart:io';

Future<void> main() async {
  stdout.writeln('===================================================');
  stdout.writeln('🛡️  Aether Architecture Linter (Diagnostic Mode) 🛡️');
  stdout.writeln('===================================================');

  final File pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    stdout.writeln('❌ CRITICAL ERROR: Not running in a Flutter project root.');
    stdout.writeln('💡 HEALING: `cd` into your project directory before running this.');
    return;
  }

  final File reportFile = File('ARCHITECTURE_REPORT.md');
  final StringBuffer out = StringBuffer();
  out.writeln('# Aether Diagnostic Report\n');

  // 1. Strict Lints
  stdout.writeln('⏳ Running Diagnostic: Code Quality (flutter analyze)...');
  try {
    final ProcessResult analyze = await Process.run('flutter', <String>['analyze'], runInShell: true);
    if (analyze.exitCode == 0) {
      stdout.writeln('✅ Linter: PASS');
      out.writeln('### 1. Code Quality');
      out.writeln('✅ **PASS:** Zero static analysis warnings.');
    } else {
      stdout.writeln('❌ Linter: FAIL');
      out.writeln('### 1. Code Quality');
      out.writeln('❌ **FAIL:** Static analysis found issues.');
      out.writeln(
          '\n💡 **HEALING ACTION:** Look at the terminal output of `flutter analyze` and resolve the warnings. Did you specify types? Did you await all Futures?');
    }
  } on Object catch (_) {
    stdout.writeln(
        '❌ CRITICAL ERROR: Could not run "flutter analyze". Is Flutter in your PATH?');
    return;
  }

  // 2. Outcome Verification (Tests)
  stdout.writeln('⏳ Running Diagnostic: Concurrency Check (flutter test)...');
  final File testFile = File('test/raid_concurrency_test.dart');

  if (!testFile.existsSync()) {
    stdout.writeln('❌ Tests: FAIL (raid_concurrency_test.dart is missing)');
    out.writeln('\n### 2. Concurrency Outcome');
    out.writeln('❌ **FAIL:** Missing test file.');
    out.writeln(
        '\n💡 **HEALING ACTION:** You must place the provided `raid_concurrency_test.dart` file in the `test/` directory.');
  } else {
    try {
      final ProcessResult testResult = await Process.run(
          'flutter', <String>['test', 'test/raid_concurrency_test.dart'], runInShell: true);
      if (testResult.exitCode == 0) {
        stdout.writeln('✅ Tests: PASS');
        out.writeln('\n### 2. Concurrency Outcome');
        out.writeln(
            '✅ **PASS:** Your architecture survived the Thundering Herd.');
      } else {
        stdout.writeln('❌ Tests: FAIL');
        out.writeln('\n### 2. Concurrency Outcome');
        out.writeln(
            '❌ **FAIL:** The 50-request blast failed to yield exactly 15 slots.');
        out.writeln(
            '\n💡 **HEALING ACTION:** Read your test failure logs. Did your `joinRaid()` method correctly handle the race condition? Are you using locks or transactions?');
      }
    } on Object catch (_) {
      stdout.writeln('❌ CRITICAL ERROR: Could not execute "flutter test".');
    }
  }

  try {
    reportFile.writeAsStringSync(out.toString());
    stdout.writeln('\n===================================================');
    stdout.writeln('📄 Report saved to ARCHITECTURE_REPORT.md');
    stdout.writeln('👀 Read the report for HEALING ACTIONS to fix your architecture.');
    stdout.writeln('===================================================');
  } on Object catch (_) {
    stdout.writeln(
        '❌ Could not write to ARCHITECTURE_REPORT.md. Check file permissions.');
  }
}

