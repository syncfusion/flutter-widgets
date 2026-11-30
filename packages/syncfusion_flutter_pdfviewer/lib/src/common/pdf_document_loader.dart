import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Parses the PDF bytes in a background isolate, so the UI thread stays free.
///
/// The web platform does not support isolates, so the bytes are parsed on the
/// main thread there.
Future<PdfDocument> parsePdfDocument(Uint8List bytes) {
  if (kIsWeb) {
    return SynchronousFuture<PdfDocument>(PdfDocument(inputBytes: bytes));
  }
  return Isolate.run(() => PdfDocument(inputBytes: bytes));
}

/// Returns true if the document contains at least one signed signature field.
bool hasSignedSignatureField(PdfDocument document) {
  final PdfFormFieldCollection fields = document.form.fields;
  for (int i = 0; i < fields.count; i++) {
    final PdfField field = fields[i];
    if (field is PdfSignatureField && field.signature != null) {
      return true;
    }
  }
  return false;
}

/// Flattens the signed signature fields in a background isolate and returns
/// the new document bytes, or null if no signed signature field exists.
Future<Uint8List?> flattenDigitalSignatures(Uint8List bytes) {
  if (kIsWeb) {
    return SynchronousFuture<Uint8List?>(_flattenDigitalSignatures(bytes));
  }
  return Isolate.run(() => _flattenDigitalSignatures(bytes));
}

Uint8List? _flattenDigitalSignatures(Uint8List bytes) {
  final PdfDocument document = PdfDocument(inputBytes: bytes);
  bool isDigitalSignature = false;
  final PdfFormFieldCollection fields = document.form.fields;
  for (int i = 0; i < fields.count; i++) {
    final PdfField field = fields[i];
    if (field is PdfSignatureField && field.signature != null) {
      field.flatten();
      isDigitalSignature = true;
    }
  }
  final Uint8List? result =
      isDigitalSignature ? Uint8List.fromList(document.saveSync()) : null;
  document.dispose();
  return result;
}
