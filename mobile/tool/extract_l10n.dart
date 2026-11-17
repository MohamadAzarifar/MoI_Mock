// One-time AST migration of Persian presentation strings into ARB.
import 'dart:convert';
import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as path;

final arbFile = File('lib/l10n/app_fa.arb');
final catalog = <String, dynamic>{'@@locale': 'fa'};
final lookup = <String, String>{};
int sequence = 0;
String register(String text, int parameters, String source) {
  final signature = '$parameters/$text';
  if (lookup.containsKey(signature)) return lookup[signature]!;
  final key = 'message${(++sequence).toString().padLeft(3, '0')}';
  catalog[key] = text;
  catalog['@$key'] = {
    'description': 'UI and local simulator: $source',
    if (parameters > 0)
      'placeholders': {
        for (var i = 0; i < parameters; i++) 'p$i': {'type': 'String'},
      },
  };
  lookup[signature] = key;
  return key;
}

class Extractor extends RecursiveAstVisitor<void> {
  Extractor(this.source);
  final String source;
  final edits = <(int, int, String)>[];
  bool fa(String value) => RegExp(r'[\u0600-\u06FF]').hasMatch(value);
  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    if (!fa(node.value) || node.parent is Directive || node.value.length < 3) {
      return;
    }
    if (node.thisOrAncestorOfType<MethodInvocation>()?.methodName.name ==
        'RegExp') {
      return;
    }
    final key = register(node.value, 0, source);
    edits.add((node.offset, node.end, 'L.$key'));
  }

  @override
  void visitStringInterpolation(StringInterpolation node) {
    if (!node.elements.whereType<InterpolationString>().any(
      (e) => fa(e.value),
    )) {
      super.visitStringInterpolation(node);
      return;
    }
    var text = '';
    final args = <String>[];
    for (final element in node.elements) {
      if (element is InterpolationString) {
        text += element.value;
      } else if (element is InterpolationExpression) {
        text += '{p${args.length}}';
        args.add(element.expression.toSource());
      }
    }
    final key = register(text, args.length, source);
    edits.add((node.offset, node.end, 'L.$key(${args.join(',')})'));
  }
}

void main() {
  if (arbFile.existsSync()) {
    catalog.addAll(
      jsonDecode(arbFile.readAsStringSync()) as Map<String, dynamic>,
    );
    for (final entry in catalog.entries.where((e) => !e.key.startsWith('@'))) {
      sequence++;
      final meta = catalog['@${entry.key}'] as Map?;
      final count = (meta?['placeholders'] as Map?)?.length ?? 0;
      lookup['$count/${entry.value}'] = entry.key;
    }
  }
  for (final file
      in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) =>
                f.path.endsWith('.dart') &&
                !f.path.endsWith('.g.dart') &&
                !f.path.contains('/l10n/') &&
                !f.path.endsWith('catalog.dart'),
          )) {
    final content = file.readAsStringSync();
    final ast = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = Extractor(file.path);
    ast.accept(visitor);
    if (visitor.edits.isEmpty) continue;
    var result = content;
    visitor.edits.sort((a, b) => b.$1.compareTo(a.$1));
    for (final edit in visitor.edits) {
      result = result.replaceRange(edit.$1, edit.$2, edit.$3);
    }
    // Parts inherit the parent library imports.
    if (!result.startsWith('part of ') && !result.contains("/catalog.dart'")) {
      final relative = path.relative(
        'lib/core/localization/catalog.dart',
        from: path.dirname(file.path),
      );
      result = "import '$relative';\n$result";
    }
    file.writeAsStringSync(result);
  }
  arbFile.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(catalog)}\n',
  );
}
