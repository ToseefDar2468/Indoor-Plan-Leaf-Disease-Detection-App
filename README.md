# Indoor Plant Disease Detection

Flutter Android is the main application target for this repository.

The repository still preserves the training workflow and model references from the earlier desktop phase, but the active user-facing app now lives under `lib/` and is built around:

- Flutter UI and navigation
- `image_picker` for camera and gallery input
- `flutter_litert` for local TensorFlow Lite inference
- `shared_preferences` for simple local scan history

## Active App Target

- Platform focus: Android
- Runtime entry point: `lib/main.dart`
- Main deployed model asset: `assets/ml/model_optimized.tflite`
- Label mapping: `assets/ml/labels.json`
- Disease metadata: `assets/data/disease_profiles.json`

## Preserved ML / Training References

These remain part of the active project reference set and were intentionally preserved:

- `notebooks/`
  Training, evaluation, and optimization notebooks
- `dataset/`
  Training and validation data layout reference
- `outputs/model_baseline.h5`
  Baseline training output reference
- `outputs/model_optimized.tflite`
  Conversion output reference
- `scripts/convert_model_to_tflite.py`
  Model conversion script used to sync TFLite output into assets

## Archived Desktop References

Desktop-era implementation and documentation were archived instead of deleted:

- `archive/desktop_ui_reference/`
- `archive/runtime_artifacts/`
- `archive/docs_reference/`

These are preserved for historical reference, migration tracing, and ML behavior comparison, but they are not the active application target.

## Quick Start

```bash
flutter pub get
flutter run
```

## Project Structure

```text
lib/                  Flutter app source
assets/ml/            TFLite model and label mapping
assets/data/          Disease metadata
scripts/              Model conversion helpers
notebooks/            Training and evaluation references
dataset/              Dataset structure reference
outputs/              Preserved training/conversion outputs
archive/              Desktop-era archived material
docs/                 Current Flutter-first project documentation
```
