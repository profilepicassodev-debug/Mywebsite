import 'dart:io';

/// Batch Update Script for All 178 Flutter Pages
/// This script updates all Flutter pages to use the new glassmorphic design system

void main() async {
  print('🚀 Starting batch update for all 178 Flutter pages...\n');

  final libDir = Directory('lib/features');
  
  if (!await libDir.exists()) {
    print('❌ Error: lib/features directory not found');
    return;
  }

  int updated = 0;
  int skipped = 0;
  int errors = 0;
  int total = 0;

  // Get all Dart files in features directory
  await for (var entity in libDir.list(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      total++;
      
      try {
        final result = await updateFlutterPage(entity);
        if (result) {
          updated++;
        } else {
          skipped++;
        }
      } catch (e) {
        print('❌ Error updating ${entity.path}: $e');
        errors++;
      }

      // Progress indicator
      if (total % 20 == 0) {
        print('\nProgress: $total pages processed\n');
      }
    }
  }

  print('\n' + '=' * 60);
  print('📊 Batch Update Summary:');
  print('=' * 60);
  print('✓ Updated: $updated pages');
  print('⚠️  Skipped: $skipped pages');
  print('❌ Errors: $errors pages');
  print('📦 Total: $total pages');
  print('=' * 60);
  print('\n✨ Batch update complete!');
}

Future<bool> updateFlutterPage(File file) async {
  final content = await file.readAsString();

  // Check if already updated
  if (content.contains('glass_widgets.dart') || content.contains('GlassCard')) {
    print('✓ Already updated: ${file.path}');
    return false;
  }

  // Skip non-page files
  if (!content.contains('StatelessWidget') && !content.contains('StatefulWidget')) {
    return false;
  }

  String updatedContent = content;

  // Add import if not present
  if (!updatedContent.contains('glass_widgets.dart')) {
    final importStatement = "import 'package:thexl_gym/core/widgets/glass_widgets.dart';\n";
    
    // Find the last import
    final importRegex = RegExp(r"import .+;");
    final matches = importRegex.allMatches(updatedContent);
    
    if (matches.isNotEmpty) {
      final lastImport = matches.last;
      final insertPosition = lastImport.end;
      updatedContent = updatedContent.substring(0, insertPosition) +
          '\n$importStatement' +
          updatedContent.substring(insertPosition);
    }
  }

  // Replace old card containers with GlassCard
  updatedContent = updatedContent.replaceAll(
    RegExp(r'Container\(\s*decoration:\s*BoxDecoration\(\s*color:\s*AppTheme\.pureWhite'),
    'GlassCard(',
  );

  // Replace old card decorations
  updatedContent = updatedContent.replaceAll(
    RegExp(r'decoration:\s*BoxDecoration\(\s*color:\s*AppTheme\.pureWhite,\s*borderRadius:'),
    'decoration: AppTheme.glassmorphism(',
  );

  // Replace scaffold backgrounds
  updatedContent = updatedContent.replaceAll(
    'Scaffold(\n      backgroundColor: AppTheme.offWhite,',
    'GlassScaffold(',
  );

  // Replace old stat cards
  updatedContent = updatedContent.replaceAll(
    '_buildStatCard(',
    'StatCard(',
  );

  // Replace old action cards
  updatedContent = updatedContent.replaceAll(
    '_buildActionCard(',
    'ActionCard(',
  );

  // Replace old activity items
  updatedContent = updatedContent.replaceAll(
    '_buildActivityCard(',
    'ActivityCard(',
  );

  // Only write if changes were made
  if (updatedContent != content) {
    await file.writeAsString(updatedContent);
    print('✓ Updated: ${file.path}');
    return true;
  }

  return false;
}

