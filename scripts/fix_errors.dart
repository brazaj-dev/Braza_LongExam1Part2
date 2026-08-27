import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  for (final file in files) {
    if (file.path.contains('constants.dart') ||
        file.path.contains('theme_provider.dart') ||
        file.path.contains('main.dart')) {
      continue;
    }

    String content = file.readAsStringSync();
    
    // Replace consts where context is used:
    // const Icon(..., color: context...) -> Icon(..., color: context...)
    // const TextStyle(color: context...) -> TextStyle(color: context...)
    // const AlwaysStoppedAnimation<Color>(context...) -> AlwaysStoppedAnimation<Color>(context...)
    // const InputDecoration(...) -> InputDecoration(...)
    // const OutlineInputBorder(...) -> OutlineInputBorder(...)

    final patterns = [
      'const Icon(',
      'const TextStyle(',
      'const AlwaysStoppedAnimation<Color>(',
      'const InputDecoration(',
      'const OutlineInputBorder(',
      'const TextButton.icon(',
      'const Row(',
      'const CustomFont(',
    ];

    List<String> lines = content.split('\n');
    bool modified = false;

    for (int i = 0; i < lines.length; i++) {
      if (lines[i].contains('context.')) {
        for (var p in patterns) {
          if (lines[i].contains(p)) {
            lines[i] = lines[i].replaceAll(p, p.substring(6)); // strip 'const '
            modified = true;
          }
        }
      }
    }
    
    // Additional manual replacements for multiline constants:
    content = lines.join('\n');
    
    if (content.contains('const AlwaysStoppedAnimation<Color>(context.primary)')) {
      content = content.replaceAll('const AlwaysStoppedAnimation<Color>(context.primary)', 'AlwaysStoppedAnimation<Color>(context.primary)');
      modified = true;
    }
    
    // splash screen
    if (content.contains('const Icon(Icons.pets, size: 72, color: context.primary)')) {
      content = content.replaceAll('const Icon(Icons.pets, size: 72, color: context.primary)', 'Icon(Icons.pets, size: 72, color: context.primary)');
      modified = true;
    }

    if (modified) {
      file.writeAsStringSync(content);
      print('Fixed ${file.path}');
    }
  }
}
