import 'bracelet_size.dart';
import 'bracelet/bracelet_pattern.dart';
import 'clasp.dart';

class Bracelet {
  final BraceletSize size;
  final BraceletPattern pattern;
  final Clasp clasp;

  const Bracelet({
    required this.size,
    required this.pattern,
    required this.clasp,
  });
}