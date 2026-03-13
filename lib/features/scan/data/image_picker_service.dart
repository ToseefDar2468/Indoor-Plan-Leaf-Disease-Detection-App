import 'package:image_picker/image_picker.dart';

import '../domain/models/selected_image.dart';

class ImagePickerService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<SelectedImage?> pickFromCamera() async {
    final image = await _picker.pickImage(source: ImageSource.camera);

    if (image == null) {
      return null;
    }

    return SelectedImage(
      path: image.path,
      name: image.name,
      source: 'camera',
    );
  }

  Future<SelectedImage?> pickFromGallery() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);

    if (image == null) {
      return null;
    }

    return SelectedImage(
      path: image.path,
      name: image.name,
      source: 'gallery',
    );
  }
}
