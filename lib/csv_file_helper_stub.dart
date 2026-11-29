class PickedCsvFile {
  final String name;
  final String content;
  const PickedCsvFile({required this.name, required this.content});
}

bool get isWebFilePickerSupported => false;

Future<PickedCsvFile?> pickCsvFile() async {
  return null;
}

bool downloadCsvFile(String filename, String content) {
  return false;
}
