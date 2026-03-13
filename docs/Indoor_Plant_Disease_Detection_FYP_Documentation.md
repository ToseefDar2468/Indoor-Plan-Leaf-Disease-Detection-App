# Indoor Plant Disease Detection System

Final Year Project Documentation

Project Type: Flutter Android application with local TensorFlow Lite inference and preserved training references

Document Version: 2.0

Document Date: March 12, 2026

<PAGEBREAK>

## 1. Current Project Direction

This repository now targets a Flutter Android application as its main user-facing product.

The active app provides:

- home screen navigation,
- gallery image selection,
- camera capture,
- image preview,
- local TensorFlow Lite inference,
- result display using migrated disease metadata,
- local scan history storage.

The older Python/Tkinter desktop application is no longer the active deployment target. It has been preserved under `archive/` for historical reference and migration tracing.

## 2. Active Runtime Stack

The active mobile application is built with:

- Flutter
- Dart
- `flutter_litert` for TensorFlow Lite inference
- `image_picker` for camera and gallery access
- `shared_preferences` for local scan history

The active Flutter source lives in:

```text
lib/
```

The current app entry point is:

```text
lib/main.dart
```

## 3. Active Inference Assets

The Flutter app uses the following preserved model assets:

- TFLite model: `assets/ml/model_optimized.tflite`
- Label mapping: `assets/ml/labels.json`
- Disease metadata: `assets/data/disease_profiles.json`

These files are part of the active runtime and must remain in the repository.

## 4. Preserved ML and Training References

The repository still intentionally preserves the ML workflow that produced the deployed model.

### 4.1 Preserved folders and files

- `notebooks/01_data_preprocessing.ipynb`
- `notebooks/02_model_training.ipynb`
- `notebooks/03_model_evaluation.ipynb`
- `notebooks/04_model_optimization.ipynb`
- `dataset/`
- `outputs/model_baseline.h5`
- `outputs/model_optimized.tflite`
- `scripts/convert_model_to_tflite.py`

### 4.2 Why they are preserved

- The notebooks document preprocessing, training, evaluation, and optimization.
- `dataset/` preserves the label-source structure used during training.
- `outputs/model_baseline.h5` remains useful as a training reference artifact.
- `outputs/model_optimized.tflite` remains useful as a conversion output reference.
- `scripts/convert_model_to_tflite.py` is still the maintained model conversion helper.

## 5. Archived Desktop Material

Desktop-era implementation material is preserved in archive form rather than being treated as active runtime code.

### 5.1 Archived desktop implementation

```text
archive/desktop_ui_reference/main.py
```

This contains the earlier Tkinter desktop application and remains useful for:

- migration tracing,
- comparing inference behavior,
- reviewing old UI and fallback logic,
- validating label and advice mapping.

### 5.2 Archived runtime artifacts

```text
archive/runtime_artifacts/
```

This folder preserves historical:

- captures,
- reports,
- explanation images,
- desktop history exports.

These are reference artifacts only and are not part of the active Flutter runtime.

### 5.3 Archived legacy documentation

```text
archive/docs_reference/
```

This folder now stores the older desktop-focused project documentation that was previously in `docs/`.

## 6. Current Repository Structure

```text
lib/                  Active Flutter application
assets/ml/            Active TFLite model and labels
assets/data/          Active disease metadata
scripts/              Preserved conversion helpers
notebooks/            Preserved ML workflow notebooks
dataset/              Preserved dataset structure reference
outputs/              Preserved training and conversion outputs
archive/              Archived desktop implementation and historical materials
docs/                 Current Flutter-first documentation
```

## 7. Flutter App Capabilities

The current Flutter app supports:

- image selection from gallery,
- image capture using the device camera,
- image preview,
- local diagnosis using the TFLite model,
- result display with:
  - detected disease label,
  - confidence,
  - disease description,
  - treatment / care advice,
- saving completed scans locally,
- viewing scan history,
- reopening saved scan results from history.

## 8. Local Storage Approach

The current Flutter app stores scan history locally using:

```text
shared_preferences
```

History entries store:

- image path,
- predicted label,
- confidence,
- timestamp.

This is intentionally simple and maintainable for the current mobile scope.

## 9. How to Run the Flutter App

From the project root:

```text
flutter pub get
flutter run
```

## 10. Android-Focused Workflow

Current intended user flow:

```text
Home -> Preview -> Result -> Save Result -> History
```

Supported paths:

1. Select image from gallery
2. Capture image from camera
3. Preview the selected image
4. Run local TFLite inference
5. Review the result
6. Save the result locally
7. Reopen a saved result from history

## 11. Cleanup Notes

The active documentation now reflects Flutter Android as the primary target.

The earlier desktop-focused documentation was archived instead of deleted because it still provides useful historical reference for:

- old inference logic,
- desktop UI comparison,
- migration reasoning,
- viva and project history context.

## 12. Recommendation for Future Work

Recommended next steps for the active Flutter project:

- add automated widget and integration tests,
- improve result detail presentation,
- support explicit history deletion and management,
- add label calibration or model validation utilities,
- add indoor-plant-specific dataset refinement,
- generate updated university submission material from the current Flutter-first documentation.
