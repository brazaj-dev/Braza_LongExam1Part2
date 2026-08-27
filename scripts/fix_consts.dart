import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  final regex = RegExp(r'const\s+([A-Za-z0-9_<>]+)\s*\([^)]*context\.[a-zA-Z]+[^)]*\)');

  for (final file in files) {
    if (file.path.contains('constants.dart') ||
        file.path.contains('theme_provider.dart') ||
        file.path.contains('main.dart')) {
      continue;
    }

    String content = file.readAsStringSync();
    bool modified = false;

    // We will do a generic replacement for const containing context.
    // However, regex with nested parenthesis is hard.
    // Instead, let's just do a simpler search and replace.
    // We can just find 'const ' followed by some widget names and if the line contains 'context.', remove 'const '.
    // Since Dart formatting usually puts arguments on different lines, a line-by-line approach might not work perfectly.
    // A better regex: find `const ` and check if within that statement there is `context.`. But in dart, the easiest way is to just use a multi-pass regex.

    // Let's just fix the specific occurrences since we know they are things like:
    // const Icon(..., color: context.primary) -> Icon(..., color: context.primary)
    // const TextStyle(color: context.textWhite) -> TextStyle(color: context.textWhite)
    // AlwaysStoppedAnimation<Color>(context.primary) -> AlwaysStoppedAnimation<Color>(context.primary) (wait, it's const AlwaysStoppedAnimation)

    final targets = [
      'const Icon',
      'const TextStyle',
      'const Text',
      'const AlwaysStoppedAnimation',
      'const BorderSide',
      'const CircularProgressIndicator',
      'const EdgeInsets', // might not have context but just in case
    ];

    List<String> lines = content.split('\n');
    for (int i = 0; i < lines.length; i++) {
      if (lines[i].contains('context.') && lines[i].contains('const ')) {
        // Remove 'const ' if it's on the same line as 'context.'
        lines[i] = lines[i].replaceAll('const ', '');
        modified = true;
      } else if (lines[i].contains('context.')) {
        // Sometimes const is on a previous line.
        // E.g.
        // const Text(
        //   'Hello',
        //   style: TextStyle(color: context.primary),
        // )
        // This is too hard to parse via regex safely. We can just run flutter analyze and parse the output!
      }
    }

    if (modified) {
      file.writeAsStringSync(lines.join('\n'));
      print('Updated ${file.path}');
    }
  }
  print('Done!');
}
