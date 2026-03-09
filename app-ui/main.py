"""Indoor Plant Disease Detection System (UI Prototype)

Tkinter-only, frame-based navigation with placeholder model inference.
No real AI logic is included yet.
"""

import tkinter as tk
from pathlib import Path
from tkinter import filedialog, messagebox

import numpy as np
import tensorflow as tf

try:
    from PIL import Image, ImageTk
    PIL_AVAILABLE = True
except ImportError:
    Image = None
    ImageTk = None
    PIL_AVAILABLE = False

# -----------------------------
# Configuration
# -----------------------------

APP_TITLE = "Indoor Plant Disease Detection"

# Update CLASS_NAMES to match the class folder names used in training.
# Example:
# CLASS_NAMES = ["healthy", "powdery_mildew", "rust"]
CLASS_NAMES = [
    "healthy",
    "powdery_mildew",
    "rust",
]

BASE_DIR = Path(__file__).resolve().parent.parent
MODEL_PATH = BASE_DIR / "outputs" / "model_baseline.h5"
IMG_SIZE = (224, 224)

_MODEL_CACHE = None

# -----------------------------
# UI Theme
# -----------------------------

THEME = {
    "bg": "#F4F7F2",
    "surface": "#FFFFFF",
    "hero_bg": "#E8F3EC",
    "text": "#0F172A",
    "muted": "#5F6B6A",
    "primary": "#2F7D32",
    "primary_hover": "#266528",
    "secondary": "#E6ECEF",
    "secondary_hover": "#D9E0E5",
    "border": "#D6DEE0",
    "accent": "#0F5132",
    "status_ok": "#2E7D32",
    "status_warn": "#B45309",
    "error_bg": "#FDECEC",
    "error_fg": "#B91C1C",
}

FONTS = {
    "app_large": ("Segoe UI", 26, "bold"),
    "app_small": ("Segoe UI", 11, "bold"),
    "page_title": ("Segoe UI", 20, "bold"),
    "section_title": ("Segoe UI", 13, "bold"),
    "subtitle": ("Segoe UI", 11),
    "body": ("Segoe UI", 10),
    "button": ("Segoe UI", 11, "bold"),
    "button_secondary": ("Segoe UI", 10, "bold"),
}

LAYOUT = {
    "page_pad_x": 48,
    "page_pad_y": 28,
    "section_gap": 20,
    "card_pad": 22,
    "text_wrap": 680,
    "content_width": 760,
}

# -----------------------------
# Prediction placeholder
# -----------------------------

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
        _MODEL_CACHE = tf.keras.models.load_model(MODEL_PATH)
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

        if not PIL_AVAILABLE:
            raise ImportError("Pillow is required to load images.")

        model = load_model()

        # Load and preprocess the image
        image = Image.open(image_path).convert("RGB")
        image = image.resize(IMG_SIZE)
        image_array = np.asarray(image, dtype=np.float32) / 255.0
        image_array = np.expand_dims(image_array, axis=0)  # (1, 224, 224, 3)

        # Run prediction
        preds = model.predict(image_array, verbose=0)
        pred_index = int(np.argmax(preds[0]))
        confidence = float(np.max(preds[0]))

        if pred_index >= len(CLASS_NAMES):
            raise ValueError("Predicted class index is out of range.")

        disease_name = CLASS_NAMES[pred_index]
        health_status = "Healthy" if "healthy" in disease_name.lower() else "Diseased"
        advice = get_advice_for_class(disease_name)

        return {
            "disease_name": disease_name,
            "confidence": f"{confidence * 100:.2f}%",
            "health_status": health_status,
            "advice": advice,
            "image_source": image_path,
        }
    except Exception as exc:
        # Return a safe, user-friendly error result
        return {
            "disease_name": "Prediction Error",
            "confidence": "-",
            "health_status": "Unknown",
            "advice": f"Could not run prediction: {exc}",
            "image_source": image_path or "No image selected",
        }


def get_advice_for_class(disease_name: str) -> str:
    """Generate simple advice text based on the predicted class."""
    name = disease_name.lower()
    if "healthy" in name:
        return "Plant looks healthy. Keep regular care and monitoring."
    if "powdery" in name:
        return "Isolate the plant, remove infected leaves, and improve air flow."
    if "rust" in name:
        return "Remove infected leaves and avoid overhead watering."
    return "Monitor the plant and consider basic treatment or expert advice."


# -----------------------------
# UI helpers
# -----------------------------

def build_page_header(parent, title: str, subtitle: str) -> tk.Frame:
    """Create a consistent page header with app title, page title, and subtitle."""
    frame = tk.Frame(parent, bg=THEME["bg"])

    tk.Label(
        frame,
        text=APP_TITLE,
        font=FONTS["app_small"],
        bg=THEME["bg"],
        fg=THEME["muted"],
    ).pack()

    tk.Label(
        frame,
        text=title,
        font=FONTS["page_title"],
        bg=THEME["bg"],
        fg=THEME["text"],
    ).pack(pady=(6, 0))

    tk.Label(
        frame,
        text=subtitle,
        font=FONTS["subtitle"],
        bg=THEME["bg"],
        fg=THEME["muted"],
        wraplength=LAYOUT["text_wrap"],
        justify="center",
    ).pack(pady=(8, 0))

    return frame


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
            padx=18,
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
            padx=16,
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


class Card(tk.Frame):
    def __init__(self, parent, pad=None, bg=None):
        pad_value = LAYOUT["card_pad"] if pad is None else pad
        super().__init__(
            parent,
            bg=bg or THEME["surface"],
            highlightbackground=THEME["border"],
            highlightthickness=1,
            padx=pad_value,
            pady=pad_value,
        )


class BaseScreen(tk.Frame):
    def __init__(self, parent, controller: "App", center_vertically: bool = False):
        super().__init__(parent, bg=THEME["bg"])
        self.controller = controller

        self.body = tk.Frame(self, bg=THEME["bg"])
        self.body.pack(fill="both", expand=True)
        self.body.columnconfigure(0, weight=1)

        if center_vertically:
            self.body.rowconfigure(0, weight=1)
            self.body.rowconfigure(2, weight=1)
            content_row = 1
        else:
            self.body.rowconfigure(0, weight=1)
            content_row = 0

        self.content = tk.Frame(self.body, bg=THEME["bg"], width=LAYOUT["content_width"])
        self.content.grid(
            row=content_row,
            column=0,
            padx=LAYOUT["page_pad_x"],
            pady=LAYOUT["page_pad_y"],
            sticky="n",
        )
        self.content.grid_propagate(False)
        self.content.columnconfigure(0, weight=1)


# -----------------------------
# Main application
# -----------------------------

class App(tk.Tk):
    def __init__(self):
        super().__init__()

        self.title("Indoor Plant Disease Detection - Edge AI")
        self.geometry("960x680")
        self.minsize(820, 620)
        self.configure(bg=THEME["bg"])

        # Shared app state
        self.selected_image_path = ""
        self.prediction_result = {}

        # A container that holds all screens
        container = tk.Frame(self, bg=THEME["bg"])
        container.pack(fill="both", expand=True)
        container.rowconfigure(0, weight=1)
        container.columnconfigure(0, weight=1)

        # Store frames in a dictionary for easy navigation
        self.frames = {}
        for FrameClass in (WelcomeScreen, HomeScreen, PreviewScreen, ResultScreen):
            frame = FrameClass(parent=container, controller=self)
            self.frames[FrameClass.__name__] = frame
            frame.grid(row=0, column=0, sticky="nsew")

        self.show_frame("WelcomeScreen")

    def show_frame(self, name: str):
        """Raise the selected frame to the top and let it refresh itself."""
        frame = self.frames[name]
        if hasattr(frame, "on_show"):
            frame.on_show()
        frame.tkraise()

    def set_image_path(self, image_path: str):
        """Set the current image path for preview and prediction."""
        self.selected_image_path = image_path
        # Clear previous prediction when a new image is chosen
        self.prediction_result = {}

    def run_prediction(self):
        """Run prediction and store the result."""
        self.prediction_result = predict_disease(self.selected_image_path)


# -----------------------------
# Screens
# -----------------------------

class WelcomeScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        super().__init__(parent, controller, center_vertically=True)

        hero = Card(self.content, pad=30, bg=THEME["hero_bg"])
        hero.grid(row=0, column=0, sticky="ew")
        hero.columnconfigure(0, weight=1)

        tk.Label(
            hero,
            text="Welcome",
            font=FONTS["section_title"],
            bg=THEME["hero_bg"],
            fg=THEME["accent"],
        ).pack(pady=(0, 8))

        tk.Label(
            hero,
            text=APP_TITLE,
            font=FONTS["app_large"],
            bg=THEME["hero_bg"],
            fg=THEME["text"],
            justify="center",
        ).pack(pady=(0, 10))

        tk.Label(
            hero,
            text=(
                "Detect indoor plant leaf diseases with a modern desktop interface "
                "built for fast, reliable edge inference."
            ),
            font=FONTS["subtitle"],
            bg=THEME["hero_bg"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap"],
            justify="center",
        ).pack(pady=(0, 18))

        PrimaryButton(
            hero,
            text="Get Started",
            command=lambda: controller.show_frame("HomeScreen"),
            width=18,
        ).pack(pady=(0, 8))

        tk.Label(
            hero,
            text="No account needed. Upload an image to begin.",
            font=FONTS["body"],
            bg=THEME["hero_bg"],
            fg=THEME["muted"],
        ).pack()


class HomeScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        super().__init__(parent, controller)

        header = build_page_header(
            self.content,
            title="Start Diagnosis",
            subtitle="Upload or capture a clear leaf photo to run the AI model.",
        )
        header.grid(row=0, column=0, sticky="ew")

        action_card = Card(self.content)
        action_card.grid(row=1, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        action_card.columnconfigure(0, weight=1)

        tk.Label(
            action_card,
            text="Choose how you want to add an image",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(pady=(0, 8))

        tk.Label(
            action_card,
            text="Supported formats: JPG, PNG, JPEG, BMP",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
        ).pack(pady=(0, 18))

        button_row = tk.Frame(action_card, bg=THEME["surface"])
        button_row.pack(fill="x")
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

        tk.Label(
            self.content,
            text=(
                "Tip: Use a well-lit, close-up photo of a single leaf "
                "for higher accuracy."
            ),
            font=FONTS["body"],
            bg=THEME["bg"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap"],
            justify="center",
        ).grid(row=2, column=0, pady=(LAYOUT["section_gap"], 0))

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
        """Placeholder for camera capture (not implemented yet)."""
        messagebox.showinfo(
            "Not Implemented",
            "Camera capture is not implemented yet. Please upload an image.",
        )


class PreviewScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        super().__init__(parent, controller)
        self.preview_photo = None

        header = build_page_header(
            self.content,
            title="Preview Image",
            subtitle="Confirm the selected image before running analysis.",
        )
        header.grid(row=0, column=0, sticky="ew")

        preview_card = Card(self.content)
        preview_card.grid(row=1, column=0, sticky="nsew", pady=(LAYOUT["section_gap"], 0))
        preview_card.columnconfigure(0, weight=1)

        tk.Label(
            preview_card,
            text="Selected Leaf Image",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(pady=(0, 10))

        self.file_label = tk.Label(
            preview_card,
            text="Selected file: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap"],
            justify="center",
        )
        self.file_label.pack(pady=(0, 12))

        self.preview_box = tk.Frame(
            preview_card,
            bg=THEME["surface"],
            highlightbackground=THEME["border"],
            highlightthickness=1,
            width=380,
            height=300,
        )
        self.preview_box.pack(pady=(0, 12))
        self.preview_box.pack_propagate(False)

        self.image_label = tk.Label(
            self.preview_box,
            text="",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=300,
            justify="center",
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
            text="Upload a leaf photo to preview it here.",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=260,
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
            wraplength=LAYOUT["text_wrap"],
            justify="center",
        )
        self.preview_note.pack()

        action_row = tk.Frame(self.content, bg=THEME["bg"])
        action_row.grid(row=2, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        action_row.columnconfigure(0, weight=1)
        action_row.columnconfigure(1, weight=1)

        SecondaryButton(
            action_row,
            text="Change Image",
            command=lambda: controller.show_frame("HomeScreen"),
        ).grid(row=0, column=0, sticky="ew", padx=(0, 8))

        PrimaryButton(
            action_row,
            text="Analyze Image",
            command=self.analyze,
        ).grid(row=0, column=1, sticky="ew", padx=(8, 0))

    def on_show(self):
        """Refresh preview when the screen becomes visible."""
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

    def update_preview(self):
        """Show the selected image in the preview box."""
        source = self.controller.selected_image_path or ""
        path = Path(source) if source else None

        if path and path.is_file():
            self.file_label.config(text=f"Selected file: {path.name}")
        else:
            self.file_label.config(text="Selected file: -")

        if path and path.is_file() and PIL_AVAILABLE:
            image = Image.open(path).convert("RGB")
            image.thumbnail((340, 260))
            self._show_image(image)
            self.preview_note.config(text="Images are resized to 224x224 for analysis.")
        elif path and path.is_file() and not PIL_AVAILABLE:
            self._show_empty_state(
                "Preview unavailable",
                "Install Pillow to preview images: pip install Pillow",
            )
            self.preview_note.config(text="")
        else:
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
        # Run placeholder prediction using the real selected image path
        self.controller.run_prediction()
        self.controller.show_frame("ResultScreen")


class ResultScreen(BaseScreen):
    def __init__(self, parent, controller: App):
        super().__init__(parent, controller)

        header = build_page_header(
            self.content,
            title="Diagnosis Result",
            subtitle="Review the prediction details and recommended next steps.",
        )
        header.grid(row=0, column=0, sticky="ew")

        self.result_card = Card(self.content, pad=24)
        self.result_card.grid(row=1, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        self.result_card.columnconfigure(0, weight=1)

        tk.Label(
            self.result_card,
            text="Result Summary",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w")

        self.disease_label = tk.Label(
            self.result_card,
            text="-",
            font=FONTS["page_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
            anchor="w",
        )
        self.disease_label.pack(fill="x", pady=(8, 4))

        self.status_badge = tk.Label(
            self.result_card,
            text="",
            font=FONTS["body"],
            bg=THEME["secondary"],
            fg=THEME["text"],
            padx=10,
            pady=4,
        )
        self.status_badge.pack(anchor="w", pady=(0, 12))

        info_row = tk.Frame(self.result_card, bg=THEME["surface"])
        info_row.pack(fill="x", pady=(0, 10))
        info_row.columnconfigure(0, weight=1)
        info_row.columnconfigure(1, weight=1)

        self.confidence_label = tk.Label(
            info_row,
            text="Confidence: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            anchor="w",
        )
        self.confidence_label.grid(row=0, column=0, sticky="w")

        self.health_label = tk.Label(
            info_row,
            text="Health Status: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            anchor="w",
        )
        self.health_label.grid(row=0, column=1, sticky="w")

        tk.Label(
            self.result_card,
            text="Recommended Advice",
            font=FONTS["section_title"],
            bg=THEME["surface"],
            fg=THEME["text"],
        ).pack(anchor="w", pady=(8, 6))

        self.advice_label = tk.Label(
            self.result_card,
            text="Advice: -",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap"],
            justify="left",
        )
        self.advice_label.pack(fill="x")

        self.result_hint = tk.Label(
            self.result_card,
            text="",
            font=FONTS["body"],
            bg=THEME["surface"],
            fg=THEME["muted"],
            wraplength=LAYOUT["text_wrap"],
            justify="left",
        )
        self.result_hint.pack(fill="x", pady=(10, 0))

        action_row = tk.Frame(self.content, bg=THEME["bg"])
        action_row.grid(row=2, column=0, sticky="ew", pady=(LAYOUT["section_gap"], 0))
        action_row.columnconfigure(0, weight=1)
        action_row.columnconfigure(1, weight=1)

        PrimaryButton(
            action_row,
            text="New Analysis",
            command=lambda: controller.show_frame("HomeScreen"),
        ).grid(row=0, column=0, sticky="ew", padx=(0, 8))

        SecondaryButton(
            action_row,
            text="Back to Preview",
            command=lambda: controller.show_frame("PreviewScreen"),
        ).grid(row=0, column=1, sticky="ew", padx=(8, 0))

    def on_show(self):
        """Update results when the screen becomes visible."""
        self.update_result()

    def update_result(self):
        """Load prediction results into the UI."""
        result = self.controller.prediction_result or predict_disease(
            self.controller.selected_image_path
        )

        disease_name = result["disease_name"].replace("_", " ").title()
        is_error = result["disease_name"] == "Prediction Error"

        self.disease_label.config(text=disease_name)
        self.confidence_label.config(text=f"Confidence: {result['confidence']}")
        self.health_label.config(text=f"Health Status: {result['health_status']}")
        self.advice_label.config(text=result["advice"])

        if is_error:
            self.result_card.config(highlightbackground=THEME["error_fg"])
            self.status_badge.config(text="Error", bg=THEME["error_bg"], fg=THEME["error_fg"])
            self.result_hint.config(text="Check the model file path or try another image.")
        else:
            self.result_card.config(highlightbackground=THEME["border"])
            status = result.get("health_status", "").lower()
            if "healthy" in status:
                badge_bg = "#DFF3E3"
                badge_fg = THEME["status_ok"]
                badge_text = "Healthy"
            else:
                badge_bg = "#FCEAD5"
                badge_fg = THEME["status_warn"]
                badge_text = "Needs Attention"

            self.status_badge.config(text=badge_text, bg=badge_bg, fg=badge_fg)
            self.result_hint.config(text="")


# -----------------------------
# Entry point
# -----------------------------

def main():
    app = App()
    app.mainloop()


if __name__ == "__main__":
    main()
