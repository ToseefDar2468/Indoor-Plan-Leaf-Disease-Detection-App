from __future__ import annotations

import argparse
import shutil
from pathlib import Path

import tensorflow as tf


def find_project_root(start: Path) -> Path:
    for parent in [start, *start.parents]:
        if (parent / "outputs" / "model_baseline.h5").exists():
            return parent
    raise FileNotFoundError(
        "Could not locate the project root containing outputs/model_baseline.h5."
    )


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Convert the baseline Keras model to TensorFlow Lite."
    )
    parser.add_argument(
        "--input",
        dest="input_path",
        type=Path,
        default=None,
        help="Path to the source .h5 model. Defaults to outputs/model_baseline.h5.",
    )
    parser.add_argument(
        "--output",
        dest="output_path",
        type=Path,
        default=None,
        help="Path to the generated .tflite model. Defaults to outputs/model_optimized.tflite.",
    )
    parser.add_argument(
        "--sync-assets",
        action="store_true",
        help="Also copy the generated .tflite file into assets/ml/model_optimized.tflite.",
    )
    return parser


def main() -> None:
    args = build_parser().parse_args()
    project_root = find_project_root(Path.cwd())

    input_path = args.input_path or (project_root / "outputs" / "model_baseline.h5")
    output_path = args.output_path or (project_root / "outputs" / "model_optimized.tflite")
    asset_output_path = project_root / "assets" / "ml" / "model_optimized.tflite"

    if not input_path.exists():
        raise FileNotFoundError(f"Input model not found: {input_path}")

    print(f"[Convert] Loading baseline model: {input_path.resolve()}")
    model = tf.keras.models.load_model(input_path, compile=False)

    print("[Convert] Building TFLite converter with dynamic range quantization...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    tflite_model = converter.convert()

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_bytes(tflite_model)

    original_size = input_path.stat().st_size
    converted_size = output_path.stat().st_size
    reduction = ((original_size - converted_size) / original_size) * 100

    print(f"[Convert] Saved TFLite model: {output_path.resolve()}")
    print(f"[Convert] Baseline size: {original_size / (1024 ** 2):.2f} MB")
    print(f"[Convert] TFLite size:  {converted_size / (1024 ** 2):.2f} MB")
    print(f"[Convert] Reduction:    {reduction:.2f}%")

    if args.sync_assets:
        asset_output_path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(output_path, asset_output_path)
        print(f"[Convert] Synced asset copy: {asset_output_path.resolve()}")


if __name__ == "__main__":
    main()
