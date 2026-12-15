/// Maps OpenType feature tags (`ccmp`, `init`, `nukt`, …) to lookup
/// indexes.
///
/// Mirrors the .NET
/// `Syncfusion.Pdf.Graphics.Fonts.OpenType.FeatureRecordReader`.
class FeatureRecordReader {
  FeatureRecordReader();

  /// Parses the `FeatureList` table from the font bytes.  Populates
  /// [features] with the (tag → lookup indices) mapping.
  void parse(List<int> tableBytes, int offset, int count) {
    // TODO(parse): implement when wiring up real font bytes.
    features = <String, List<int>>{};
  }

  /// Feature tag → lookup indices.
  Map<String, List<int>> features = <String, List<int>>{};
}
