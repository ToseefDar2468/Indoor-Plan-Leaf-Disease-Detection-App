"""Indoor Plant Disease Detection System desktop application.

Tkinter-only, frame-based navigation with local TensorFlow/Keras inference,
camera capture support, staged AI analysis loading, and a premium result view.
"""

import re
import threading
import time
import tkinter as tk
import json
from pathlib import Path
from tkinter import filedialog, messagebox, ttk

import numpy as np
import tensorflow as tf
from datetime import datetime

try:
    from PIL import Image, ImageTk
    PIL_AVAILABLE = True
except ImportError:
    Image = None
    ImageTk = None
    PIL_AVAILABLE = False

try:
    import cv2
    OPENCV_AVAILABLE = True
except ImportError:
    cv2 = None
    OPENCV_AVAILABLE = False

# -----------------------------
# Configuration
# -----------------------------

APP_TITLE = "Indoor Plant Disease Detection"

BASE_DIR = Path(__file__).resolve().parent.parent
MODEL_PATH = BASE_DIR / "outputs" / "model_baseline.h5"
DATASET_TRAIN_DIR = BASE_DIR / "dataset" / "train"
CAPTURE_DIR = BASE_DIR / "outputs" / "captured"
REPORTS_DIR = BASE_DIR / "outputs" / "reports"
HISTORY_FILE = BASE_DIR / "outputs" / "scan_history.json"
IMG_SIZE = (224, 224)
TOP_PREDICTION_COUNT = 3
MAX_HISTORY_ENTRIES = 50

ANALYSIS_STEPS = [
    ("Preparing image...", 18),
    ("Extracting leaf features...", 38),
    ("Detecting disease patterns...", 58),
    ("Comparing with trained model...", 78),
    ("Generating diagnosis...", 95),
]
ANALYSIS_MIN_DURATION_MS = 2800
ANALYSIS_TICK_MS = 90

# Confidence threshold used to decide if a prediction is reliable.
# If the top predicted score is below this, we show a fallback state.
# You can tune this value based on model quality and desired strictness.
CONFIDENCE_THRESHOLD = 0.70

# Confidence display settings (UI only)
# These values control how we label confidence for a professional display.
CONFIDENCE_BANDS = {
    "high": 0.85,
    "moderate": 0.65,
}
# If rounding would show 100.0% but the raw value is < 1.0, cap the display.
CONFIDENCE_DISPLAY_CAP = 99.9
CONFIDENCE_DECIMALS = 1

# Name of the class folder used for non-leaf/invalid images.
NON_LEAF_LABEL = "non_leaf"

_MODEL_CACHE = None
_CLASS_NAMES_ERROR = ""

# -----------------------------
# Class name loading
# -----------------------------

def load_class_names() -> list:
    """Load class names from dataset/train folders.

    This mirrors the typical training behavior where folder names are sorted
    alphabetically (A-Z) to map class indices consistently.
    """
    global _CLASS_NAMES_ERROR

    if not DATASET_TRAIN_DIR.exists():
        _CLASS_NAMES_ERROR = (
            f"Dataset folder not found at: {DATASET_TRAIN_DIR.resolve()}"
        )
        print(f"[Data] Warning: {_CLASS_NAMES_ERROR}")
        return []

    class_folders = [p.name for p in DATASET_TRAIN_DIR.iterdir() if p.is_dir()]
    class_folders = sorted(class_folders)

    if not class_folders:
        _CLASS_NAMES_ERROR = (
            f"No class folders found in: {DATASET_TRAIN_DIR.resolve()}"
        )
        print(f"[Data] Warning: {_CLASS_NAMES_ERROR}")
        return []

    print(f"[Data] Classes detected ({len(class_folders)}): {class_folders}")
    return class_folders


# Update CLASS_NAMES automatically from dataset/train
CLASS_NAMES = load_class_names()

# -----------------------------
# UI Theme
# -----------------------------

THEME = {
    # Brighter, higher-contrast foundation
    "bg": "#F5F7FC",
    "surface": "#FFFFFF",
    "surface_alt": "#EEF2FF",
    "hero_bg": "#E6F0FF",
    # Bold app bar for strong visual hierarchy
    "appbar_bg": "#0F172A",
    "appbar_text": "#F8FAFC",
    "appbar_muted": "#CBD5E1",
    # Core text colors (higher contrast)
    "text": "#0F172A",
    "muted": "#475569",
    # Action colors
    "primary": "#2563EB",
    "primary_hover": "#1D4ED8",
    "secondary": "#E2E8F0",
    "secondary_hover": "#CBD5E1",
    # Borders and accents
    "border": "#D7DFE9",
    "border_strong": "#C2CCDA",
    "accent": "#0EA5E9",
    "primary_soft": "#DBEAFE",
    # Chips / badges
    "chip_bg": "#E0F2FE",
    "chip_fg": "#075985",
    "chip_border": "#BAE6FD",
    # Status colors
    "status_ok": "#15803D",
    "status_ok_bg": "#DCFCE7",
    "status_warn": "#B45309",
    "status_warn_bg": "#FFEDD5",
    "status_danger": "#B91C1C",
    "status_danger_bg": "#FEE2E2",
    "error_bg": "#FEE2E2",
    "error_fg": "#B91C1C",
    # Soft warning palette for fallback UI
    "warn_bg": "#FFF7ED",
    "warn_border": "#FDBA74",
    "warn_fg": "#9A3412",
    "warn_badge_bg": "#FFEDD5",
    # Data visualization colors
    "metric_track": "#E2E8F0",
    "metric_fill": "#2563EB",
    "healthy_fill": "#16A34A",
    "attention_fill": "#F59E0B",
    "critical_fill": "#DC2626",
    # Footer styling
    "footer_bg": "#F1F5F9",
    "footer_text": "#0F172A",
    "footer_muted": "#64748B",
}

FONTS = {
    "app_brand": ("Segoe UI Semibold", 14),
    "app_tagline": ("Segoe UI", 10),
    "hero_title": ("Segoe UI Semibold", 36),
    "hero_subtitle": ("Segoe UI", 13),
    "app_large": ("Segoe UI Semibold", 30),
    "display": ("Segoe UI Semibold", 26),
    "app_small": ("Segoe UI Semibold", 12),
    "kicker": ("Segoe UI Semibold", 10),
    "page_title": ("Segoe UI Semibold", 24),
    "section_title": ("Segoe UI Semibold", 13),
    "section_title_large": ("Segoe UI Semibold", 15),
    "subtitle": ("Segoe UI", 12),
    "body": ("Segoe UI", 12),
    "body_small": ("Segoe UI", 11),
    "metric": ("Segoe UI Semibold", 16),
    "metric_big": ("Segoe UI Semibold", 20),
    "button": ("Segoe UI Semibold", 12),
    "button_secondary": ("Segoe UI Semibold", 11),
    "chip": ("Segoe UI Semibold", 9),
}

LAYOUT = {
    "page_pad_x": 12,
    "page_pad_y": 24,
    "section_gap": 20,
    "card_pad": 20,
    "text_wrap": 820,
    "text_wrap_narrow": 580,
    "text_wrap_side": 400,
    "content_width": 980,
    "appbar_pad_x": 20,
    "appbar_pad_y": 12,
}

DISEASE_INFO_RULES = [
    (
        ("healthy",),
        {
            "description": "The leaf does not show strong visual patterns associated with the trained disease classes.",
            "symptoms": "Color is relatively uniform, tissue appears stable, and no major lesions or abnormal spots are visible.",
            "treatment": "Continue balanced watering, airflow, and routine monitoring to keep the plant in good condition.",
            "next_steps": [
                "Maintain the current care routine.",
                "Monitor the plant over the next few days.",
                "Retest only if new symptoms appear.",
            ],
        },
    ),
    (
        ("powdery_mildew", "powdery mildew"),
        {
            "description": "Powdery mildew is a fungal issue that creates a dusty white coating on leaf surfaces and weakens leaf function over time.",
            "symptoms": "White powder-like patches, dull leaf surface, mild curling, and gradual spread across nearby leaves.",
            "treatment": "Remove infected leaves, improve airflow, reduce excess humidity, and isolate the plant if symptoms spread.",
            "next_steps": [
                "Trim visibly infected leaves.",
                "Increase spacing and airflow around the plant.",
                "Avoid wetting the leaf surface repeatedly.",
            ],
        },
    ),
    (
        ("rust",),
        {
            "description": "Rust diseases often appear as orange, brown, or rusty pustules and can reduce photosynthesis when left untreated.",
            "symptoms": "Rust-colored spots, powdery pustules, yellowing around lesions, and leaf weakening.",
            "treatment": "Remove affected leaves, avoid overhead watering, and keep the foliage dry and well ventilated.",
            "next_steps": [
                "Inspect both sides of the leaf.",
                "Dispose of infected foliage safely.",
                "Reduce moisture sitting on leaves.",
            ],
        },
    ),
    (
        ("apple_scab", "scab"),
        {
            "description": "Scab causes dark, irregular lesions that can spread and reduce leaf quality and overall plant vigor.",
            "symptoms": "Olive to dark spots, rough lesion texture, and expanding blotches on the leaf surface.",
            "treatment": "Remove infected material, improve cleanliness around the plant, and monitor new growth carefully.",
            "next_steps": [
                "Separate heavily affected leaves.",
                "Keep the plant area clean and dry.",
                "Track whether new leaves remain symptom-free.",
            ],
        },
    ),
    (
        ("black_rot", "rot"),
        {
            "description": "Rot-style diseases often damage leaf tissue quickly and may be associated with dark lesions or decaying areas.",
            "symptoms": "Darkened patches, tissue breakdown, circular lesions, and visible expansion of infected areas.",
            "treatment": "Remove affected leaves early, improve airflow, and reduce prolonged wet conditions around the plant.",
            "next_steps": [
                "Trim infected tissue if practical.",
                "Check watering frequency and drainage.",
                "Monitor nearby leaves for rapid spread.",
            ],
        },
    ),
    (
        ("bacterial_spot", "bacterial spot"),
        {
            "description": "Bacterial spot produces water-soaked or dark lesions that can enlarge and merge into larger damaged regions.",
            "symptoms": "Small dark spots, yellow halos, wet-looking lesions, and leaf surface damage.",
            "treatment": "Remove infected leaves, avoid splashing water, and improve sanitation around the plant.",
            "next_steps": [
                "Limit direct water splash on foliage.",
                "Isolate the plant if multiple leaves are affected.",
                "Disinfect tools after pruning.",
            ],
        },
    ),
    (
        ("blight",),
        {
            "description": "Blight refers to aggressive tissue damage that can spread rapidly and significantly reduce plant health.",
            "symptoms": "Large brown lesions, yellowing, drying patches, and fast decline of affected leaf areas.",
            "treatment": "Remove infected leaves promptly, improve environmental conditions, and watch for rapid progression.",
            "next_steps": [
                "Inspect surrounding leaves immediately.",
                "Reduce overcrowding and trapped humidity.",
                "Retake a clear image if symptoms worsen.",
            ],
        },
    ),
    (
        ("leaf_mold", "leaf mold"),
        {
            "description": "Leaf mold appears in humid environments and often affects the underside of leaves before major visible decline.",
            "symptoms": "Yellow patches, fuzzy or mold-like growth, and uneven discoloration on leaf surfaces.",
            "treatment": "Lower humidity around the plant, improve airflow, and remove the most affected leaves.",
            "next_steps": [
                "Increase ventilation in the growing area.",
                "Avoid overcrowding between plants.",
                "Check the underside of other leaves.",
            ],
        },
    ),
    (
        ("septoria",),
        {
            "description": "Septoria leaf spot causes many small lesions that can spread across the foliage and weaken the plant.",
            "symptoms": "Numerous small circular spots, gray-brown centers, and yellowing around damaged areas.",
            "treatment": "Remove heavily infected leaves and keep foliage dry to reduce further spread.",
            "next_steps": [
                "Prune the most damaged leaves first.",
                "Improve light and airflow around the plant.",
                "Check if lesions are multiplying quickly.",
            ],
        },
    ),
    (
        ("spider_mites", "mite"),
        {
            "description": "Spider mite damage can mimic disease by causing stippling, discoloration, and surface weakening.",
            "symptoms": "Fine speckling, pale patches, webbing in severe cases, and leaf dullness.",
            "treatment": "Inspect the underside of leaves, isolate the plant, and improve routine monitoring for pests.",
            "next_steps": [
                "Inspect leaf undersides closely.",
                "Clean surrounding surfaces.",
                "Repeat diagnosis after follow-up treatment.",
            ],
        },
    ),
    (
        ("target_spot",),
        {
            "description": "Target spot typically forms concentric lesions and makes leaves appear patchy and stressed.",
            "symptoms": "Circular lesions with ring-like patterns, browning, and localized tissue collapse.",
            "treatment": "Remove affected leaves, keep foliage dry, and monitor whether the spot pattern continues to expand.",
            "next_steps": [
                "Photograph the leaf again after 2 to 3 days.",
                "Watch for ring-like spot expansion.",
                "Avoid prolonged leaf wetness.",
            ],
        },
    ),
    (
        ("mosaic_virus", "yellow_leaf_curl_virus", "virus"),
        {
            "description": "Virus-related classes often show color distortion, curling, or mosaic patterns rather than isolated fungal lesions.",
            "symptoms": "Leaf curling, mosaic color variation, distortion, yellowing, and irregular growth.",
            "treatment": "Isolate the plant, monitor new growth carefully, and avoid spreading the issue through tools or close contact.",
            "next_steps": [
                "Separate the plant from healthy specimens.",
                "Inspect new leaves for distortion.",
                "Sanitize hands and tools after handling.",
            ],
        },
    ),
    (
        ("greening", "haunglongbing"),
        {
            "description": "Greening-type symptoms are associated with discoloration and long-term plant decline.",
            "symptoms": "Uneven yellowing, blotchy patterns, and gradual reduction in leaf vitality.",
            "treatment": "Monitor closely, isolate if needed, and document changes in new growth over time.",
            "next_steps": [
                "Track symptom progression on new leaves.",
                "Avoid moving the plant near healthy plants.",
                "Retest with another clear leaf image.",
            ],
        },
    ),
]

# -----------------------------
# Prediction placeholder
# -----------------------------

def build_fallback_result(
    reason: str,
    image_path: str = "",
    title: str | None = None,
    message: str | None = None,
    tips: list | None = None,
) -> dict:
    """Create a user-friendly fallback result for failed predictions."""
    # Log technical details for debugging only (not shown to users).
    print(f"[Predict] Fallback triggered: {reason}")
    safe_title = title or "We Could Not Analyze This Image"
    safe_message = message or (
        "The selected image could not be analyzed confidently. "
        "This may happen if the image is unclear, unsupported, or the model "
        "could not determine a valid result."
    )
    safe_tips = tips or [
        "Use a clear, well-lit photo.",
        "Make sure the leaf is visible and centered.",
        "Try a different image or retake the photo.",
    ]
    return {
        "is_error": True,
        "title": safe_title,
        "message": safe_message,
        "tips": safe_tips,
        "image_source": image_path or "No image selected",
        "top_predictions": [],
    }


def humanize_label(text: str) -> str:
    """Convert folder-style labels into reader-friendly text."""
    cleaned = text.replace("___", " - ").replace("_", " ")
    cleaned = cleaned.replace(",", " ").replace("(", " ").replace(")", " ")
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    return cleaned.title()


def format_class_name(raw_name: str) -> str:
    """Format a class label for polished report display."""
    if "___" not in raw_name:
        return humanize_label(raw_name)

    plant, condition = raw_name.split("___", 1)
    plant_text = humanize_label(plant)
    condition_text = humanize_label(condition)

    if "healthy" in condition.lower():
        return f"{plant_text} Healthy"
    return f"{plant_text} - {condition_text}"


def get_condition_fragment(disease_name: str) -> str:
    """Return the condition portion of a class label for rule matching."""
    if "___" in disease_name:
        return disease_name.split("___", 1)[1].lower()
    return disease_name.lower()


def get_confidence_level(confidence: float) -> str:
    """Convert a numeric confidence score into a friendly label."""
    if confidence >= CONFIDENCE_BANDS["high"]:
        return "High"
    if confidence >= CONFIDENCE_BANDS["moderate"]:
        return "Moderate"
    return "Low"


def format_confidence(confidence: float) -> str:
    """Format confidence for UI display with a professional label.

    Softmax probabilities can appear overconfident (very close to 1.0),
    so we cap the display just below 100% unless it is truly 1.0.
    """
    level = get_confidence_level(confidence)
    percent = confidence * 100.0

    # Avoid showing 100.0% unless the prediction is exactly 1.0
    if confidence < 1.0:
        rounded = round(percent, CONFIDENCE_DECIMALS)
        if rounded >= 100.0:
            percent = CONFIDENCE_DISPLAY_CAP
        else:
            percent = rounded
    else:
        percent = 100.0

    return f"{percent:.{CONFIDENCE_DECIMALS}f}% ({level})"


def format_percent(confidence: float) -> str:
    """Return a compact percentage string for charts and mini-bars."""
    percent = confidence * 100.0
    if confidence < 1.0:
        rounded = round(percent, CONFIDENCE_DECIMALS)
        if rounded >= 100.0:
            percent = CONFIDENCE_DISPLAY_CAP
        else:
            percent = rounded
    else:
        percent = 100.0
    return f"{percent:.{CONFIDENCE_DECIMALS}f}%"


def get_confidence_color(confidence: float) -> str:
    """Return a color for confidence bars."""
    if confidence >= CONFIDENCE_BANDS["high"]:
        return THEME["healthy_fill"]
    if confidence >= CONFIDENCE_BANDS["moderate"]:
        return THEME["attention_fill"]
    return THEME["critical_fill"]


def get_disease_profile(disease_name: str) -> dict:
    """Return educational disease information for the result screen."""
    fragment = get_condition_fragment(disease_name)
    normalized = fragment.replace(" ", "_")

    for keywords, profile in DISEASE_INFO_RULES:
        if any(keyword in normalized for keyword in keywords):
            return profile

    return {
        "description": "The model detected a trained disease class, but a detailed knowledge entry has not been added for this exact label yet.",
        "symptoms": "Look for unusual spots, discoloration, texture changes, curling, or damaged tissue on the leaf surface.",
        "treatment": "Keep the plant under observation, isolate it if symptoms spread, and consider follow-up review with clearer images.",
        "next_steps": [
            "Retake a clear close-up image if needed.",
            "Watch for symptom changes on nearby leaves.",
            "Use routine plant care and monitoring.",
        ],
    }


def build_top_predictions(probabilities: np.ndarray, class_names: list[str]) -> list[dict]:
    """Return the top-N predictions from a probability vector."""
    if probabilities.size == 0 or not class_names:
        return []

    max_items = min(TOP_PREDICTION_COUNT, probabilities.size, len(class_names))
    top_indices = np.argsort(probabilities)[::-1][:max_items]
    top_predictions = []

    for rank, index in enumerate(top_indices, start=1):
        confidence = float(probabilities[index])
        raw_name = class_names[index]
        top_predictions.append(
            {
                "rank": rank,
                "class_name": raw_name,
                "display_name": format_class_name(raw_name),
                "confidence": confidence,
                "confidence_display": format_percent(confidence),
                "level": get_confidence_level(confidence),
            }
        )

    return top_predictions


def estimate_health_score(disease_name: str, confidence: float) -> tuple[int, str, str]:
    """Convert a diagnosis into a simple visual plant health score."""
    fragment = get_condition_fragment(disease_name)

    if "healthy" in fragment:
        score = min(99, 90 + int(confidence * 8))
    else:
        severity_base = 58
        if any(token in fragment for token in ("virus", "curl", "mosaic", "greening")):
            severity_base = 32
        elif any(token in fragment for token in ("late_blight", "early_blight", "black_rot", "rot")):
            severity_base = 38
        elif any(token in fragment for token in ("rust", "mold", "leaf_blight", "leaf_scorch")):
            severity_base = 46
        elif any(token in fragment for token in ("spot", "mites", "mildew", "scab")):
            severity_base = 56

        score = max(18, min(78, severity_base - int(confidence * 10)))

    if score >= 85:
        return score, "Strong", THEME["healthy_fill"]
    if score >= 60:
        return score, "Stable", THEME["attention_fill"]
    if score >= 40:
        return score, "At Risk", "#F97316"
    return score, "Critical", THEME["critical_fill"]


def build_interpretation(disease_name: str, confidence: float) -> str:
    """Create a concise explanation for the diagnosis report."""
    display_name = format_class_name(disease_name)
    level = get_confidence_level(confidence).lower()

    if "healthy" in get_condition_fragment(disease_name):
        return (
            f"The AI model found the strongest match with {display_name}. "
            f"This appears to be a {level}-risk result, which suggests the leaf does not show major visible disease patterns."
        )

    return (
        f"The AI model matched the image most strongly with {display_name}. "
        f"This is a {level}-confidence diagnosis based on learned visual patterns such as spots, lesions, discoloration, or texture changes."
    )


def load_model():
    """Load and cache the TensorFlow/Keras model safely."""
    global _MODEL_CACHE
    if _MODEL_CACHE is None:
        resolved_path = MODEL_PATH.resolve()
        print(f"[Model] Loading model from: {resolved_path}")
        if not MODEL_PATH.exists():
            raise FileNotFoundError(
                "Model file not found.\n"
                f"Resolved path: {resolved_path}\n"
                "Expected location: outputs/model_baseline.h5 (project root)."
            )
        # Inference-only app: skip compilation to avoid unused training metrics warnings.
        _MODEL_CACHE = tf.keras.models.load_model(MODEL_PATH, compile=False)
    return _MODEL_CACHE


def predict_disease(image_path: str) -> dict:
    """Run model inference on the selected image.

    Args:
        image_path: Path to the selected image file.

    Returns:
        A dictionary with prediction results or an error message.
    """
    try:
        if not image_path or not Path(image_path).is_file():
            raise FileNotFoundError("No valid image file selected.")

        if not CLASS_NAMES:
            reason = _CLASS_NAMES_ERROR or "CLASS_NAMES is empty or not configured."
            raise ValueError(reason)

        if not PIL_AVAILABLE:
            raise ImportError("Pillow is required to load images.")

        model = load_model()

        # Load and preprocess the image
        _, image_array = load_image_for_inference(image_path)

        # Run prediction
        preds = model.predict(image_array, verbose=0)
        probabilities = np.asarray(preds[0], dtype=np.float32)
        top_predictions = build_top_predictions(probabilities, CLASS_NAMES)
        pred_index = int(np.argmax(probabilities))
        confidence = float(np.max(probabilities))

        # IMPORTANT:
        # A classifier will always output a class, even for unrelated images.
        # This is why we apply a confidence threshold: if the model is not
        # confident enough, we show a professional fallback instead of a
        # potentially misleading diagnosis.
        if confidence < CONFIDENCE_THRESHOLD:
            return build_fallback_result(
                reason=(
                    f"Low confidence ({confidence:.4f}) below threshold "
                    f"({CONFIDENCE_THRESHOLD:.2f})."
                ),
                image_path=image_path,
                title="Analysis Unavailable",
                message=(
                    "The uploaded image could not be analyzed confidently. "
                    "Please upload a clear image of a single plant leaf."
                ),
            )

        if pred_index >= len(CLASS_NAMES):
            raise ValueError("Predicted class index is out of range.")

        disease_name = CLASS_NAMES[pred_index]

        # If the model explicitly predicts "non_leaf", treat it as an invalid image.
        # This avoids showing a disease result for personal photos or unrelated images.
        if disease_name.lower() == NON_LEAF_LABEL:
            return build_fallback_result(
                reason="Predicted class is non_leaf.",
                image_path=image_path,
                title="Analysis Unavailable",
                message=(
                    "The uploaded image does not appear to be a plant leaf. "
                    "Please upload a clear image of a single plant leaf."
                ),
            )

        health_status = "Healthy" if "healthy" in disease_name.lower() else "Needs Attention"
        advice = get_advice_for_class(disease_name)
        disease_profile = get_disease_profile(disease_name)
        health_score, health_score_label, health_score_color = estimate_health_score(
            disease_name, confidence
        )

        return {
            "is_error": False,
            "disease_name": disease_name,
            "display_name": format_class_name(disease_name),
            "predicted_index": pred_index,
            # Keep the raw numeric confidence for logic and debugging
            "confidence_value": confidence,
            # Use a professional, user-friendly display string in the UI
            "confidence_display": format_confidence(confidence),
            "health_status": health_status,
            "health_score": health_score,
            "health_score_label": health_score_label,
            "health_score_color": health_score_color,
            "advice": advice,
            "interpretation": build_interpretation(disease_name, confidence),
            "top_predictions": top_predictions,
            "disease_info": disease_profile,
            "next_steps": list(disease_profile.get("next_steps", []))[:3],
            "image_source": image_path,
        }
    except Exception as exc:
        # Return a safe, user-friendly error result
        return build_fallback_result(str(exc), image_path)


def get_advice_for_class(disease_name: str) -> str:
    """Generate simple advice text based on the predicted class."""
    profile = get_disease_profile(disease_name)
    return str(profile.get("treatment", "Monitor the plant and consider basic treatment or expert advice."))


def build_history_entry(result: dict) -> dict:
    """Convert a result dictionary into a compact history entry."""
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    image_source = str(result.get("image_source", ""))
    image_name = Path(image_source).name if image_source else "Unknown image"

    return {
        "id": datetime.now().strftime("%Y%m%d%H%M%S%f"),
        "timestamp": timestamp,
        "image_filename": image_name,
        "predicted_class": str(result.get("display_name", result.get("disease_name", "-"))),
        "confidence": str(result.get("confidence_display", "-")),
        "confidence_value": float(result.get("confidence_value", 0.0)),
        "health_status": str(result.get("health_status", "-")),
        "top_predictions": list(result.get("top_predictions", [])),
        "result": result,
    }


def build_report_text(result: dict) -> str:
    """Create a professional text report for export."""
    exported_at = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    image_source = str(result.get("image_source", ""))
    image_name = Path(image_source).name if image_source else "Unknown image"
    top_predictions = list(result.get("top_predictions", []))
    disease_info = dict(result.get("disease_info", {}))
    next_steps = list(result.get("next_steps", []))

    lines = [
        f"{APP_TITLE} - Diagnosis Report",
        "=" * 64,
        f"Exported At: {exported_at}",
        f"Image File: {image_name}",
        f"Predicted Class: {result.get('display_name', result.get('disease_name', '-'))}",
        f"Confidence: {result.get('confidence_display', '-')}",
        f"Health Status: {result.get('health_status', '-')}",
        f"Health Score: {result.get('health_score', '-')}/100 - {result.get('health_score_label', '-')}",
        "",
        "Top 3 Predictions",
        "-" * 64,
    ]

    if top_predictions:
        for item in top_predictions:
            lines.append(
                f"{item.get('rank', '-')}. {item.get('display_name', '-')} - {item.get('confidence_display', '-')}"
            )
    else:
        lines.append("No ranked predictions were available.")

    lines.extend(
        [
            "",
            "Interpretation",
            "-" * 64,
            str(result.get("interpretation", "-")),
            "",
            "Disease Information",
            "-" * 64,
            f"Description: {disease_info.get('description', '-')}",
            f"Common Symptoms: {disease_info.get('symptoms', '-')}",
            f"General Treatment: {disease_info.get('treatment', '-')}",
            "",
            "Recommended Advice",
            "-" * 64,
            str(result.get("advice", "-")),
            "",
            "What To Do Next",
            "-" * 64,
        ]
    )

    if next_steps:
        for index, step in enumerate(next_steps, start=1):
            lines.append(f"{index}. {step}")
    else:
        lines.append("No follow-up guidance was available.")

    return "\n".join(lines) + "\n"


def load_image_for_inference(image_path: str) -> tuple[Image.Image, np.ndarray]:
    """Load an RGB image and prepare a normalized model input batch."""
    image = Image.open(image_path).convert("RGB")
    resized = image.resize(IMG_SIZE)
    image_array = np.asarray(resized, dtype=np.float32) / 255.0
    image_batch = np.expand_dims(image_array, axis=0)
    return image, image_batch


# -----------------------------
# UI helpers
# -----------------------------

def build_page_header(parent, title: str, subtitle: str, kicker: str = "") -> tk.Frame:
    """Create a consistent, modern page header with a kicker, title, and subtitle."""
    frame = tk.Frame(parent, bg=THEME["bg"])
    frame.columnconfigure(0, weight=1)

    if kicker:
        tk.Label(
            frame,
            text=kicker.upper(),
            font=FONTS["kicker"],
            bg=THEME["bg"],
            fg=THEME["accent"],
        ).pack(anchor="w")

    tk.Label(
        frame,
        text=title,
        font=FONTS["page_title"],
        bg=THEME["bg"],
        fg=THEME["text"],
        justify="left",
        anchor="w",
    ).pack(anchor="w", pady=(6, 0))

    tk.Label(
        frame,
        text=subtitle,
        font=FONTS["subtitle"],
        bg=THEME["bg"],
        fg=THEME["muted"],
        wraplength=LAYOUT["text_wrap"],
        justify="left",
        anchor="w",
    ).pack(anchor="w", pady=(8, 0))

    # Accent line to reinforce section hierarchy and improve visibility.
    tk.Frame(frame, bg=THEME["accent"], height=3, width=72).pack(anchor="w", pady=(10, 0))

    return frame


def build_chip(parent, text: str, bg: str | None = None, fg: str | None = None) -> tk.Label:
    """Create a small, premium-looking badge for status or metadata."""
    return tk.Label(
        parent,
        text=text,
        font=FONTS["chip"],
        bg=bg or THEME["chip_bg"],
        fg=fg or THEME["chip_fg"],
        bd=0,
        relief="flat",
        highlightthickness=1,
        highlightbackground=THEME["chip_border"],
        padx=10,
        pady=4,
    )


def build_bullet_list(parent, items: list[str], *, wraplength: int, bg: str, fg: str) -> list[tk.Label]:
    """Create a reusable bullet list for cards and tips."""
    labels = []
    for item in items:
        label = tk.Label(
            parent,
            text=f"- {item}",
            font=FONTS["body"],
            bg=bg,
            fg=fg,
            wraplength=wraplength,
            justify="left",
            anchor="w",
        )
        label.pack(fill="x", anchor="w", pady=(0, 4))
        labels.append(label)
    return labels


class PrimaryButton(tk.Button):
    def __init__(self, parent, text, command, width=None):
        self.default_bg = THEME["primary"]
        self.hover_bg = THEME["primary_hover"]
        super().__init__(
            parent,
            text=text,
            command=command,
            font=FONTS["button"],
            bg=self.default_bg,
            fg="white",
            activebackground=self.hover_bg,
            activeforeground="white",
            relief="flat",
            bd=0,
            highlightthickness=0,
            padx=20,
            pady=12,
            cursor="hand2",
        )
        if width:
            self.config(width=width)
        self.bind("<Enter>", self._on_enter)
        self.bind("<Leave>", self._on_leave)

    def _on_enter(self, _event):
        self.config(bg=self.hover_bg)

    def _on_leave(self, _event):
        self.config(bg=self.default_bg)


class SecondaryButton(tk.Button):
    def __init__(self, parent, text, command, width=None):
        self.default_bg = THEME["secondary"]
        self.hover_bg = THEME["secondary_hover"]
        super().__init__(
            parent,
            text=text,
            command=command,
            font=FONTS["button_secondary"],
            bg=self.default_bg,
            fg=THEME["text"],
            activebackground=self.hover_bg,
            activeforeground=THEME["text"],
            relief="flat",
            bd=0,
            highlightbackground=THEME["border"],
            highlightthickness=1,
            padx=18,
            pady=10,
            cursor="hand2",
        )
        if width:
            self.config(width=width)
        self.bind("<Enter>", self._on_enter)
        self.bind("<Leave>", self._on_leave)

    def _on_enter(self, _event):
        self.config(bg=self.hover_bg)

    def _on_leave(self, _event):
        self.config(bg=self.default_bg)


class AppBarButton(tk.Button):
    """Compact button for navigation actions in the dark app header."""

    def __init__(self, parent, text, command):
        self.default_bg = "#172033"
        self.hover_bg = "#22304A"
        super().__init__(
            parent,
            text=text,
            command=command,
            font=FONTS["button_secondary"],
            bg=self.default_bg,
            fg=THEME["appbar_text"],
            activebackground=self.hover_bg,
            activeforeground=THEME["appbar_text"],
            relief="flat",
            bd=0,
            highlightthickness=0,
            padx=14,
            pady=7,
            cursor="hand2",
        )
        self.bind("<Enter>", self._on_enter)
        self.bind("<Leave>", self._on_leave)

    def _on_enter(self, _event):
        self.config(bg=self.hover_bg)

    def _on_leave(self, _event):
        self.config(bg=self.default_bg)


class Card(tk.Frame):
    def __init__(self, parent, pad=None, bg=None):
        pad_value = LAYOUT["card_pad"] if pad is None else pad
        super().__init__(
            parent,
            bg=bg or THEME["surface"],
            highlightbackground=THEME["border_strong"],
            highlightcolor=THEME["border_strong"],
            highlightthickness=1,
            relief="flat",
            padx=pad_value,
            pady=pad_value,
            bd=0,
        )


class MeterBar(tk.Frame):
    """Canvas-based progress bar used for metrics and confidence visuals."""

    def __init__(
        self,
        parent,
        title: str,
        *,
        value: float = 0.0,
        value_text: str = "",
        fill: str | None = None,
        bg: str | None = None,
        height: int = 12,
    ):
        super().__init__(parent, bg=bg or parent.cget("bg"))
        self.fill = fill or THEME["metric_fill"]
        self.track = THEME["metric_track"]
        self.value = max(0.0, min(100.0, value))
        self.height = height

        header = tk.Frame(self, bg=self.cget("bg"))
        header.pack(fill="x")
        self.title_label = tk.Label(
            header,
            text=title,
            font=FONTS["body_small"],
            bg=self.cget("bg"),
            fg=THEME["muted"],
            anchor="w",
        )
        self.title_label.pack(side="left")
        self.value_label = tk.Label(
            header,
            text=value_text,
            font=FONTS["body_small"],
            bg=self.cget("bg"),
            fg=THEME["text"],
            anchor="e",
        )
        self.value_label.pack(side="right")

        self.canvas = tk.Canvas(
            self,
            height=self.height,
            bg=self.cget("bg"),
            highlightthickness=0,
            bd=0,
            relief="flat",
        )
        self.canvas.pack(fill="x", pady=(6, 0))
        self.canvas.bind("<Configure>", self._redraw)

    def set_value(self, value: float, *, value_text: str = "", fill: str | None = None):
        self.value = max(0.0, min(100.0, value))
        if value_text:
            self.value_label.config(text=value_text)
        if fill:
            self.fill = fill
        self._redraw()

    def _redraw(self, _event=None):
        width = max(10, self.canvas.winfo_width())
        self.canvas.delete("all")
        self.canvas.create_rectangle(0, 0, width, self.height, fill=self.track, outline=self.track)
        fill_width = max(0, int(width * (self.value / 100.0)))
        self.canvas.create_rectangle(0, 0, fill_width, self.height, fill=self.fill, outline=self.fill)


class PredictionRow(tk.Frame):
    """Single row for the top prediction ranking list."""

    def __init__(self, parent):
        super().__init__(parent, bg=parent.cget("bg"))
        self.rank_label = tk.Label(
            self,
            text="1",
            font=FONTS["chip"],
            bg=THEME["primary_soft"],
            fg=THEME["primary"],
            padx=8,
            pady=4,
            width=3,
        )
        self.rank_label.grid(row=0, column=0, rowspan=2, sticky="n")

        self.name_label = tk.Label(
            self,
            text="-",
            font=FONTS["body"],
            bg=self.cget("bg"),
            fg=THEME["text"],
            justify="left",
            anchor="w",
            wraplength=230,
        )
        self.name_label.grid(row=0, column=1, sticky="ew", padx=(10, 10))

        self.score_label = tk.Label(
            self,
            text="-",
            font=FONTS["body_small"],
            bg=self.cget("bg"),
            fg=THEME["muted"],
            anchor="e",
        )
        self.score_label.grid(row=0, column=2, sticky="e")

        self.bar = MeterBar(self, "", bg=self.cget("bg"), value=0.0, value_text="", height=10)
        self.bar.title_label.master.pack_forget()
        self.bar.grid(row=1, column=1, columnspan=2, sticky="ew", padx=(10, 0), pady=(5, 0))
        self.columnconfigure(1, weight=1)

    def update_row(self, rank: int, name: str, confidence: float):
        self.rank_label.config(text=str(rank))
        self.name_label.config(text=name)
        self.score_label.config(text=format_percent(confidence))
        self.bar.set_value(confidence * 100.0, fill=get_confidence_color(confidence))


def get_capture_path() -> Path:
    """Generate a clean file path for a captured camera image."""
    CAPTURE_DIR.mkdir(parents=True, exist_ok=True)
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    return CAPTURE_DIR / f"capture_{timestamp}.jpg"


def capture_image_from_camera() -> tuple[str, str]:
    """Open the webcam and capture a single frame.

    Returns:
        (image_path, error_message)
        - image_path is an empty string if capture was canceled.
        - error_message is empty if everything worked.
    """
    if not OPENCV_AVAILABLE:
        return "", "OpenCV is not installed. Install with: pip install opencv-python"

    cap = cv2.VideoCapture(0)
    if not cap.isOpened():
        return "", "No camera was detected or the camera is unavailable."

    window_title = "Capture Image - Press SPACE to capture | ESC to cancel"
    print("[Camera] Starting live preview. Press SPACE to capture, ESC to cancel.")

    saved_path = ""
    error_message = ""

    try:
        while True:
            ret, frame = cap.read()
            if not ret:
                error_message = "Unable to read from the camera."
                break

            # Display clear instructions on the live preview.
            cv2.putText(
                frame,
                "Press SPACE to capture | ESC to cancel",
                (10, 30),
                cv2.FONT_HERSHEY_SIMPLEX,
                0.7,
                (255, 255, 255),
                2,
                cv2.LINE_AA,
            )

            cv2.imshow(window_title, frame)
            key = cv2.waitKey(1) & 0xFF

            if key == 27:  # ESC
                print("[Camera] Capture canceled by user.")
                break
            if key == 32:  # SPACE
                capture_path = get_capture_path()
                if cv2.imwrite(str(capture_path), frame):
                    saved_path = str(capture_path)
                    print(f"[Camera] Captured image saved to: {saved_path}")
                else:
                    error_message = "Failed to save the captured image."
                break
    finally:
        cap.release()
        cv2.destroyAllWindows()

    if error_message:
        print(f"[Camera] Error: {error_message}")
        return "", error_message

    return saved_path, ""


class BaseScreen(tk.Frame):
    def __init__(self, parent, controller: "App", center_vertically: bool = False):
        super().__init__(parent, bg=THEME["bg"])
        self.controller = controller

        self.body = tk.Frame(self, bg=THEME["bg"])
        self.body.pack(fill="both", expand=True)
        self.body.columnconfigure(0, weight=1)
        if center_vertically:
            # Center content between header and footer.
            self.body.rowconfigure(0, weight=1)
            self.body.rowconfigure(2, weight=1)
            content_row = 1
            self.body.rowconfigure(content_row, weight=0)
        else:
            # Keep content aligned to the top of the body area.
            content_row = 0
            self.body.rowconfigure(content_row, weight=1)

        # NOTE:
        # Do NOT disable geometry propagation here. A previous version used
        # grid_propagate(False) with no explicit height, which collapsed this
        # frame's height to ~0 and resulted in a blank window.

        # Centered page container: keeps content at a controlled max width.
        self.page = tk.Frame(self.body, bg=THEME["bg"])
        self.page.grid(row=content_row, column=0, sticky="nsew")
        self.page.rowconfigure(0, weight=1)
        self.page.columnconfigure(0, weight=1)
        self.page.columnconfigure(1, weight=0, minsize=LAYOUT["content_width"])
        self.page.columnconfigure(2, weight=1)

        self.content = tk.Frame(self.page, bg=THEME["bg"])
        self.content.grid(
            row=0,
            column=1,
            padx=LAYOUT["page_pad_x"],
            pady=LAYOUT["page_pad_y"],
            sticky="nsew",
        )
        self.content.columnconfigure(0, weight=1)

    def on_show(self):
        """Optional lifecycle hook called when a screen is shown."""

    def on_hide(self):
        """Optional lifecycle hook called before a screen is hidden."""


# -----------------------------
# Main application
# -----------------------------

class App(tk.Tk):
    def __init__(self):
        super().__init__()

        self.title("Indoor Plant Disease Detection - Edge AI")
        # Desktop-friendly window size (adaptive to the user's screen)
        screen_w = self.winfo_screenwidth()
        screen_h = self.winfo_screenheight()
        start_w = int(screen_w * 0.84)
        start_h = int(screen_h * 0.86)
        # Keep a sensible minimum size for readability
        start_w = max(start_w, 980)
        start_h = max(start_h, 680)
        x = (screen_w - start_w) // 2
        y = (screen_h - start_h) // 2
        self.geometry(f"{start_w}x{start_h}+{x}+{y}")
        self.minsize(980, 680)
        self.configure(bg=THEME["bg"])
        self._setup_progress_styles()

        # Shared app state
        self.selected_image_path = ""
        self.prediction_result = {}
        self.current_frame_name = ""
        self.history_entries: list[dict] = []
        self.current_history_entry_id = ""

        # Shared layout: header (top), body (middle), footer (bottom).
        # Use grid to guarantee header/footer remain visible.
        self.grid_rowconfigure(0, weight=0)
        self.grid_rowconfigure(1, weight=1)
        self.grid_rowconfigure(2, weight=0)
        self.grid_columnconfigure(0, weight=1)

        # Shared header (visible on all screens)
        appbar = tk.Frame(
            self,
            bg=THEME["appbar_bg"],
            highlightbackground=THEME["border"],
            highlightthickness=1,
        )
        appbar.grid(row=0, column=0, sticky="ew")
        appbar.columnconfigure(0, weight=1)
        appbar.columnconfigure(1, weight=0)

        brand_block = tk.Frame(appbar, bg=THEME["appbar_bg"])
        brand_block.grid(
            row=0,
            column=0,
            sticky="w",
            padx=LAYOUT["appbar_pad_x"],
            pady=LAYOUT["appbar_pad_y"],
        )

        tk.Label(
            brand_block,
            text=APP_TITLE,
            font=FONTS["app_brand"],
            bg=THEME["appbar_bg"],
            fg=THEME["appbar_text"],
        ).pack(anchor="w")

        tk.Label(
            brand_block,
            text="Edge AI - Private on-device analysis",
            font=FONTS["app_tagline"],
            bg=THEME["appbar_bg"],
            fg=THEME["appbar_muted"],
        ).pack(anchor="w")

        meta_block = tk.Frame(appbar, bg=THEME["appbar_bg"])
        meta_block.grid(
            row=0,
            column=1,
            sticky="e",
            padx=LAYOUT["appbar_pad_x"],
            pady=LAYOUT["appbar_pad_y"],
        )

        build_chip(meta_block, "Student Edition", bg="#1E293B", fg="#E2E8F0").pack(
            side="right",
            padx=(0, 8),
        )
        build_chip(meta_block, "Offline Ready", bg="#0B3B5F", fg="#E0F2FE").pack(
            side="right", padx=(0, 8)
        )
        AppBarButton(
            meta_block,
            text="History",
            command=lambda: self.show_frame("HistoryScreen"),
        ).pack(side="right", padx=(0, 10))

        # Main body area: centered screen content lives here (between header/footer).
        self.body_area = tk.Frame(self, bg=THEME["bg"])
        self.body_area.grid(row=1, column=0, sticky="nsew")
        self.body_area.rowconfigure(0, weight=1)
        self.body_area.columnconfigure(0, weight=1)

        # A simple container that holds all screens (no scrolling).
        container = tk.Frame(self.body_area, bg=THEME["bg"])
        container.grid(row=0, column=0, sticky="nsew")
        container.rowconfigure(0, weight=1)
        container.columnconfigure(0, weight=1)

        # Shared footer (visible on all screens)
        footer = tk.Frame(
            self,
            bg=THEME["footer_bg"],
            highlightbackground=THEME["border"],
            highlightthickness=1,
        )
        footer.grid(row=2, column=0, sticky="ew")
        footer.columnconfigure(0, weight=1)
        footer.columnconfigure(1, weight=0)

        footer_left = tk.Frame(footer, bg=THEME["footer_bg"])
        footer_left.grid(
            row=0,
            column=0,
            sticky="w",
            padx=LAYOUT["appbar_pad_x"],
            pady=(6, 6),
        )
        tk.Label(
            footer_left,
            text=APP_TITLE,
            font=FONTS["app_small"],
            bg=THEME["footer_bg"],
            fg=THEME["footer_text"],
        ).pack(anchor="w")
        tk.Label(
            footer_left,
            text="AI-powered plant diagnosis - Offline ready",
            font=FONTS["body_small"],
            bg=THEME["footer_bg"],
            fg=THEME["footer_muted"],
        ).pack(anchor="w")

        tk.Label(
            footer,
            text="Student Edition",
            font=FONTS["body_small"],
            bg=THEME["footer_bg"],
            fg=THEME["footer_muted"],
        ).grid(
            row=0,
            column=1,
            sticky="e",
            padx=LAYOUT["appbar_pad_x"],
            pady=(6, 6),
        )

        # Store frames in a dictionary for easy navigation
        self.frames = {}
        print("[UI] Initializing screens...")
        for FrameClass in (
            WelcomeScreen,
            HomeScreen,
            PreviewScreen,
            AnalysisScreen,
            ResultScreen,
            HistoryScreen,
        ):
            try:
                frame = FrameClass(parent=container, controller=self)
            except Exception as exc:
                print(f"[UI] Failed to create {FrameClass.__name__}: {exc}")
                raise
            self.frames[FrameClass.__name__] = frame
            frame.grid(row=0, column=0, sticky="nsew")

        self.load_history()
        self.show_frame("WelcomeScreen")

    def show_frame(self, name: str):
        """Raise the selected frame to the top and let it refresh itself."""
        print(f"[UI] Showing screen: {name}")
        previous = self.frames.get(self.current_frame_name)
        if previous is not None and hasattr(previous, "on_hide"):
            previous.on_hide()
        frame = self.frames[name]
        frame.tkraise()
        self.current_frame_name = name
        if hasattr(frame, "on_show"):
            frame.on_show()

    def set_image_path(self, image_path: str):
        """Set the current image path for preview and prediction."""
        self.selected_image_path = image_path
        # Clear previous prediction when a new image is chosen
        self.prediction_result = {}

    def run_prediction(self):
        """Run prediction and store the result."""
        self.prediction_result = predict_disease(self.selected_image_path)

    def _setup_progress_styles(self):
        """Configure ttk styles used by analysis progress indicators."""
        style = ttk.Style(self)
        try:
            style.theme_use("clam")
        except tk.TclError:
            pass
        style.configure(
            "Analysis.Horizontal.TProgressbar",
            troughcolor=THEME["secondary"],
            background=THEME["primary"],
            bordercolor=THEME["secondary"],
            lightcolor=THEME["primary"],
            darkcolor=THEME["primary"],
            thickness=14,
        )

    def load_history(self):
        """Load persisted scan history from local JSON if available."""
        if not HISTORY_FILE.exists():
            self.history_entries = []
            return

        try:
            data = json.loads(HISTORY_FILE.read_text(encoding="utf-8"))
            if isinstance(data, list):
                self.history_entries = data[:MAX_HISTORY_ENTRIES]
            else:
                self.history_entries = []
        except Exception as exc:
            print(f"[History] Warning: could not load history file: {exc}")
            self.history_entries = []

    def save_history(self):
        """Persist scan history to local JSON storage."""
        try:
            HISTORY_FILE.parent.mkdir(parents=True, exist_ok=True)
            HISTORY_FILE.write_text(
                json.dumps(self.history_entries[:MAX_HISTORY_ENTRIES], indent=2),
                encoding="utf-8",
            )
        except Exception as exc:
            print(f"[History] Warning: could not save history file: {exc}")

    def add_history_entry(self, result: dict):
        """Store a successful analysis in memory and on disk."""
        if not result or bool(result.get("is_error")):
            return

        entry = build_history_entry(result)
        self.history_entries.insert(0, entry)
        self.history_entries = self.history_entries[:MAX_HISTORY_ENTRIES]
        self.current_history_entry_id = entry["id"]
        self.save_history()

    def open_history_entry(self, entry_id: str):
        """Load a previous analysis entry back into the result screen."""
        for entry in self.history_entries:
            if entry.get("id") == entry_id:
                self.prediction_result = dict(entry.get("result", {}))
                self.selected_image_path = str(
                    self.prediction_result.get("image_source", self.selected_image_path)
                )
                self.current_history_entry_id = entry_id
                self.show_frame("ResultScreen")
                return
        messagebox.showwarning(
            "History Entry Missing",
            "The selected history entry could not be opened.",
        )

    def export_current_report(self):
        """Export the current diagnosis result to a readable text report."""
        result = self.prediction_result or {}
        if not result or bool(result.get("is_error")):
            messagebox.showinfo(
                "Export Unavailable",
                "Only successful diagnosis results can be exported.",
            )
            return

        try:
            REPORTS_DIR.mkdir(parents=True, exist_ok=True)
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            image_name = Path(str(result.get("image_source", "report"))).stem or "report"
            safe_name = re.sub(r"[^A-Za-z0-9_-]+", "_", image_name).strip("_") or "report"
            report_path = REPORTS_DIR / f"{safe_name}_{timestamp}.txt"
            report_path.write_text(build_report_text(result), encoding="utf-8")
            messagebox.showinfo(
                "Report Exported",
                f"Diagnosis report saved successfully.\n\n{report_path}",
            )
        except Exception as exc:
            print(f"[Report] Export failed: {exc}")
            messagebox.showerror(
                "Export Failed",
                "The diagnosis report could not be exported. Please try again.",
            )


# -----------------------------
# Screens
# -----------------------------

class WelcomeScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        # Keep the welcome content centered for a balanced hero layout.
        super().__init__(parent, controller, center_vertically=True)

        hero_row = tk.Frame(self.content, bg=THEME["bg"])
        # Keep the hero area sized to its content (avoid vertical stretching).
        hero_row.grid(row=0, column=0, sticky="ew")
        hero_row.columnconfigure(0, weight=3)
        hero_row.columnconfigure(1, weight=2)

        hero = Card(hero_row, pad=32, bg=THEME["hero_bg"])
        hero.grid(row=0, column=0, sticky="ew", padx=(0, 14))
        hero.columnconfigure(0, weight=1)

        tk.Label(
            hero,
            text="AI Plant Diagnostics",
            font=FONTS["kicker"],
            bg=THEME["hero_bg"],
            fg=THEME["accent"],
        ).pack(anchor="w")

        tk.Label(
            hero,
            text=APP_TITLE,
            font=FONTS["hero_title"],
            bg=THEME["hero_bg"],
            fg=THEME["text"],
            justify="left",
            anchor="w",
            wraplength=LAYOUT["text_wrap_narrow"],
        ).pack(anchor="w", pady=(10, 12))

        tk.Label(
            hero,
            text=(
                "A premium desktop experience for fast, accurate, and private "
                "plant disease detection. Built for students, designed to impress in demos."
            ),
            font=FONTS["hero_subtitle"],
            bg=THEME["hero_bg"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        ).pack(anchor="w", pady=(0, 16))

        chip_row = tk.Frame(hero, bg=THEME["hero_bg"])
        chip_row.pack(anchor="w", pady=(0, 18))
        build_chip(chip_row, "On-device AI").pack(side="left", padx=(0, 8))
        build_chip(chip_row, "Top-3 ranking").pack(side="left", padx=(0, 8))
        build_chip(chip_row, "Camera + upload").pack(side="left", padx=(0, 8))
        build_chip(chip_row, "Private by design").pack(side="left")

        action_row = tk.Frame(hero, bg=THEME["hero_bg"])
        action_row.pack(anchor="w", pady=(0, 12))
        action_row.columnconfigure(0, weight=0)
        action_row.columnconfigure(1, weight=0)

        PrimaryButton(
            action_row,
            text="Start Diagnosis",
            command=lambda: controller.show_frame("HomeScreen"),
            width=18,
        ).grid(row=0, column=0, padx=(0, 10), sticky="w")

        SecondaryButton(
            action_row,
            text="View Scan History",
            command=lambda: controller.show_frame("HistoryScreen"),
            width=18,
        ).grid(row=0, column=1, sticky="w")

        tk.Label(
            hero,
            text="No account required. Your images stay on this device.",
            font=FONTS["body"],
            bg=THEME["hero_bg"],
            fg=THEME["muted"],
            justify="left",
            anchor="w",
        ).pack(anchor="w")

        info_stack = tk.Frame(hero_row, bg=THEME["bg"])
        info_stack.grid(row=0, column=1, sticky="ew")
        info_stack.columnconfigure(0, weight=1)

        benefits = Card(info_stack)
        benefits.grid(row=0, column=0, sticky="ew")
        benefits.columnconfigure(0, weight=1)

        tk.Label(
            benefits,
            text="What you get",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        benefits_list = [
            "Premium diagnosis reports with staged AI loading.",
            "Professional confidence scoring with visual bars.",
            "Support for invalid/non-leaf images.",
            "Educational disease information for viva demos.",
        ]
        for item in benefits_list:
            tk.Label(
                benefits,
                text=f"- {item}",
                font=FONTS["body"],
                bg=THEME["surface"],
                fg=THEME["muted"],
                justify="left",
                anchor="w",
                wraplength=LAYOUT["text_wrap_side"],
            ).pack(fill="x", anchor="w", pady=(0, 4))

        steps = Card(info_stack)
        steps.grid(row=1, column=0, sticky="ew", pady=(16, 0))
        steps.columnconfigure(0, weight=1)

        tk.Label(
            steps,
            text="Three-step workflow",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        for step in [
            "Upload a clear photo of one leaf.",
            "Preview and confirm the image.",
            "Watch the AI analysis sequence and review the report.",
        ]:
            tk.Label(
                steps,
                text=f"- {step}",
                font=FONTS["body"],
                bg=THEME["surface"],
                fg=THEME["muted"],
                justify="left",
                anchor="w",
                wraplength=LAYOUT["text_wrap_side"],
            ).pack(fill="x", anchor="w", pady=(0, 4))


class HomeScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        # Keep the start diagnosis content vertically balanced like Welcome.
        super().__init__(parent, controller, center_vertically=True)

        header = build_page_header(
            self.content,
            title="Start Diagnosis",
            subtitle="Upload or capture a clear leaf photo to launch the AI diagnosis workspace.",
            kicker="Diagnosis Workspace",
        )
        header.grid(row=0, column=0, sticky="ew")
        # Keep the main row sized to content so cards don't grow vertically.
        self.content.rowconfigure(1, weight=0)

        # Main desktop-friendly layout: upload actions + guidance panel
        main_row = tk.Frame(self.content, bg=THEME["bg"])
        main_row.grid(row=1, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        main_row.columnconfigure(0, weight=1, uniform="home_col")
        main_row.columnconfigure(1, weight=1, uniform="home_col")
        main_row.rowconfigure(0, weight=0)

        left_col = tk.Frame(main_row, bg=THEME["bg"])
        left_col.grid(row=0, column=0, sticky="new", padx=(0, 12))
        left_col.columnconfigure(0, weight=1)
        left_col.rowconfigure(0, weight=0)
        left_col.rowconfigure(1, weight=0)

        right_col = tk.Frame(main_row, bg=THEME["bg"])
        right_col.grid(row=0, column=1, sticky="new", padx=(12, 0))
        right_col.columnconfigure(0, weight=1)
        right_col.rowconfigure(0, weight=0)
        right_col.rowconfigure(1, weight=0)

        action_card = Card(left_col)
        action_card.grid(row=0, column=0, sticky="ew")
        action_card.columnconfigure(0, weight=1)

        tk.Label(
            action_card,
            text="Upload a leaf image",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 6))

        tk.Label(
            action_card,
            text="Choose a clear photo of a single leaf for the most accurate diagnosis.",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        ).pack(fill="x", pady=(0, 14))

        button_row = tk.Frame(action_card, bg=THEME["surface"])
        button_row.pack(fill="x", pady=(0, 2))
        button_row.columnconfigure(0, weight=1)
        button_row.columnconfigure(1, weight=1)

        upload_btn = PrimaryButton(
            button_row,
            text="Upload Image",
            command=self.upload_image,
        )
        upload_btn.grid(row=0, column=0, sticky="ew", padx=(0, 8))

        capture_btn = SecondaryButton(
            button_row,
            text="Capture Image",
            command=self.capture_image,
        )
        capture_btn.grid(row=0, column=1, sticky="ew", padx=(8, 0))

        guide_card = Card(right_col)
        guide_card.grid(row=0, column=0, sticky="ew")
        guide_card.columnconfigure(0, weight=1)

        tk.Label(
            guide_card,
            text="Capture guidelines",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 6))

        tips = [
            "Use a clear, well-lit image.",
            "Keep one leaf centered and in focus.",
            "Avoid shadows, glare, or clutter.",
            "Supported: JPG, PNG, JPEG, BMP.",
            "The app generates a premium AI report after analysis.",
        ]
        for tip in tips:
            tk.Label(
                guide_card,
                text=f"- {tip}",
                font=FONTS["body"],
                bg=THEME["surface"],
                fg=THEME["muted"],
                justify="left",
                wraplength=LAYOUT["text_wrap_side"],
                anchor="w",
            ).pack(fill="x", anchor="w", pady=(0, 3))

        status_card = Card(left_col)
        status_card.grid(row=1, column=0, sticky="ew", pady=(14, 0))
        status_card.columnconfigure(0, weight=1)

        tk.Label(
            status_card,
            text="Model readiness",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        self.class_count_label = tk.Label(
            status_card,
            text="Classes loaded: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            anchor="w",
        )
        self.class_count_label.pack(anchor="w")

        self.dataset_status_label = tk.Label(
            status_card,
            text="Dataset: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            anchor="w",
        )
        self.dataset_status_label.pack(anchor="w", pady=(4, 0))

        self.model_status_label = tk.Label(
            status_card,
            text="Model file: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            anchor="w",
        )
        self.model_status_label.pack(anchor="w", pady=(4, 0))

        tk.Label(
            status_card,
            text="Images are processed locally within the desktop app.",
            font=FONTS["body_small"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        ).pack(anchor="w", pady=(10, 0))

        flow_card = Card(right_col)
        flow_card.grid(row=1, column=0, sticky="ew", pady=(14, 0))
        flow_card.columnconfigure(0, weight=1)

        tk.Label(
            flow_card,
            text="What happens next",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        for step in [
            "Preview the image to confirm clarity.",
            "Run the staged AI analysis workflow.",
            "Review diagnosis, health score, and top-3 predictions.",
        ]:
            tk.Label(
                flow_card,
                text=f"- {step}",
                font=FONTS["body"],
                bg=THEME["surface"],
                fg=THEME["muted"],
                justify="left",
                wraplength=LAYOUT["text_wrap_side"],
                anchor="w",
            ).pack(fill="x", anchor="w", pady=(0, 3))

    def upload_image(self):
        """Open file dialog to select an image."""
        file_path = filedialog.askopenfilename(
            title="Select Leaf Image",
            filetypes=[
                ("Image Files", "*.png *.jpg *.jpeg *.bmp"),
                ("All Files", "*.*"),
            ],
        )
        if not file_path:
            return
        self.controller.set_image_path(file_path)
        self.controller.show_frame("PreviewScreen")

    def capture_image(self):
        """Capture an image using the device webcam."""
        image_path, error_message = capture_image_from_camera()

        if error_message:
            messagebox.showwarning(
                "Camera Unavailable",
                (
                    "We could not access the camera. "
                    "Please check that a webcam is connected and available."
                ),
            )
            print(f"[Camera] {error_message}")
            return

        if not image_path:
            # User canceled the capture window; no further action needed.
            return

        self.controller.set_image_path(image_path)
        self.controller.show_frame("PreviewScreen")

    def on_show(self):
        """Refresh model status indicators when returning to Home."""
        class_count = len(CLASS_NAMES)
        if class_count:
            self.class_count_label.config(text=f"Classes loaded: {class_count}")
            self.dataset_status_label.config(text="Dataset: ready")
        else:
            self.class_count_label.config(text="Classes loaded: unavailable")
            self.dataset_status_label.config(text="Dataset: missing or empty")

        if MODEL_PATH.exists():
            self.model_status_label.config(text="Model file: ready")
        else:
            self.model_status_label.config(text="Model file: missing")


class PreviewScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        super().__init__(parent, controller)
        self.preview_photo = None
        self._original_image = None

        self.header = build_page_header(
            self.content,
            title="Preview Image",
            subtitle="Confirm the selected image before running analysis.",
            kicker="Image Review",
        )
        self.header.grid(row=0, column=0, sticky="ew")
        self.content.rowconfigure(1, weight=1)

        preview_shell = tk.Frame(self.content, bg=THEME["bg"])
        preview_shell.grid(row=1, column=0, sticky="nsew", pady=(12, 0))
        preview_shell.rowconfigure(0, weight=1)
        preview_shell.columnconfigure(0, weight=1)

        self.preview_canvas = tk.Canvas(
            preview_shell,
            bg=THEME["bg"],
            highlightthickness=0,
            bd=0,
            relief="flat",
        )
        self.preview_canvas.grid(row=0, column=0, sticky="nsew")

        self.preview_scrollbar = tk.Scrollbar(
            preview_shell,
            orient="vertical",
            command=self.preview_canvas.yview,
        )
        self.preview_scrollbar.grid(row=0, column=1, sticky="ns", padx=(10, 0))
        self.preview_canvas.configure(yscrollcommand=self.preview_scrollbar.set)

        self.preview_body = tk.Frame(self.preview_canvas, bg=THEME["bg"])
        self.preview_body.columnconfigure(0, weight=1)
        self.preview_canvas_window = self.preview_canvas.create_window(
            (0, 0),
            window=self.preview_body,
            anchor="nw",
        )
        self.preview_body.bind("<Configure>", self._update_preview_scroll_region)
        self.preview_canvas.bind("<Configure>", self._sync_preview_scroll_width)
        self.preview_canvas.bind("<Enter>", self._bind_preview_mousewheel)
        self.preview_canvas.bind("<Leave>", self._unbind_preview_mousewheel)

        preview_card = Card(self.preview_body)
        preview_card.grid(row=0, column=0, sticky="ew")
        preview_card.columnconfigure(0, weight=1)

        self.preview_box = tk.Frame(
            preview_card,
            bg=THEME["surface_alt"],
            highlightbackground=THEME["border_strong"],
            highlightthickness=2,
            width=500,
            height=300,
        )
        self.preview_box.pack(fill="x", expand=False, pady=(0, 8))
        self.preview_box.pack_propagate(False)

        self.image_label = tk.Label(
            self.preview_box,
            text="",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            justify="center",
            anchor="center",
        )

        self.empty_state = tk.Frame(self.preview_box, bg=THEME["surface"])
        self.empty_title = tk.Label(
            self.empty_state,
            text="No image selected",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["muted"],
        )
        self.empty_title.pack(pady=(0, 6))

        self.empty_subtitle = tk.Label(
            self.empty_state,
            text="Upload a clear leaf photo to review it here before analysis.",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=320,
            justify="center",
        )
        self.empty_subtitle.pack()

        self.empty_state.pack(expand=True)

        self.preview_note = tk.Label(
            preview_card,
            text="Images are resized to 224x224 for analysis.",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        )
        self.preview_note.pack(fill="x")

        self.info_row = tk.Frame(self.preview_body, bg=THEME["bg"])
        self.info_row.grid(row=1, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        self.info_row.columnconfigure(0, weight=1)
        self.info_row.columnconfigure(1, weight=1)

        review_card = Card(self.info_row)
        review_card.grid(row=0, column=0, sticky="new", padx=(0, 12))
        review_card.columnconfigure(0, weight=1)

        tk.Label(
            review_card,
            text="Image Review",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        self.file_name_label = tk.Label(
            review_card,
            text="File name: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            justify="left",
            wraplength=LAYOUT["text_wrap_side"],
            anchor="w",
        )
        self.file_name_label.pack(fill="x", anchor="w")

        self.file_size_label = tk.Label(
            review_card,
            text="File size: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            justify="left",
            wraplength=LAYOUT["text_wrap_side"],
            anchor="w",
        )
        self.file_size_label.pack(fill="x", anchor="w")

        self.image_dim_label = tk.Label(
            review_card,
            text="Image size: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            justify="left",
            wraplength=LAYOUT["text_wrap_side"],
            anchor="w",
        )
        self.image_dim_label.pack(fill="x", anchor="w", pady=(0, 10))

        checklist_card = Card(self.info_row)
        checklist_card.grid(row=0, column=1, sticky="new", padx=(12, 0))
        checklist_card.columnconfigure(0, weight=1)

        tk.Label(
            checklist_card,
            text="Quality Checklist",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        checklist = [
            "Leaf is centered and fills most of the frame.",
            "Photo is bright and in focus.",
            "No heavy shadows or glare on the leaf.",
            "Background is clean and uncluttered.",
        ]
        for item in checklist:
            tk.Label(
                checklist_card,
                text=f"- {item}",
                font=FONTS["body"],
                bg=THEME["surface"],
                fg=THEME["muted"],
                justify="left",
                wraplength=LAYOUT["text_wrap_side"],
                anchor="w",
            ).pack(fill="x", anchor="w", pady=(0, 4))

        self.action_row = tk.Frame(self.content, bg=THEME["bg"])
        self.action_row.grid(row=2, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        self.action_row.grid_rowconfigure(0, weight=1, minsize=48)
        self.action_row.columnconfigure(0, weight=1)
        self.action_row.columnconfigure(1, weight=1)

        SecondaryButton(
            self.action_row,
            text="Change Image",
            command=lambda: controller.show_frame("HomeScreen"),
        ).grid(row=0, column=0, sticky="ew", padx=(0, 8))

        PrimaryButton(
            self.action_row,
            text="Analyze Image",
            command=self.analyze,
        ).grid(row=0, column=1, sticky="ew", padx=(8, 0))

        # Resize the preview area when the window changes size.
        self.controller.body_area.bind("<Configure>", self._on_resize)

    def on_show(self):
        """Refresh preview when the screen becomes visible."""
        self.preview_canvas.yview_moveto(0.0)
        self._update_preview_layout()
        self.update_preview()

    def _show_empty_state(self, title: str, subtitle: str):
        self.empty_title.config(text=title)
        self.empty_subtitle.config(text=subtitle)
        self.image_label.pack_forget()
        self.empty_state.pack(expand=True)

    def _show_image(self, image):
        self.preview_photo = ImageTk.PhotoImage(image)
        self.empty_state.pack_forget()
        self.image_label.config(image=self.preview_photo)
        self.image_label.pack(expand=True)

    def _on_resize(self, _event):
        """Keep the preview layout responsive to window size changes."""
        self._update_preview_layout()

    def _update_preview_layout(self):
        """Update preview container size based on available body height."""
        self.content.update_idletasks()
        content_height = self.content.winfo_height()
        if content_height <= 1:
            return

        reserved = (
            self.header.winfo_reqheight()
            + self.action_row.winfo_reqheight()
        )
        gap_budget = (LAYOUT["section_gap"] * 2) + 24
        available = content_height - reserved - gap_budget
        target_height = int(max(180, min(260, available)))
        if target_height != self.preview_box.winfo_height():
            self.preview_box.config(height=target_height)
        self._refresh_preview_image()

    def _refresh_preview_image(self):
        """Resize the preview image to fit the current preview box."""
        if not self._original_image or not PIL_AVAILABLE:
            return
        max_width = max(240, self.preview_box.winfo_width() - 24)
        max_height = max(180, self.preview_box.winfo_height() - 24)
        image = self._original_image.copy()
        image.thumbnail((max_width, max_height))
        self._show_image(image)

    def update_preview(self):
        """Show the selected image in the preview box."""
        source = self.controller.selected_image_path or ""
        path = Path(source) if source else None

        if path and path.is_file():
            self.file_name_label.config(text=f"File name: {path.name}")
            file_size_kb = path.stat().st_size / 1024
            self.file_size_label.config(text=f"File size: {file_size_kb:.1f} KB")
        else:
            self.file_name_label.config(text="File name: -")
            self.file_size_label.config(text="File size: -")

        if path and path.is_file() and PIL_AVAILABLE:
            self._original_image = Image.open(path).convert("RGB")
            self.image_dim_label.config(
                text=f"Image size: {self._original_image.width} x {self._original_image.height}px"
            )
            # Resize to fit the preview box while preserving aspect ratio.
            self._refresh_preview_image()
            self.preview_note.config(text="Images are resized to 224x224 for analysis.")
        elif path and path.is_file() and not PIL_AVAILABLE:
            self._original_image = None
            self.image_dim_label.config(text="Image size: -")
            self._show_empty_state(
                "Preview unavailable",
                "Install Pillow to preview images: pip install Pillow",
            )
            self.preview_note.config(text="")
        else:
            self._original_image = None
            self.image_dim_label.config(text="Image size: -")
            self._show_empty_state(
                "No image selected",
                "Upload a leaf photo to preview it here.",
            )
            self.preview_note.config(text="")

    def analyze(self):
        path = Path(self.controller.selected_image_path)
        if not path.is_file():
            messagebox.showinfo("No Image", "Please upload a valid image file first.")
            return
        self.controller.show_frame("AnalysisScreen")

    def _update_preview_scroll_region(self, _event=None):
        """Update preview canvas scroll bounds after content changes."""
        self.preview_canvas.configure(scrollregion=self.preview_canvas.bbox("all"))

    def _sync_preview_scroll_width(self, event):
        """Keep the preview content width aligned with the visible canvas."""
        self.preview_canvas.itemconfigure(self.preview_canvas_window, width=event.width)

    def _bind_preview_mousewheel(self, _event=None):
        self.preview_canvas.bind_all("<MouseWheel>", self._on_preview_mousewheel)

    def _unbind_preview_mousewheel(self, _event=None):
        self.preview_canvas.unbind_all("<MouseWheel>")

    def _on_preview_mousewheel(self, event):
        if self.controller.current_frame_name == self.__class__.__name__:
            self.preview_canvas.yview_scroll(int(-1 * (event.delta / 120)), "units")


class AnalysisScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        super().__init__(parent, controller, center_vertically=True)
        self._analysis_after_id = None
        self._analysis_start_ms = 0.0
        self._analysis_token = 0
        self._worker_done = False
        self._worker_result = None
        self._progress_value = 0.0
        self._preview_photo = None

        main_row = tk.Frame(self.content, bg=THEME["bg"])
        main_row.grid(row=0, column=0, sticky="ew")
        main_row.columnconfigure(0, weight=3)
        main_row.columnconfigure(1, weight=2)

        analysis_card = Card(main_row, pad=28, bg=THEME["surface_alt"])
        analysis_card.grid(row=0, column=0, sticky="ew", padx=(0, 14))
        analysis_card.columnconfigure(0, weight=1)

        tk.Label(
            analysis_card,
            text="AI ANALYSIS IN PROGRESS",
            font=FONTS["kicker"],
            bg=THEME["surface_alt"],
            fg=THEME["accent"],
        ).pack(anchor="w")

        tk.Label(
            analysis_card,
            text="Generating a premium diagnosis report",
            font=FONTS["page_title"],
            bg=THEME["surface_alt"],
            fg=THEME["text"],
            justify="left",
            anchor="w",
        ).pack(anchor="w", pady=(8, 8))

        tk.Label(
            analysis_card,
            text=(
                "The application is preparing the image, extracting visual features, "
                "comparing with the trained model, and building a polished report."
            ),
            font=FONTS["subtitle"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        ).pack(anchor="w", pady=(0, 18))

        chip_row = tk.Frame(analysis_card, bg=THEME["surface_alt"])
        chip_row.pack(anchor="w", pady=(0, 18))
        build_chip(chip_row, "Local inference").pack(side="left", padx=(0, 8))
        build_chip(chip_row, "Feature extraction").pack(side="left", padx=(0, 8))
        build_chip(chip_row, "Result ranking").pack(side="left")

        self.progress_label = tk.Label(
            analysis_card,
            text="0%",
            font=FONTS["metric_big"],
            bg=THEME["surface_alt"],
            fg=THEME["text"],
            anchor="w",
        )
        self.progress_label.pack(anchor="w")

        self.progressbar = ttk.Progressbar(
            analysis_card,
            orient="horizontal",
            mode="determinate",
            style="Analysis.Horizontal.TProgressbar",
            maximum=100,
            value=0,
        )
        self.progressbar.pack(fill="x", pady=(8, 14))

        self.status_label = tk.Label(
            analysis_card,
            text=ANALYSIS_STEPS[0][0],
            font=FONTS["section_title_large"],
            bg=THEME["surface_alt"],
            fg=THEME["text"],
            anchor="w",
        )
        self.status_label.pack(anchor="w")

        self.status_hint = tk.Label(
            analysis_card,
            text="Please wait while the AI model completes the staged analysis flow.",
            font=FONTS["body"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        )
        self.status_hint.pack(anchor="w", pady=(8, 0))

        side_stack = tk.Frame(main_row, bg=THEME["bg"])
        side_stack.grid(row=0, column=1, sticky="nsew")
        side_stack.columnconfigure(0, weight=1)

        preview_card = Card(side_stack, pad=18)
        preview_card.grid(row=0, column=0, sticky="ew")
        preview_card.columnconfigure(0, weight=1)
        tk.Label(
            preview_card,
            text="Selected image",
            font=FONTS["section_title_large"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 10))

        self.preview_box = tk.Frame(
            preview_card,
            bg=THEME["surface_alt"],
            highlightbackground=THEME["border_strong"],
            highlightthickness=2,
            width=320,
            height=180,
        )
        self.preview_box.pack(fill="x")
        self.preview_box.pack_propagate(False)
        self.preview_label = tk.Label(
            self.preview_box,
            text="No preview",
            bg=THEME["surface"],
            fg=THEME["muted"],
            font=FONTS["body"],
        )
        self.preview_label.pack(expand=True)

        self.file_hint = tk.Label(
            preview_card,
            text="Image source: -",
            font=FONTS["body_small"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_side"],
            justify="left",
            anchor="w",
        )
        self.file_hint.pack(fill="x", pady=(10, 0))

        pipeline_card = Card(side_stack, pad=18)
        pipeline_card.grid(row=1, column=0, sticky="ew", pady=(14, 0))
        pipeline_card.columnconfigure(0, weight=1)
        tk.Label(
            pipeline_card,
            text="Analysis pipeline",
            font=FONTS["section_title_large"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))
        build_bullet_list(
            pipeline_card,
            [
                "Image preprocessing to match training input size.",
                "Model feature extraction and class scoring.",
                "Top prediction ranking and report generation.",
            ],
            wraplength=LAYOUT["text_wrap_side"],
            bg=THEME["surface"],
            fg=THEME["muted"],
        )

    def on_show(self):
        self.start_analysis()

    def on_hide(self):
        if self._analysis_after_id is not None:
            self.after_cancel(self._analysis_after_id)
            self._analysis_after_id = None

    def start_analysis(self):
        """Start the staged loading flow and run prediction in a background thread."""
        image_path = self.controller.selected_image_path
        path = Path(image_path)

        if not path.is_file():
            self.controller.prediction_result = build_fallback_result(
                "Selected image path is invalid before analysis screen.",
                image_path,
                title="Analysis Unavailable",
                message="Please return to the previous screen and select a valid image.",
            )
            self.controller.show_frame("ResultScreen")
            return

        self._analysis_token += 1
        token = self._analysis_token
        self._worker_done = False
        self._worker_result = None
        self._progress_value = 0.0
        self._analysis_start_ms = time.perf_counter() * 1000.0
        self.progressbar["value"] = 0
        self.progress_label.config(text="0%")
        self.status_label.config(text=ANALYSIS_STEPS[0][0])
        self.status_hint.config(
            text="Please wait while the AI model completes the staged analysis flow."
        )
        self._update_preview_card(path)

        worker = threading.Thread(
            target=self._run_prediction_worker,
            args=(token,),
            daemon=True,
        )
        worker.start()
        self._tick_analysis(token)

    def _update_preview_card(self, path: Path):
        self.file_hint.config(text=f"Image source: {path.name}")
        if PIL_AVAILABLE and path.is_file():
            image = Image.open(path).convert("RGB")
            image.thumbnail((300, 160))
            self._preview_photo = ImageTk.PhotoImage(image)
            self.preview_label.config(image=self._preview_photo, text="")
        else:
            self.preview_label.config(image="", text="Preview unavailable")

    def _run_prediction_worker(self, token: int):
        result = predict_disease(self.controller.selected_image_path)
        if token == self._analysis_token:
            self._worker_result = result
            self._worker_done = True

    def _tick_analysis(self, token: int):
        if token != self._analysis_token:
            return

        elapsed = (time.perf_counter() * 1000.0) - self._analysis_start_ms
        phase_duration = ANALYSIS_MIN_DURATION_MS / len(ANALYSIS_STEPS)
        step_index = min(len(ANALYSIS_STEPS) - 1, int(elapsed // phase_duration))
        status_text, target_progress = ANALYSIS_STEPS[step_index]
        self.status_label.config(text=status_text)

        if self._progress_value < target_progress:
            self._progress_value = min(target_progress, self._progress_value + 2.6)

        self.progressbar["value"] = self._progress_value
        self.progress_label.config(text=f"{int(self._progress_value)}%")

        if self._worker_done and elapsed >= ANALYSIS_MIN_DURATION_MS and self._progress_value >= 95:
            self.progressbar["value"] = 100
            self.progress_label.config(text="100%")
            self.status_label.config(text="Diagnosis report ready")
            self.status_hint.config(
                text="Finalizing result cards, confidence ranking, and plant health indicators..."
            )
            self.controller.prediction_result = self._worker_result or build_fallback_result(
                "Prediction worker did not return a result.",
                self.controller.selected_image_path,
            )
            self.controller.current_history_entry_id = ""
            self.controller.add_history_entry(self.controller.prediction_result)
            self._analysis_after_id = self.after(
                300,
                lambda: self.controller.show_frame("ResultScreen"),
            )
            return

        self._analysis_after_id = self.after(
            ANALYSIS_TICK_MS,
            lambda: self._tick_analysis(token),
        )


class HistoryScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        super().__init__(parent, controller)

        header = build_page_header(
            self.content,
            title="Scan History",
            subtitle="Review recent AI diagnosis entries and reopen previous analysis reports.",
            kicker="History",
        )
        header.grid(row=0, column=0, sticky="ew")
        self.content.rowconfigure(1, weight=1)

        summary_row = tk.Frame(self.content, bg=THEME["bg"])
        summary_row.grid(row=1, column=0, sticky="ew", pady=(12, 0))
        summary_row.columnconfigure(0, weight=1)
        summary_row.columnconfigure(1, weight=1)

        self.count_card = Card(summary_row, pad=18, bg=THEME["surface_alt"])
        self.count_card.grid(row=0, column=0, sticky="ew", padx=(0, 10))
        self.count_card.columnconfigure(0, weight=1)
        tk.Label(
            self.count_card,
            text="Stored Entries",
            font=FONTS["body_small"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
        ).pack(anchor="w")
        self.history_count_label = tk.Label(
            self.count_card,
            text="0",
            font=FONTS["metric_big"],
            bg=THEME["surface_alt"],
            fg=THEME["text"],
        )
        self.history_count_label.pack(anchor="w", pady=(4, 0))

        helper_card = Card(summary_row, pad=18)
        helper_card.grid(row=0, column=1, sticky="ew", padx=(10, 0))
        helper_card.columnconfigure(0, weight=1)
        tk.Label(
            helper_card,
            text="How to use history",
            font=FONTS["body_small"],
            bg=THEME["surface"],
            fg=THEME["muted"],
        ).pack(anchor="w")
        tk.Label(
            helper_card,
            text="Open any previous scan to review its diagnosis report again or export it later.",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["text"],
            wraplength=LAYOUT["text_wrap_side"],
            justify="left",
            anchor="w",
        ).pack(anchor="w", pady=(4, 0))

        history_shell = tk.Frame(self.content, bg=THEME["bg"])
        history_shell.grid(row=2, column=0, sticky="nsew", pady=(LAYOUT["section_gap"], 0))
        history_shell.rowconfigure(0, weight=1)
        history_shell.columnconfigure(0, weight=1)
        self.content.rowconfigure(2, weight=1)

        self.history_canvas = tk.Canvas(
            history_shell,
            bg=THEME["bg"],
            highlightthickness=0,
            bd=0,
            relief="flat",
        )
        self.history_canvas.grid(row=0, column=0, sticky="nsew")

        self.history_scrollbar = tk.Scrollbar(
            history_shell,
            orient="vertical",
            command=self.history_canvas.yview,
        )
        self.history_scrollbar.grid(row=0, column=1, sticky="ns", padx=(10, 0))
        self.history_canvas.configure(yscrollcommand=self.history_scrollbar.set)

        self.history_body = tk.Frame(self.history_canvas, bg=THEME["bg"])
        self.history_body.columnconfigure(0, weight=1)
        self.history_canvas_window = self.history_canvas.create_window(
            (0, 0),
            window=self.history_body,
            anchor="nw",
        )
        self.history_body.bind("<Configure>", self._update_history_scroll_region)
        self.history_canvas.bind("<Configure>", self._sync_history_scroll_width)
        self.history_canvas.bind("<Enter>", self._bind_history_mousewheel)
        self.history_canvas.bind("<Leave>", self._unbind_history_mousewheel)

        self.empty_state = Card(self.history_body, pad=28, bg=THEME["surface_alt"])
        self.empty_state.grid(row=0, column=0, sticky="ew")
        tk.Label(
            self.empty_state,
            text="No scan history yet",
            font=FONTS["section_title_large"],
            bg=THEME["surface_alt"],
            fg=THEME["text"],
        ).pack(anchor="w")
        tk.Label(
            self.empty_state,
            text="Run a diagnosis from the preview screen. Each successful analysis will appear here automatically.",
            font=FONTS["body"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap"],
            justify="left",
            anchor="w",
        ).pack(anchor="w", pady=(8, 0))

        self.entries_frame = tk.Frame(self.history_body, bg=THEME["bg"])
        self.entries_frame.grid(row=1, column=0, sticky="ew")
        self.entries_frame.columnconfigure(0, weight=1)

        action_row = tk.Frame(self.content, bg=THEME["bg"])
        action_row.grid(row=3, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        action_row.columnconfigure(0, weight=1)
        action_row.columnconfigure(1, weight=1)

        PrimaryButton(
            action_row,
            text="Start New Scan",
            command=lambda: controller.show_frame("HomeScreen"),
        ).grid(row=0, column=0, sticky="ew", padx=(0, 8))

        SecondaryButton(
            action_row,
            text="Back to Welcome",
            command=lambda: controller.show_frame("WelcomeScreen"),
        ).grid(row=0, column=1, sticky="ew", padx=(8, 0))

    def on_show(self):
        self.refresh_history()
        self.history_canvas.yview_moveto(0.0)

    def refresh_history(self):
        """Render the latest saved analysis entries."""
        for child in self.entries_frame.winfo_children():
            child.destroy()

        entries = list(self.controller.history_entries)
        self.history_count_label.config(text=str(len(entries)))

        if not entries:
            self.empty_state.grid()
            return

        self.empty_state.grid_remove()

        for index, entry in enumerate(entries):
            card = Card(self.entries_frame, pad=18)
            card.grid(row=index, column=0, sticky="ew", pady=(0, 12))
            card.columnconfigure(0, weight=1)
            card.columnconfigure(1, weight=0)

            left = tk.Frame(card, bg=THEME["surface"])
            left.grid(row=0, column=0, sticky="ew")
            left.columnconfigure(0, weight=1)

            tk.Label(
                left,
                text=str(entry.get("predicted_class", "-")),
                font=FONTS["section_title_large"],
                bg=THEME["surface"],
                fg=THEME["text"],
                wraplength=650,
                justify="left",
                anchor="w",
            ).pack(anchor="w")

            meta_text = (
                f"{entry.get('timestamp', '-')} | "
                f"{entry.get('image_filename', '-')} | "
                f"{entry.get('confidence', '-')} | "
                f"{entry.get('health_status', '-')}"
            )
            tk.Label(
                left,
                text=meta_text,
                font=FONTS["body_small"],
                bg=THEME["surface"],
                fg=THEME["muted"],
                wraplength=660,
                justify="left",
                anchor="w",
            ).pack(anchor="w", pady=(6, 0))

            top_predictions = list(entry.get("top_predictions", []))
            if top_predictions:
                summary = " | ".join(
                    f"{item.get('rank', '-')}. {item.get('display_name', '-')} ({item.get('confidence_display', '-')})"
                    for item in top_predictions[:TOP_PREDICTION_COUNT]
                )
            else:
                summary = "Top predictions were not available for this entry."

            tk.Label(
                left,
                text=summary,
                font=FONTS["body"],
                bg=THEME["surface"],
                fg=THEME["muted"],
                wraplength=660,
                justify="left",
                anchor="w",
            ).pack(anchor="w", pady=(8, 0))

            action_block = tk.Frame(card, bg=THEME["surface"])
            action_block.grid(row=0, column=1, sticky="ne", padx=(16, 0))
            PrimaryButton(
                action_block,
                text="Open Report",
                command=lambda entry_id=entry.get("id", ""): self.controller.open_history_entry(entry_id),
                width=14,
            ).pack()

    def _update_history_scroll_region(self, _event=None):
        self.history_canvas.configure(scrollregion=self.history_canvas.bbox("all"))

    def _sync_history_scroll_width(self, event):
        self.history_canvas.itemconfigure(self.history_canvas_window, width=event.width)

    def _bind_history_mousewheel(self, _event=None):
        self.history_canvas.bind_all("<MouseWheel>", self._on_history_mousewheel)

    def _unbind_history_mousewheel(self, _event=None):
        self.history_canvas.unbind_all("<MouseWheel>")

    def _on_history_mousewheel(self, event):
        if self.controller.current_frame_name == self.__class__.__name__:
            self.history_canvas.yview_scroll(int(-1 * (event.delta / 120)), "units")


class ResultScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        super().__init__(parent, controller)

        header = build_page_header(
            self.content,
            title="Diagnosis Report",
            subtitle="Review the AI diagnosis, confidence ranking, plant health score, and recommended next steps.",
            kicker="AI Result",
        )
        header.grid(row=0, column=0, sticky="ew")
        self.content.rowconfigure(1, weight=1)

        # Keep the report content scrollable so the action buttons remain visible
        # on smaller laptop screens.
        scroll_shell = tk.Frame(self.content, bg=THEME["bg"])
        scroll_shell.grid(row=1, column=0, sticky="nsew", pady=(LAYOUT["section_gap"], 0))
        scroll_shell.rowconfigure(0, weight=1)
        scroll_shell.columnconfigure(0, weight=1)

        self.result_canvas = tk.Canvas(
            scroll_shell,
            bg=THEME["bg"],
            highlightthickness=0,
            bd=0,
            relief="flat",
        )
        self.result_canvas.grid(row=0, column=0, sticky="nsew")

        self.result_scrollbar = tk.Scrollbar(
            scroll_shell,
            orient="vertical",
            command=self.result_canvas.yview,
        )
        self.result_scrollbar.grid(row=0, column=1, sticky="ns", padx=(10, 0))
        self.result_canvas.configure(yscrollcommand=self.result_scrollbar.set)

        self.result_wrapper = tk.Frame(self.result_canvas, bg=THEME["bg"])
        self.result_wrapper.columnconfigure(0, weight=1)
        self.result_wrapper.rowconfigure(1, weight=0)
        self.result_canvas_window = self.result_canvas.create_window(
            (0, 0),
            window=self.result_wrapper,
            anchor="nw",
        )
        self.result_wrapper.bind("<Configure>", self._update_scroll_region)
        self.result_canvas.bind("<Configure>", self._sync_scroll_width)
        self.result_canvas.bind("<Enter>", self._bind_mousewheel)
        self.result_canvas.bind("<Leave>", self._unbind_mousewheel)

        self.hero_card = Card(self.result_wrapper, pad=24, bg=THEME["surface_alt"])
        self.hero_card.grid(row=0, column=0, sticky="ew")
        self.hero_card.columnconfigure(0, weight=1)

        badge_row = tk.Frame(self.hero_card, bg=THEME["surface_alt"])
        badge_row.pack(fill="x")
        self.hero_badge = tk.Label(
            badge_row,
            text="",
            font=FONTS["chip"],
            bg=THEME["chip_bg"],
            fg=THEME["chip_fg"],
            bd=0,
            relief="flat",
            highlightthickness=1,
            highlightbackground=THEME["chip_border"],
            padx=10,
            pady=4,
        )
        self.hero_badge.pack(side="left")

        self.hero_title = tk.Label(
            self.hero_card,
            text="-",
            font=FONTS["page_title"],
            bg=THEME["surface_alt"],
            fg=THEME["text"],
            justify="left",
            anchor="w",
        )
        self.hero_title.pack(fill="x")

        self.hero_subtitle = tk.Label(
            self.hero_card,
            text="",
            font=FONTS["subtitle"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap"],
            justify="left",
            anchor="w",
        )
        self.hero_subtitle.pack(fill="x", pady=(6, 0))

        self.success_frame = tk.Frame(self.result_wrapper, bg=THEME["bg"])
        self.success_frame.grid(row=1, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        self.success_frame.columnconfigure(0, weight=3, uniform="result")
        self.success_frame.columnconfigure(1, weight=2, uniform="result")

        left_col = tk.Frame(self.success_frame, bg=THEME["bg"])
        left_col.grid(row=0, column=0, sticky="new", padx=(0, 12))
        left_col.columnconfigure(0, weight=1)

        right_col = tk.Frame(self.success_frame, bg=THEME["bg"])
        right_col.grid(row=0, column=1, sticky="new", padx=(12, 0))
        right_col.columnconfigure(0, weight=1)

        self.diagnosis_card = Card(left_col)
        self.diagnosis_card.grid(row=0, column=0, sticky="ew")
        self.diagnosis_card.columnconfigure(0, weight=1)

        tk.Label(
            self.diagnosis_card,
            text="Detected Condition",
            font=FONTS["section_title_large"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 6))

        self.disease_label = tk.Label(
            self.diagnosis_card,
            text="-",
            font=FONTS["display"],
            bg=THEME["surface"],
            fg=THEME["text"],
            anchor="w",
            justify="left",
            wraplength=LAYOUT["text_wrap_narrow"],
        )
        self.disease_label.pack(fill="x", pady=(0, 6))

        status_row = tk.Frame(self.diagnosis_card, bg=THEME["surface"])
        status_row.pack(anchor="w", pady=(0, 12))
        self.status_badge = build_chip(status_row, "Status")
        self.status_badge.pack(side="left", padx=(0, 8))
        self.level_badge = build_chip(status_row, "Confidence")
        self.level_badge.pack(side="left")

        tk.Label(
            self.diagnosis_card,
            text="Interpretation",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 6))

        self.interpretation_label = tk.Label(
            self.diagnosis_card,
            text="-",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        )
        self.interpretation_label.pack(fill="x")

        self.info_card = Card(left_col, bg=THEME["surface_alt"])
        self.info_card.grid(row=1, column=0, sticky="ew", pady=(14, 0))
        self.info_card.columnconfigure(0, weight=1)
        tk.Label(
            self.info_card,
            text="Disease Information",
            font=FONTS["section_title_large"],
            bg=THEME["surface_alt"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        self.info_description = tk.Label(
            self.info_card,
            text="-",
            font=FONTS["body"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        )
        self.info_description.pack(fill="x")

        self.info_symptoms = tk.Label(
            self.info_card,
            text="-",
            font=FONTS["body"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        )
        self.info_symptoms.pack(fill="x", pady=(8, 0))

        self.info_treatment = tk.Label(
            self.info_card,
            text="-",
            font=FONTS["body"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        )
        self.info_treatment.pack(fill="x", pady=(8, 0))

        self.action_plan_card = Card(left_col)
        self.action_plan_card.grid(row=2, column=0, sticky="ew", pady=(14, 0))
        self.action_plan_card.columnconfigure(0, weight=1)
        tk.Label(
            self.action_plan_card,
            text="Recommended Advice and Next Steps",
            font=FONTS["section_title_large"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        self.advice_label = tk.Label(
            self.action_plan_card,
            text="Advice: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_narrow"],
            justify="left",
            anchor="w",
        )
        self.advice_label.pack(fill="x")

        self.next_step_labels = []
        for _ in range(3):
            label = tk.Label(
                self.action_plan_card,
                text="",
                font=FONTS["body"],
                bg=THEME["surface"],
                fg=THEME["muted"],
                wraplength=LAYOUT["text_wrap_narrow"],
                justify="left",
                anchor="w",
            )
            label.pack(fill="x", pady=(4, 0))
            self.next_step_labels.append(label)

        self.metrics_card = Card(right_col)
        self.metrics_card.grid(row=0, column=0, sticky="ew")
        self.metrics_card.columnconfigure(0, weight=1)

        tk.Label(
            self.metrics_card,
            text="Key Metrics",
            font=FONTS["section_title_large"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        tk.Label(
            self.metrics_card,
            text="Confidence",
            font=FONTS["body_small"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            anchor="w",
        ).pack(anchor="w")

        self.confidence_value = tk.Label(
            self.metrics_card,
            text="-",
            font=FONTS["metric_big"],
            bg=THEME["surface"],
            fg=THEME["text"],
            anchor="w",
        )
        self.confidence_value.pack(anchor="w", pady=(2, 10))

        self.health_value = tk.Label(
            self.metrics_card,
            text="-",
            font=FONTS["metric"],
            bg=THEME["surface"],
            fg=THEME["text"],
            anchor="w",
        )
        self.health_value.pack(anchor="w", pady=(2, 0))

        self.health_meter = MeterBar(
            self.metrics_card,
            "Health Score",
            value=0.0,
            value_text="-",
            bg=THEME["surface"],
            height=12,
        )
        self.health_meter.pack(fill="x", pady=(12, 0))

        self.source_label = tk.Label(
            self.metrics_card,
            text="Image source: -",
            font=FONTS["body_small"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_side"],
            justify="left",
            anchor="w",
        )
        self.source_label.pack(fill="x", pady=(12, 0))

        self.top_predictions_card = Card(right_col, bg=THEME["surface_alt"])
        self.top_predictions_card.grid(row=1, column=0, sticky="ew", pady=(14, 0))
        self.top_predictions_card.columnconfigure(0, weight=1)
        tk.Label(
            self.top_predictions_card,
            text="Top 3 Predictions",
            font=FONTS["section_title_large"],
            bg=THEME["surface_alt"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 6))

        tk.Label(
            self.top_predictions_card,
            text="A ranked view of the strongest model matches for the selected image.",
            font=FONTS["body_small"],
            bg=THEME["surface_alt"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_side"],
            justify="left",
            anchor="w",
        ).pack(fill="x", pady=(0, 10))

        self.prediction_rows = []
        for _ in range(TOP_PREDICTION_COUNT):
            row = PredictionRow(self.top_predictions_card)
            row.pack(fill="x", pady=(0, 10))
            self.prediction_rows.append(row)

        self.summary_card = Card(right_col)
        self.summary_card.grid(row=2, column=0, sticky="ew", pady=(14, 0))
        self.summary_card.columnconfigure(0, weight=1)
        tk.Label(
            self.summary_card,
            text="What to Do Next",
            font=FONTS["section_title_large"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 8))

        self.summary_note = tk.Label(
            self.summary_card,
            text="Use the health score, confidence ranking, and disease information together when explaining the result.",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap_side"],
            justify="left",
            anchor="w",
        )
        self.summary_note.pack(fill="x", anchor="w")

        self.fallback_frame = tk.Frame(self.result_wrapper, bg=THEME["bg"])
        self.fallback_frame.grid(row=1, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        self.fallback_frame.columnconfigure(0, weight=2)
        self.fallback_frame.columnconfigure(1, weight=1)

        self.fallback_summary_card = Card(self.fallback_frame, bg=THEME["warn_bg"])
        self.fallback_summary_card.grid(row=0, column=0, sticky="new", padx=(0, 12))
        self.fallback_summary_card.columnconfigure(0, weight=1)

        tk.Label(
            self.fallback_summary_card,
            text="Why analysis was unavailable",
            font=FONTS["section_title"],
            bg=THEME["warn_bg"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 6))

        self.fallback_message = tk.Label(
            self.fallback_summary_card,
            text="",
            font=FONTS["body"],
            bg=THEME["warn_bg"],
            fg=THEME["muted"],
            justify="left",
            wraplength=LAYOUT["text_wrap_narrow"],
            anchor="w",
        )
        self.fallback_message.pack(fill="x", pady=(0, 12))

        tk.Label(
            self.fallback_summary_card,
            text="Image review",
            font=FONTS["section_title"],
            bg=THEME["warn_bg"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 6))

        self.fallback_file_label = tk.Label(
            self.fallback_summary_card,
            text="File: -",
            font=FONTS["body_small"],
            bg=THEME["warn_bg"],
            fg=THEME["warn_fg"],
            justify="left",
            wraplength=LAYOUT["text_wrap_narrow"],
            anchor="w",
        )
        self.fallback_file_label.pack(fill="x", anchor="w")

        self.fallback_tips_card = Card(self.fallback_frame, bg=THEME["warn_bg"])
        self.fallback_tips_card.grid(row=0, column=1, sticky="new", padx=(12, 0))
        self.fallback_tips_card.columnconfigure(0, weight=1)

        tk.Label(
            self.fallback_tips_card,
            text="How to get a better result",
            font=FONTS["section_title"],
            bg=THEME["warn_bg"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(0, 6))

        self.fallback_tips = []
        for _ in range(3):
            tip_label = tk.Label(
                self.fallback_tips_card,
                text="",
                font=FONTS["body"],
                bg=THEME["warn_bg"],
                fg=THEME["muted"],
                justify="left",
                wraplength=LAYOUT["text_wrap_side"],
                anchor="w",
            )
            tip_label.pack(fill="x", anchor="w")
            self.fallback_tips.append(tip_label)

        # Hide fallback by default (success is the normal state)
        self.fallback_frame.grid_remove()

        action_row = tk.Frame(self.content, bg=THEME["bg"])
        action_row.grid(row=2, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        action_row.columnconfigure(0, weight=1)
        action_row.columnconfigure(1, weight=1)
        action_row.columnconfigure(2, weight=1)

        PrimaryButton(
            action_row,
            text="New Analysis",
            command=lambda: controller.show_frame("HomeScreen"),
        ).grid(row=0, column=0, sticky="ew", padx=(0, 8))

        SecondaryButton(
            action_row,
            text="Export Report",
            command=controller.export_current_report,
        ).grid(row=0, column=1, sticky="ew", padx=(8, 8))

        SecondaryButton(
            action_row,
            text="Back to Preview",
            command=lambda: controller.show_frame("PreviewScreen"),
        ).grid(row=0, column=2, sticky="ew", padx=(8, 0))

    def on_show(self):
        """Update results when the screen becomes visible."""
        self.result_canvas.yview_moveto(0.0)
        self.update_result()

    def update_result(self):
        """Load prediction results into the UI."""
        result = self.controller.prediction_result or predict_disease(
            self.controller.selected_image_path
        )

        is_error = bool(result.get("is_error"))

        if is_error:
            # Show fallback UI and hide success UI
            self.success_frame.grid_remove()
            self.fallback_frame.grid()

            self.hero_badge.config(
                text="Analysis Unavailable",
                bg=THEME["warn_badge_bg"],
                fg=THEME["warn_fg"],
            )
            self.hero_title.config(text=result.get("title", "Analysis Unavailable"))
            self.hero_subtitle.config(text=result.get("message", ""))
            self.fallback_message.config(text=result.get("message", ""))

            selected_path = Path(self.controller.selected_image_path) if self.controller.selected_image_path else None
            if selected_path and selected_path.is_file():
                self.fallback_file_label.config(text=f"File: {selected_path.name}")
            else:
                self.fallback_file_label.config(text="File: -")

            tips = result.get("tips", [])
            for index, tip_label in enumerate(self.fallback_tips):
                tip_text = tips[index] if index < len(tips) else ""
                tip_label.config(text=f"- {tip_text}" if tip_text else "")

        else:
            # Show success UI and hide fallback UI
            self.fallback_frame.grid_remove()
            self.success_frame.grid()

            self.hero_badge.config(
                text="Diagnosis Ready",
                bg=THEME["chip_bg"],
                fg=THEME["chip_fg"],
            )
            display_name = result.get("display_name", format_class_name(result["disease_name"]))
            self.hero_title.config(text=display_name)
            self.hero_subtitle.config(
                text="The AI model completed local analysis and generated a ranked diagnosis report for the selected leaf image."
            )

            disease_name = display_name
            self.disease_label.config(text=disease_name)
            status_text = result.get("health_status", "")
            confidence_text = result.get(
                "confidence_display",
                format_confidence(result.get("confidence_value", 0.0)),
            )
            self.confidence_value.config(text=confidence_text)
            self.health_value.config(text=f"Health Status: {status_text}")
            self.advice_label.config(text=f"Recommended advice: {result['advice']}")
            self.source_label.config(
                text=f"Image source: {Path(result.get('image_source', '')).name if result.get('image_source') else '-'}"
            )
            self.health_meter.set_value(
                float(result.get("health_score", 0)),
                value_text=(
                    f"{int(result.get('health_score', 0))}/100 - "
                    f"{result.get('health_score_label', '-')}"
                ),
                fill=result.get("health_score_color", THEME["metric_fill"]),
            )

            info = result.get("disease_info", {})
            self.info_description.config(text=f"Description: {info.get('description', '-')}")
            self.info_symptoms.config(text=f"Common symptoms: {info.get('symptoms', '-')}")
            self.info_treatment.config(text=f"General treatment: {info.get('treatment', '-')}")

            next_steps = result.get("next_steps", [])
            for index, label in enumerate(self.next_step_labels):
                step_text = next_steps[index] if index < len(next_steps) else ""
                label.config(text=f"- {step_text}" if step_text else "")

            status = status_text.lower()
            if "healthy" in status:
                badge_bg = THEME["status_ok_bg"]
                badge_fg = THEME["status_ok"]
                badge_text = "Healthy"
                summary_text = (
                    "This image looks healthy within the scope of the trained model. "
                    "Continue regular monitoring and retest if new visible symptoms appear."
                )
            else:
                badge_bg = THEME["status_warn_bg"]
                badge_fg = THEME["status_warn"]
                badge_text = "Needs Attention"
                summary_text = (
                    "Use the diagnosis, health score, and top-3 ranking together. "
                    "If symptoms spread or change quickly, capture a new leaf image for comparison."
                )

            self.status_badge.config(text=badge_text, bg=badge_bg, fg=badge_fg)
            self.level_badge.config(
                text=f"{get_confidence_level(result.get('confidence_value', 0.0))} Confidence"
            )
            self.interpretation_label.config(text=result.get("interpretation", ""))
            self.summary_note.config(text=summary_text)

            top_predictions = result.get("top_predictions", [])
            for index, row in enumerate(self.prediction_rows):
                if index < len(top_predictions):
                    item = top_predictions[index]
                    row.update_row(
                        int(item["rank"]),
                        str(item["display_name"]),
                        float(item["confidence"]),
                    )
                else:
                    row.update_row(index + 1, "-", 0.0)

        self.after(10, lambda: self.result_canvas.yview_moveto(0.0))

    def _update_scroll_region(self, _event=None):
        """Update canvas scroll bounds after content changes."""
        self.result_canvas.configure(scrollregion=self.result_canvas.bbox("all"))

    def _sync_scroll_width(self, event):
        """Keep the scrollable result content matched to the visible canvas width."""
        self.result_canvas.itemconfigure(self.result_canvas_window, width=event.width)

    def _bind_mousewheel(self, _event=None):
        self.result_canvas.bind_all("<MouseWheel>", self._on_mousewheel)

    def _unbind_mousewheel(self, _event=None):
        self.result_canvas.unbind_all("<MouseWheel>")

    def _on_mousewheel(self, event):
        if self.currently_visible():
            self.result_canvas.yview_scroll(int(-1 * (event.delta / 120)), "units")

    def currently_visible(self) -> bool:
        return self.controller.current_frame_name == self.__class__.__name__


# -----------------------------
# Entry point
# -----------------------------

def main():
    app = App()
    app.mainloop()


if __name__ == "__main__":
    main()
