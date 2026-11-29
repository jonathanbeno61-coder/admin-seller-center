import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

class PickedCsvFile {
  final String name;
  final String content;
  const PickedCsvFile({required this.name, required this.content});
}

bool get isWebFilePickerSupported => true;

Future<PickedCsvFile?> pickCsvFile() async {
  final completer = Completer<PickedCsvFile?>();
  final input = web.document.createElement('input') as web.HTMLInputElement;
  input.type = 'file';
  input.accept = '.csv,text/csv,.txt';

  input.addEventListener(
    'change',
    ((web.Event _) {
      final files = input.files;
      if (files == null || files.length == 0) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }
      final file = files.item(0);
      if (file == null) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }
      final reader = web.FileReader();
      reader.addEventListener(
        'loadend',
        ((web.Event _) {
          final result = reader.result;
          final text = result != null ? (result as JSString).toDart : '';
          if (!completer.isCompleted) {
            completer.complete(PickedCsvFile(name: file.name, content: text));
          }
        }).toJS,
      );
      reader.addEventListener(
        'error',
        ((web.Event _) {
          if (!completer.isCompleted) completer.complete(null);
        }).toJS,
      );
      reader.readAsText(file);
    }).toJS,
  );

  input.click();
  return completer.future;
}

bool downloadCsvFile(String filename, String content) {
  final blobParts = <JSAny>['\uFEFF$content'.toJS].toJS;
  final blob = web.Blob(
    blobParts,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8;'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = url;
  anchor.download = filename;
  anchor.style.display = 'none';
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return true;
}

const String _savedEmailsKey = 'asc_saved_login_emails_v1';

List<String> loadSavedEmails() {
  try {
    final raw = web.window.localStorage.getItem(_savedEmailsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  } catch (_) {
    return [];
  }
}

void saveEmailHistory(String email) {
  try {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return;
    final list = loadSavedEmails();
    list.removeWhere((e) => e.toLowerCase() == clean);
    list.insert(0, clean);
    if (list.length > 6) {
      list.removeRange(6, list.length);
    }
    web.window.localStorage.setItem(_savedEmailsKey, jsonEncode(list));
  } catch (_) {}
}

void removeEmailHistory(String email) {
  try {
    final list = loadSavedEmails();
    list.removeWhere((e) => e.toLowerCase() == email.trim().toLowerCase());
    web.window.localStorage.setItem(_savedEmailsKey, jsonEncode(list));
  } catch (_) {}
}
