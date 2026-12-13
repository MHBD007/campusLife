import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Lets the user choose a picture and keeps a copy inside the app, because
/// the picker returns a temporary file. Null when nothing was chosen.
Future<String?> pickAndStoreImage() async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1024,
    imageQuality: 85,
  );
  if (picked == null) return null;
  final folder = await getApplicationDocumentsDirectory();
  final name =
      'img_${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
  final copy = await File(picked.path).copy(p.join(folder.path, name));
  return copy.path;
}
