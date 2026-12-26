import 'app_strings.dart';
import 'experiment_en_part1.dart';
import 'experiment_en_part2.dart';
import 'experiment_en_part3.dart';
import 'experiment_en_part4.dart';
import 'experiment_en_part5.dart';

/// Localizes a static string used inside an experiment canvas.
///
/// Falls back to the original Chinese text when no translation is available.
String expTr(String zh) {
  if (currentAppLanguage == AppLanguage.zh) return zh;
  return experimentEnStrings[zh] ?? zh;
}

/// Localizes a template string with `{0}`, `{1}`, ... placeholders used inside
/// an experiment canvas, substituting [args] afterwards.
String expTrf(String template, List<Object?> args) {
  final localized = currentAppLanguage == AppLanguage.zh
      ? template
      : (experimentEnStrings[template] ?? template);
  return localized.replaceAllMapped(RegExp(r'\{(\d+)\}'), (match) {
    final index = int.parse(match.group(1)!);
    return index < args.length ? '${args[index]}' : match.group(0)!;
  });
}

final Map<String, String> experimentEnStrings = <String, String>{
  ...experimentEnPart1,
  ...experimentEnPart2,
  ...experimentEnPart3,
  ...experimentEnPart4,
  ...experimentEnPart5,
};
