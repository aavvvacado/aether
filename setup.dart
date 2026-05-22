import 'dart:io';

Future<void> main() async {
  stdout.writeln('===================================================');
  stdout.writeln('🛠️  Aether Environment Setup');
  stdout.writeln('===================================================');

  // 1. Validate Root Directory
  final File pubspec = File('pubspec.yaml');

  if (!pubspec.existsSync()) {
    stdout.writeln('❌ ERROR: pubspec.yaml not found.');
    stdout.writeln(
      '💡 HEALING ACTION: You must run this script from the root of your Flutter project.',
    );
    exit(1);
  }

  // 2. Inject Required Dependencies
  stdout.writeln('📦 Checking testing & linting dependencies...');

  final String pubspecContent = pubspec.readAsStringSync();
  final List<String> missingDeps = <String>[];

  if (!pubspecContent.contains('fake_cloud_firestore:')) {
    missingDeps.add('fake_cloud_firestore');
  }

  if (!pubspecContent.contains('flutter_lints:')) {
    missingDeps.add('flutter_lints');
  }

  if (missingDeps.isNotEmpty) {
    stdout.writeln(
      '⚙️ Injecting missing dev_dependencies: ${missingDeps.join(', ')}...',
    );

    final ProcessResult result = await Process.run(
      'flutter',
      <String>['pub', 'add', '--dev', ...missingDeps],
      runInShell: true,
    );

    if (result.exitCode != 0) {
      stdout.writeln(
        '❌ ERROR: Failed to add dependencies. Please add them manually.',
      );

      stdout.writeln(result.stderr.toString());
    } else {
      stdout.writeln('✅ Dependencies injected successfully.');
    }
  } else {
    stdout.writeln('✅ All necessary dev_dependencies are present.');
  }

  // 3. Ensure Git is present and healthy
  final Directory hookDir = Directory('.git/hooks');

  if (!hookDir.existsSync()) {
    stdout.writeln('⚠️ No .git directory found. Initializing git...');

    final ProcessResult gitInit = await Process.run('git', <String>['init'], runInShell: true);

    if (gitInit.exitCode != 0) {
      stdout.writeln(
        '❌ ERROR: Git is not installed or accessible. The telemetry hook cannot be installed.',
      );

      stdout.writeln(
        '💡 HEALING ACTION: Install Git, run "git init", and re-run this script.',
      );

      exit(1);
    }

    hookDir.createSync(recursive: true);
  }

  // 4. Generate the robust compiler script
  _generateCompilerScript();

  // 5. Safely Append to pre-commit hook
  final bool isWindows = Platform.isWindows;

  final File hookFile = File('.git/hooks/pre-commit');

  const String hookCommand = 'dart aether_compiler.dart\ngit add AETHER_TELEMETRY.md';

  if (hookFile.existsSync()) {
    final String currentHook = hookFile.readAsStringSync();

    if (!currentHook.contains('aether_compiler.dart')) {
      stdout.writeln('🔗 Appending Aether telemetry to existing pre-commit hook...');

      hookFile.writeAsStringSync(
        '\n# Aether Telemetry\n$hookCommand\n',
        mode: FileMode.append,
      );
    }
  } else {
    stdout.writeln('🔗 Creating new pre-commit hook...');

    hookFile.writeAsStringSync(
      '#!/bin/sh\n# Aether Telemetry\n$hookCommand\n',
    );
  }

  if (!isWindows) {
    await Process.run('chmod', <String>['+x', '.git/hooks/pre-commit'], runInShell: true);
  }

  stdout.writeln('\n✅ SETUP COMPLETE. The Aether "Flight Recorder" is active.');

  stdout.writeln(
    '-> You can now write code normally. Your architectural decisions will be safely logged on commit.',
  );

  stdout.writeln('===================================================');
}

void _generateCompilerScript() {
  const String compilerCode = r'''import 'dart:io';

void main() {
  final Directory dir = Directory('lib');

  if (!dir.existsSync()) {
    return;
  }

  int setStateCount = 0;
  int valueNotifierCount = 0;
  int repaintBoundaryCount = 0;
  int transactionCount = 0;
  int incrementCount = 0;

  final List<String> thoughts = <String>[];

  for (final FileSystemEntity entity in dir.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      try {
        final List<String> lines = entity.readAsLinesSync();

        for (int i = 0; i < lines.length; i++) {
          final String line = lines[i].trim();

          if (line.contains('setState(')) {
            setStateCount++;
          }

          if (line.contains('ValueNotifier')) {
            valueNotifierCount++;
          }

          if (line.contains('RepaintBoundary')) {
            repaintBoundaryCount++;
          }

          if (
            line.contains('runTransaction') ||
            line.contains('Transaction(')
          ) {
            transactionCount++;
          }

          if (line.contains('FieldValue.increment')) {
            incrementCount++;
          }

          if (line.contains('// @AETHER:')) {
            thoughts.add(
              '- **${entity.uri.pathSegments.last}** '
              '(Line ${i + 1}): '
              '${line.substring(line.indexOf("// @AETHER:") + 11).trim()}',
            );
          }
        }
      } on Object catch (_) {
        // Skip broken/encoded files safely
      }
    }
  }

  final File telemetryFile = File('AETHER_TELEMETRY.md');

  final StringBuffer output = StringBuffer();

  output.writeln('# Aether Automated Telemetry Report\n');

  output.writeln(
    '> Auto-generated by the pre-commit "Flight Recorder".\n',
  );

  output.writeln('## 1. Architectural Fingerprint');

  if (transactionCount > 0 || incrementCount > 0) {
    output.writeln(
      '✅ Atomic operations detected '
      '(runTransaction: $transactionCount, '
      'increment: $incrementCount)',
    );
  } else {
    output.writeln('❌ No atomic operations detected.');
  }

  output.writeln('\n### UI Performance');

  output.writeln(
    '- setState: $setStateCount | '
    'ValueNotifier: $valueNotifierCount | '
    'RepaintBoundary: $repaintBoundaryCount',
  );

  if (valueNotifierCount > 0 || repaintBoundaryCount > 0) {
    output.writeln('✅ Targeted repaints detected.');
  } else if (setStateCount > 3) {
    output.writeln(
      '⚠️ High setState usage without localized rebuilds.',
    );
  }

  output.writeln('\n## 2. Developer Thought Log');

  if (thoughts.isNotEmpty) {
    thoughts.forEach(output.writeln);
  } else {
    output.writeln(
      '*No inline // @AETHER: comments found.*',
    );
  }

  try {
    telemetryFile.writeAsStringSync(output.toString());
  } on Object catch (_) {
    // Failsafe
  }
}
''';

  File('aether_compiler.dart').writeAsStringSync(compilerCode);
}

