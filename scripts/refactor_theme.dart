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
    bool modified = false;

    if (content.contains('fbBackground') ||
        content.contains('fbCardBackground') ||
        content.contains('fbTextColorWhite') ||
        content.contains('fbPrimary') ||
        content.contains('fbDarkPrimary')) {
      if (!content.contains('theme_provider.dart')) {
        // Calculate relative path to lib/providers/theme_provider.dart
        final parts = file.path.split(Platform.pathSeparator);
        // parts[0] is 'lib'
        final depth = parts.length - 2;
        String prefix = depth == 0 ? './' : '../' * depth;
        content = "import '${prefix}providers/theme_provider.dart';\n$content";
      }

      content = content.replaceAll('fbBackground', 'context.bg');
      content = content.replaceAll('fbCardBackground', 'context.cardBg');
      content = content.replaceAll('fbTextColorWhite', 'context.textWhite');
      content = content.replaceAll('fbPrimary', 'context.primary');
      content = content.replaceAll('fbDarkPrimary', 'context.darkPrimary');

      modified = true;
    }

    if (modified) {
      file.writeAsStringSync(content);
      print('Updated ${file.path}');
    }
  }
  print('Done!');
}
