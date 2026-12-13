import 'dart:convert';
import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:crypto/crypto.dart';

void main(List<String> args) {
  final path = args[0];
  final className = args[1];
  final result = parseString(content: File(path).readAsStringSync(), throwIfDiagnostics: false);
  final unit = result.unit;
  for (final decl in unit.declarations) {
    if (decl is ClassDeclaration && decl.name.lexeme == className) {
      final src = decl.toSource();
      print('LEN=${src.length}');
      print('SHA1=${sha1.convert(utf8.encode(src)).toString()}');
      print('SHA1_NO_ANNOT=${sha1.convert(utf8.encode(src.replaceFirst(RegExp(r'@Riverpod[^)]*\)'), '')).toString()}');
      print('-----BEGIN-----');
      print(src);
      print('-----END-----');
    }
  }
}
