// bricks/starting_app/hooks/post_gen.dart

import 'dart:io';

import 'package:mason/mason.dart';

/// Adds the platform folders, then tidies imports for the chosen app name.
Future<void> run(HookContext context) async {
  final name = (context.vars['name'] as String).snakeCase;
  final org = context.vars['org_name'] as String;

  await _run(context, 'flutter', [
    'create',
    '--empty',
    '--project-name=$name',
    '--org=$org',
    '.',
  ]);
  await _run(context, 'dart', ['fix', '--apply']);
  await _run(context, 'dart', ['format', 'lib', 'test']);
}

Future<void> _run(
  HookContext context,
  String command,
  List<String> arguments,
) async {
  final label = '$command ${arguments.first}';
  final progress = context.logger.progress('Running $label');
  final result = await Process.run(command, arguments, runInShell: true);
  if (result.exitCode != 0) {
    progress.fail('$label failed');
    throw ProcessException(
      command,
      arguments,
      '${result.stdout}${result.stderr}',
      result.exitCode,
    );
  }
  progress.complete('Finished $label');
}
