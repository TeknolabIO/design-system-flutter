
// Generates the public API inventory of the design-system packages.
//
// Usage (from the repository root):
//   dart run tool/api_inventory/bin/api_inventory.dart [--check]
//
// Writes docs/v2/inventory/api-inventory.json and docs/v2/inventory/api-inventory.md.
// With --check, exits 1 when the committed files differ from freshly generated ones.
import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

const packages = [
  'ds_tokens',
  'ds_foundation',
  'ds_starter',
  'ds_shadcn',
  'ds_mix',
  'ds_material',
];

bool isPublic(String name) => !name.startsWith('_');

String oneLine(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

String docOf(AnnotatedNode node) {
  final doc = node.documentationComment;
  if (doc == null) return '';
  final text = doc.tokens
      .map((t) => t.lexeme.replaceFirst(RegExp(r'^///\s?'), ''))
      .join(' ');
  return oneLine(text);
}

String firstSentence(String doc) {
  if (doc.isEmpty) return '';
  final m = RegExp(r'^(.*?[.!?])(\s|$)').firstMatch(doc);
  return m == null ? doc : m.group(1)!;
}

class Decl {
  Decl(this.package, this.file, this.kind, this.name, this.signature, this.doc,
      this.members, this.line);
  final String package;
  final String file;
  final String kind;
  final String name;
  final String signature;
  final String doc;
  final List<String> members;
  final int line;

  Map<String, Object?> toJson() => {
        'package': package,
        'file': file,
        'line': line,
        'kind': kind,
        'name': name,
        'signature': signature,
        'doc': doc,
        'members': members,
      };
}

List<String> paramList(FormalParameterList? params) {
  if (params == null) return [];
  return params.parameters.map((p) => oneLine(p.toSource())).toList();
}

List<Decl> declarationsOf(String pkg, String relFile, CompilationUnit unit) {
  final out = <Decl>[];
  final lines = unit.lineInfo;
  for (final d in unit.declarations) {
    final line = lines.getLocation(d.offset).lineNumber;
    if (d is ClassDeclaration) {
      final name = d.namePart.typeName.lexeme;
      if (!isPublic(name)) continue;
      final members = <String>[];
      for (final m in d.body.members) {
        if (m is ConstructorDeclaration) {
          final cname = m.name?.lexeme;
          if (cname != null && !isPublic(cname)) continue;
          final full = cname == null ? name : name + '.' + cname;
          members.add(full + '(' + paramList(m.parameters).join(', ') + ')');
        } else if (m is MethodDeclaration) {
          if (!isPublic(m.name.lexeme)) continue;
          final prefix = m.isStatic ? 'static ' : '';
          final kind = m.isGetter
              ? 'get '
              : m.isSetter
                  ? 'set '
                  : '';
          final params = m.parameters == null
              ? ''
              : '(' + paramList(m.parameters).join(', ') + ')';
          members.add((prefix +
                  kind +
                  (m.returnType?.toSource() ?? '') +
                  ' ' +
                  m.name.lexeme +
                  params)
              .trim());
        } else if (m is FieldDeclaration) {
          for (final v in m.fields.variables) {
            if (!isPublic(v.name.lexeme)) continue;
            final mods = [
              if (m.isStatic) 'static',
              if (m.fields.isFinal) 'final',
              if (m.fields.type != null) m.fields.type!.toSource(),
            ].join(' ');
            members.add((mods + ' ' + v.name.lexeme).trim());
          }
        }
      }
      final kind = d.abstractKeyword != null ? 'abstract class' : 'class';
      final header = oneLine(d.toSource().split('{').first);
      out.add(Decl(pkg, relFile, kind, name, header, docOf(d), members, line));
    } else if (d is EnumDeclaration) {
      final name = d.namePart.typeName.lexeme;
      if (!isPublic(name)) continue;
      final values =
          d.body.constants.map((c) => c.name.lexeme).where(isPublic).toList();
      out.add(Decl(pkg, relFile, 'enum', name, 'enum ' + name, docOf(d), values, line));
    } else if (d is MixinDeclaration) {
      final name = d.name.lexeme;
      if (!isPublic(name)) continue;
      out.add(Decl(pkg, relFile, 'mixin', name,
          oneLine(d.toSource().split('{').first), docOf(d), [], line));
    } else if (d is ExtensionDeclaration) {
      final name = d.name?.lexeme ?? '';
      if (name.isEmpty || !isPublic(name)) continue;
      out.add(Decl(pkg, relFile, 'extension', name,
          oneLine(d.toSource().split('{').first), docOf(d), [], line));
    } else if (d is ExtensionTypeDeclaration) {
      final name = d.primaryConstructor.typeName.lexeme;
      if (!isPublic(name)) continue;
      out.add(Decl(pkg, relFile, 'extension type', name,
          oneLine(d.toSource().split('{').first), docOf(d), [], line));
    } else if (d is GenericTypeAlias) {
      final name = d.name.lexeme;
      if (!isPublic(name)) continue;
      out.add(Decl(pkg, relFile, 'typedef', name, oneLine(d.toSource()), docOf(d), [], line));
    } else if (d is FunctionDeclaration) {
      final name = d.name.lexeme;
      if (!isPublic(name)) continue;
      final f = d.functionExpression;
      final kind = d.isGetter
          ? 'getter'
          : d.isSetter
              ? 'setter'
              : 'function';
      final params =
          f.parameters == null ? '' : '(' + paramList(f.parameters).join(', ') + ')';
      out.add(Decl(pkg, relFile, kind, name,
          oneLine((d.returnType?.toSource() ?? '') + ' ' + name + params),
          docOf(d), [], line));
    } else if (d is TopLevelVariableDeclaration) {
      for (final v in d.variables.variables) {
        if (!isPublic(v.name.lexeme)) continue;
        out.add(Decl(
            pkg,
            relFile,
            'variable',
            v.name.lexeme,
            oneLine((d.variables.type?.toSource() ?? '') + ' ' + v.name.lexeme),
            docOf(d),
            [],
            line));
      }
    }
  }
  return out;
}

class ExportInfo {
  ExportInfo(this.uri, this.combinators);
  final String uri;
  final String combinators;
}

void main(List<String> args) {
  final check = args.contains('--check');
  final root = Directory.current.path;
  final all = <Decl>[];
  final exports = <String, List<ExportInfo>>{};
  final exportedFiles = <String, Set<String>>{};

  for (final pkg in packages) {
    final libDir = Directory(root + '/packages/' + pkg + '/lib');
    final entry = File(libDir.path + '/' + pkg + '.dart');
    final entryUnit = parseString(content: entry.readAsStringSync()).unit;
    exports[pkg] = [];
    exportedFiles[pkg] = {};
    for (final dir in entryUnit.directives.whereType<ExportDirective>()) {
      final uri = dir.uri.stringValue ?? '';
      final combos = dir.combinators.map((c) => oneLine(c.toSource())).join(' ');
      exports[pkg]!.add(ExportInfo(uri, combos));
      if (uri.startsWith('src/')) exportedFiles[pkg]!.add(uri);
    }
    final files = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      final rel = f.path.substring(libDir.path.length + 1);
      final reachable = rel == pkg + '.dart' ||
          exportedFiles[pkg]!.contains(rel) ||
          rel.startsWith('src/file_drop_');
      if (!reachable) continue;
      final unit = parseString(content: f.readAsStringSync()).unit;
      all.addAll(declarationsOf(pkg, 'packages/' + pkg + '/lib/' + rel, unit));
    }
  }

  final internalDeps = <String, Set<String>>{};
  for (final pkg in packages) {
    final seen = <String>{pkg};
    void walk(String p) {
      for (final e in exports[p]!) {
        final m = RegExp(r'^package:(ds_\w+)/').firstMatch(e.uri);
        if (m != null && seen.add(m.group(1)!)) walk(m.group(1)!);
      }
    }

    walk(pkg);
    internalDeps[pkg] = seen;
  }
  final declaredIn = <String, String>{};
  for (final d in all) {
    declaredIn[d.name] = d.package;
  }
  List<String> visibleIn(String name) {
    final owner = declaredIn[name];
    if (owner == null) return [];
    return packages.where((p) => internalDeps[p]!.contains(owner)).toList();
  }

  final packageJson = <String, Object?>{};
  for (final p in packages) {
    packageJson[p] = {
      'exports': [
        for (final e in exports[p]!)
          {'uri': e.uri, if (e.combinators.isNotEmpty) 'combinators': e.combinators},
      ],
      'reachesPackages': internalDeps[p]!.toList()..sort(),
    };
  }
  final jsonOut = const JsonEncoder.withIndent('  ').convert({
    'generatedBy': 'tool/api_inventory/bin/api_inventory.dart',
    'packages': packageJson,
    'declarations': [
      for (final d in all) {...d.toJson(), 'visibleIn': visibleIn(d.name)},
    ],
  });

  final md = StringBuffer();
  md.writeln('# Public API inventory');
  md.writeln();
  md.writeln('Generated by dart run tool/api_inventory/bin/api_inventory.dart. Do not edit by hand.');
  md.writeln('Only declarations reachable from each package library file are listed. Private names (leading underscore) are omitted.');
  md.writeln();
  md.writeln('## Library exports');
  md.writeln();
  md.writeln('| Package | Export | Combinators |');
  md.writeln('| --- | --- | --- |');
  for (final p in packages) {
    for (final e in exports[p]!) {
      md.writeln('| ' + p + ' | ' + e.uri + ' | ' + e.combinators + ' |');
    }
  }
  md.writeln();
  md.writeln('## Counts');
  md.writeln();
  md.writeln('| Declaring package | Declarations |');
  md.writeln('| --- | --- |');
  for (final p in packages) {
    md.writeln('| ' + p + ' | ' + all.where((d) => d.package == p).length.toString() + ' |');
  }
  md.writeln('| total | ' + all.length.toString() + ' |');
  md.writeln();
  for (final p in packages) {
    md.writeln('## Declared in ' + p);
    md.writeln();
    md.writeln('| Name | Kind | File | Visible in | Summary |');
    md.writeln('| --- | --- | --- | --- | --- |');
    for (final d in all.where((d) => d.package == p)) {
      final summary = firstSentence(d.doc).replaceAll('|', '/');
      md.writeln('| ' +
          d.name +
          ' | ' +
          d.kind +
          ' | ' +
          d.file.replaceFirst('packages/', '') +
          ':' +
          d.line.toString() +
          ' | ' +
          visibleIn(d.name).join(', ') +
          ' | ' +
          summary +
          ' |');
    }
    md.writeln();
  }
  md.writeln('## Members');
  md.writeln();
  for (final d in all.where((d) => d.members.isNotEmpty)) {
    md.writeln('### ' + d.name + ' (' + d.kind + ', ' + d.package + ')');
    md.writeln();
    for (final m in d.members) {
      md.writeln('- ' + m.replaceAll('|', '/'));
    }
    md.writeln();
  }

  final outDir = Directory(root + '/docs/v2/inventory');
  final jsonFile = File(outDir.path + '/api-inventory.json');
  final mdFile = File(outDir.path + '/api-inventory.md');
  final mdText = md.toString();
  final jsonText = jsonOut + '\n';
  if (check) {
    final ok = jsonFile.existsSync() &&
        mdFile.existsSync() &&
        jsonFile.readAsStringSync() == jsonText &&
        mdFile.readAsStringSync() == mdText;
    if (!ok) {
      stderr.writeln('Inventory is out of date. Run: dart run tool/api_inventory/bin/api_inventory.dart');
      exit(1);
    }
    stdout.writeln('Inventory is up to date (' + all.length.toString() + ' declarations).');
    return;
  }
  outDir.createSync(recursive: true);
  jsonFile.writeAsStringSync(jsonText);
  mdFile.writeAsStringSync(mdText);
  stdout.writeln('Wrote ' + all.length.toString() + ' declarations.');
}
