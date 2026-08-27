import 'dart:io';

void main() {
  final issues = [
    'lib/screens/detail_screen.dart:409',
    'lib/screens/profile_screen.dart:580',
    'lib/screens/settings_screen.dart:85',
  ];

  for (final issue in issues) {
    final parts = issue.split(':');
    final file = File(parts[0]);
    final lineIdx = int.parse(parts[1]) - 1;
    final lines = file.readAsLinesSync();
    
    // Look upwards for up to 5 lines to find 'const ' and replace it with ''
    for (int i = lineIdx; i >= 0 && i >= lineIdx - 5; i--) {
      if (lines[i].contains('const ')) {
        lines[i] = lines[i].replaceFirst('const ', '');
        break; 
      }
    }
    
    file.writeAsStringSync(lines.join('\n'));
    print('Fixed $issue');
  }
}
