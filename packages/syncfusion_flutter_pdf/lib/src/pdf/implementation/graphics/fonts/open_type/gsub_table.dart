import 'language_record.dart';

/// Parses the OpenType `GSUB` (Glyph Substitution) table.
///
/// Mirrors the .NET `Syncfusion.Pdf.Graphics.Fonts.OpenType.GSUBTable`.
/// Holds the script / language / feature lists and the array of lookup
/// tables that the shapers consult via `LookupTable.ReplaceGlyphs`.
class GSUBTable {
  GSUBTable();

  /// All script records keyed by 4-letter OpenType tag.
  Map<String, ScriptRecord> scripts = <String, ScriptRecord>{};

  /// All language records keyed by (script, language) tag.
  Map<String, LanguageRecord> languages = <String, LanguageRecord>{};

  /// Feature records keyed by 4-letter feature tag.
  Map<String, List<int>> features = <String, List<int>>{};

  /// Lookup tables referenced by feature indices.
  List<Object> lookups = <Object>[];

  FeatureList otFeature = FeatureList(<FeatureRecord>[]);

  LanguageRecord? languageRecord(String tag) =>
      scripts[tag]?.defaultLanguageRecord;

  List<Object> getLookups(List<dynamic> featureRecords) {
    final List<Object> result = <Object>[];
    for (final dynamic feature in featureRecords) {
      if (feature is FeatureRecord) {
        for (final int index in feature.lookupIndices) {
          if (index >= 0 && index < lookups.length) {
            result.add(lookups[index]);
          }
        }
      }
    }
    return result;
  }
}
