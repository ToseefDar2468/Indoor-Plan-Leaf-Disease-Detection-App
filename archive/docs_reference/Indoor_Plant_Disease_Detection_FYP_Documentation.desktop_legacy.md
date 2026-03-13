# Indoor Plant Disease Detection System Using Deep Learning and Edge AI

Final Year Project Documentation

Project Type: Desktop-based AI application with deep learning model training and local inference

Prepared by: ______________________________

Registration No.: ______________________________

Department / University: ______________________________

Submitted to: ______________________________

Submission Purpose: Submitted in partial fulfillment of the requirements for the Final Year Project / undergraduate degree program

Document Version: 1.0

Document Date: March 11, 2026

<PAGEBREAK>

## 1. Abstract

This project presents an Indoor Plant Disease Detection System that combines deep learning model training with a desktop-based Edge AI application. The repository contains a TensorFlow/Keras convolutional neural network (CNN), Jupyter notebooks for preprocessing, training, evaluation, and optimization, and a Tkinter desktop interface for image upload, webcam capture, and local disease prediction.

The main problem addressed by the project is the difficulty of manually identifying plant diseases from visible leaf symptoms. Visual diagnosis requires experience, can be inconsistent, and may be slow for students, hobbyists, or non-expert users. The proposed solution uses image classification to recognize disease categories directly from leaf images and present the result with a confidence score and short recommendation.

The current implementation is based on a 38-class leaf disease dataset stored in `dataset/train` and `dataset/valid`, a baseline CNN saved as `outputs/model_baseline.h5`, and a quantized TensorFlow Lite version saved as `outputs/model_optimized.tflite`. The evaluation notebook reports a validation accuracy of `0.9076`, macro precision of `0.9140`, macro recall of `0.9069`, and an average inference time of approximately `108.70 ms` per image during notebook testing.

The final outcome is an offline desktop application that can preview an uploaded image, analyze it locally, display the predicted class and confidence, and provide a fallback message when the system is not confident enough. The project is academically valuable because it demonstrates the full AI pipeline from dataset organization and preprocessing to training, evaluation, deployment, and optimization.

## 2. Introduction

### 2.1 Background

Plant diseases are a major challenge in agriculture and plant care because they reduce plant health, affect yield, and can spread quickly if not identified early. Traditionally, disease diagnosis is performed by visually inspecting leaves for discoloration, spots, rust, mold, blight, or other abnormal patterns. This process depends heavily on human expertise and can be unreliable when symptoms look similar across diseases.

### 2.2 Why Indoor Plant Disease Detection Matters

Indoor plants are increasingly used in homes, offices, classrooms, and laboratories for decoration, air quality improvement, and education. However, many users do not know how to identify early disease symptoms correctly. A fast digital assistant can help users inspect leaf images and obtain a preliminary diagnosis without depending on internet access or expert supervision.

It is important to note that the current dataset in this repository is broader than indoor ornamental plants. It contains many crop-based leaf classes such as apple, corn, grape, potato, soybean, strawberry, and tomato. Therefore, the current system demonstrates the methodology well, but the dataset scope is wider than the title suggests.

### 2.3 Why AI and Deep Learning Are Suitable

Deep learning is well suited to image classification because CNNs automatically learn visual patterns such as edges, textures, spots, and lesion structures directly from labeled images. In this project, the model learns the relationship between leaf appearance and disease class from thousands of examples. This is more scalable than manually writing image-processing rules for every disease pattern.

### 2.4 Why This Project Is Useful

This project is useful in both academic and practical contexts:

- It demonstrates a complete machine learning pipeline using real data.
- It shows how a trained model can be deployed inside a user-facing desktop application.
- It supports offline analysis, which is relevant to Edge AI.
- It provides a strong Final Year Project example because it includes data preprocessing, model design, training, evaluation, application development, and optimization.

## 3. Problem Statement

Plant disease diagnosis by manual observation is difficult for non-experts because:

- many diseases have visually similar symptoms,
- lighting, angle, blur, and background clutter can affect human judgment,
- diagnosis quality depends on prior experience,
- repeated manual inspection is time-consuming,
- users may misdiagnose healthy leaves as diseased or diseased leaves as healthy.

An automated system is needed to analyze leaf images consistently and quickly. Such a system should reduce dependence on expert knowledge, make diagnosis more accessible to students and beginners, and provide results in a simple and understandable format. This project addresses that need by training a CNN on a structured leaf image dataset and integrating the trained model into an offline desktop interface.

## 4. Objectives

### 4.1 Main Objective

To design and implement a deep learning based desktop system that detects plant leaf diseases from images and produces an offline diagnosis report using local model inference.

### 4.2 Functional Objectives

- Allow the user to upload a plant leaf image from local storage.
- Allow the user to capture an image from a webcam.
- Preview the selected image before analysis.
- Run prediction on the local device using the trained model.
- Display the predicted class, health status, confidence, and recommendation.
- Provide a fallback result when confidence is too low or the image cannot be analyzed properly.

### 4.3 Technical Objectives

- Organize the dataset into train and validation directories.
- Build a TensorFlow/Keras image pipeline with resizing and normalization.
- Train a baseline CNN for multi-class image classification.
- Evaluate the trained model using validation metrics and a confusion matrix.
- Save the trained model and load it from the desktop application.
- Create a TensorFlow Lite optimized version for Edge AI experimentation.

## 5. Scope of the Project

### 5.1 Included in the Current Version

- Dataset-based multi-class leaf image classification.
- Jupyter notebooks for preprocessing, training, evaluation, and optimization.
- Baseline model file: `outputs/model_baseline.h5`.
- Quantized model file: `outputs/model_optimized.tflite`.
- Tkinter desktop UI with four screens:
  - Welcome screen
  - Start Diagnosis / Home screen
  - Preview screen
  - Result screen
- Image upload and webcam capture.
- Offline local inference through TensorFlow.
- Confidence threshold based fallback behavior.

### 5.2 Not Included in the Current Version

- Mobile application deployment.
- Cloud synchronization or database history.
- User login or profile management.
- Automatic treatment recommendation from a medical/agricultural knowledge base.
- Explainable AI visualizations such as Grad-CAM.
- Retraining from within the desktop application.
- A formal automated test suite.

### 5.3 Current Platform Scope

The current implementation is a desktop application designed around Tkinter and a Windows-style development environment. It should be portable to other systems where Python, Tkinter, TensorFlow, Pillow, and OpenCV are available, but the repository was inspected in a Windows path structure.

### 5.4 Model Scope

The model currently classifies `38` leaf classes. It predicts from a fixed set of labels inferred from the dataset folders. The application does not dynamically learn new classes at runtime.

### 5.5 UI Scope

The UI focuses on a single-image diagnosis workflow. It does not support batch processing, history tracking, multi-user mode, or scrollable content sections. The layout is optimized for a minimum window size of `980 x 680`.

## 6. Repository and System Structure

The repository currently contains the following major parts:

```text
indoor-plant-disease-detection/
|- app-ui/
|  |- main.py
|- dataset/
|  |- train/
|  |  |- <38 class folders>/
|  |- valid/
|  |  |- <38 class folders>/
|- notebooks/
|  |- 01_data_preprocessing.ipynb
|  |- 02_model_training.ipynb
|  |- 03_model_evaluation.ipynb
|  |- 04_model_optimization.ipynb
|- outputs/
|  |- model_baseline.h5
|  |- model_optimized.tflite
|  |- captured/
|     |- capture_20260309_191509.jpg
|     |- capture_20260310_143350.jpg
|- docs/
|  |- Indoor_Plant_Disease_Detection_FYP_Documentation.md
|  |- Indoor_Plant_Disease_Detection_FYP_Documentation.docx
|  |- generate_fyp_docx.py
|  |- README_DOCUMENTATION_NOTE.txt
```

System roles:

- `app-ui/main.py` contains the complete desktop application, prediction logic, UI theme, screen navigation, model loading, and webcam capture flow.
- `notebooks/01_data_preprocessing.ipynb` prepares and inspects the dataset.
- `notebooks/02_model_training.ipynb` defines and trains the baseline CNN.
- `notebooks/03_model_evaluation.ipynb` evaluates the trained model.
- `notebooks/04_model_optimization.ipynb` converts the baseline model to TensorFlow Lite with quantization.
- `outputs/` stores deployment artifacts and captured camera images.

## 7. Technologies Used

### 7.1 Python

Python is the main programming language used in the project. It is used for data loading, notebook experiments, model training, evaluation, file path handling, and desktop application development. Python is suitable here because it has strong support for machine learning and rapid prototyping.

### 7.2 TensorFlow / Keras

TensorFlow is the main deep learning framework used in the notebooks and desktop app. Keras, which is integrated into TensorFlow, is used to define the CNN architecture, load images from directories, train the model, save the trained model, and perform inference inside the app.

Role in this project:

- dataset loading with `tf.keras.utils.image_dataset_from_directory`
- normalization with `tf.keras.layers.Rescaling`
- model definition with `Sequential`
- training with `model.fit`
- evaluation with `model.evaluate`
- saving/loading the `.h5` model
- TensorFlow Lite conversion

### 7.3 NumPy

NumPy is used for array operations and numerical processing. In the notebooks it is used to handle predictions, true labels, precision, recall, and confusion matrix construction. In the app it is used to convert preprocessed images into arrays before prediction.

### 7.4 Matplotlib

Matplotlib is used in the notebooks for visual analysis. It plots sample images, training and validation accuracy/loss graphs, and the confusion matrix. This helps verify learning behavior and diagnose overfitting or class confusion.

### 7.5 OpenCV

OpenCV is used in two places:

- in the preprocessing and evaluation notebooks to load and manipulate images,
- in the desktop application to access the webcam and capture an image.

Role in this project:

- camera access through `cv2.VideoCapture(0)`
- preview window for live capture
- image reading and resizing in notebooks

### 7.6 Pillow

Pillow is used in the desktop app for opening image files, converting them to RGB, resizing them to the model input size, and showing previews in the Tkinter interface through `ImageTk`.

### 7.7 Tkinter

Tkinter is the GUI framework used for the desktop application. It provides the windows, frames, buttons, labels, message boxes, and page navigation. It is suitable for academic projects because it is built into standard Python installations and supports quick desktop prototyping.

### 7.8 Jupyter Notebook

The machine learning workflow is implemented in Jupyter notebooks. This makes it easier to separate preprocessing, training, evaluation, and optimization into clear stages. The notebooks also preserve code outputs such as dataset counts, training metrics, and evaluation results.

### 7.9 Pathlib and Standard Python Modules

The project uses standard library modules such as `pathlib`, `datetime`, and `typing` for file paths, timestamps, and helper typing hints. These modules support clean and maintainable code organization.

## 8. System Architecture

### 8.1 Overall Workflow

The project follows this end-to-end pipeline:

```text
Dataset folders -> Preprocessing notebook -> Training notebook -> Saved baseline model (.h5)
-> Evaluation notebook -> Optimization notebook (.tflite)
-> Tkinter desktop app -> Image input -> Preprocessing -> Inference -> Result UI
```

### 8.2 Dataset to Training Flow

1. The dataset is stored in `dataset/train` and `dataset/valid`.
2. Class labels are inferred directly from folder names.
3. Images are resized to `224 x 224`.
4. Pixel values are normalized to the range `[0, 1]`.
5. The CNN is trained on the training split.
6. Validation performance is measured on the validation split.
7. The trained model is saved as `model_baseline.h5`.

### 8.3 Training to Application Integration Flow

1. The desktop app starts.
2. `app-ui/main.py` resolves the project root and expected paths.
3. The app loads class names from `dataset/train` by sorting folder names alphabetically.
4. The user selects or captures an image.
5. The app preprocesses the image using the same input size used in training.
6. The app loads the saved Keras model from `outputs/model_baseline.h5`.
7. The model predicts class probabilities.
8. The app selects the highest-probability class and formats the confidence.
9. If confidence is below the threshold, a fallback screen is shown.
10. Otherwise the diagnosis, health status, and advice are shown.

### 8.4 Inference Flow

The inference pipeline in `app-ui/main.py` is:

1. Verify that the selected file exists.
2. Verify that class names are available from `dataset/train`.
3. Verify that Pillow is available.
4. Load the model lazily and cache it.
5. Open the image and convert it to RGB.
6. Resize the image to `224 x 224`.
7. Convert the image into a NumPy array and divide by `255.0`.
8. Add a batch dimension to create shape `(1, 224, 224, 3)`.
9. Run `model.predict(...)`.
10. Take `argmax` as the class index and `max` as the confidence.
11. If confidence is below `0.70`, show a fallback result.
12. If predicted class is `non_leaf`, also show a fallback result.
13. Otherwise show the success result.

### 8.5 Application Screen Flow

The UI screen sequence is:

```text
WelcomeScreen -> HomeScreen -> PreviewScreen -> ResultScreen
```

Navigation behavior:

- The welcome screen introduces the system and starts the workflow.
- The home screen allows upload or camera capture.
- The preview screen lets the user confirm the image.
- The result screen displays the diagnosis or fallback state.
- The header and footer remain visible on every screen.

## 9. Dataset Description

### 9.1 Current Dataset Structure

The dataset is arranged in a standard class-folder structure:

```text
dataset/
|- train/
|  |- Apple___Apple_scab/
|  |- Apple___Black_rot/
|  |- ...
|- valid/
|  |- Apple___Apple_scab/
|  |- Apple___Black_rot/
|  |- ...
```

This structure allows TensorFlow to infer labels directly from folder names.

### 9.2 Train and Validation Usage

- `dataset/train` is used for model learning.
- `dataset/valid` is used for validation and evaluation.

The counts recorded in the preprocessing notebook are:

- Training images: `70,295`
- Validation images: `17,572`
- Total images: `87,867`
- Number of classes: `38`

This is approximately an 80/20 split.

### 9.3 Current Class List

The actual classes detected from the repository are:

- Apple___Apple_scab
- Apple___Black_rot
- Apple___Cedar_apple_rust
- Apple___healthy
- Blueberry___healthy
- Cherry_(including_sour)___Powdery_mildew
- Cherry_(including_sour)___healthy
- Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot
- Corn_(maize)___Common_rust_
- Corn_(maize)___Northern_Leaf_Blight
- Corn_(maize)___healthy
- Grape___Black_rot
- Grape___Esca_(Black_Measles)
- Grape___Leaf_blight_(Isariopsis_Leaf_Spot)
- Grape___healthy
- Orange___Haunglongbing_(Citrus_greening)
- Peach___Bacterial_spot
- Peach___healthy
- Pepper,_bell___Bacterial_spot
- Pepper,_bell___healthy
- Potato___Early_blight
- Potato___Late_blight
- Potato___healthy
- Raspberry___healthy
- Soybean___healthy
- Squash___Powdery_mildew
- Strawberry___Leaf_scorch
- Strawberry___healthy
- Tomato___Bacterial_spot
- Tomato___Early_blight
- Tomato___Late_blight
- Tomato___Leaf_Mold
- Tomato___Septoria_leaf_spot
- Tomato___Spider_mites Two-spotted_spider_mite
- Tomato___Target_Spot
- Tomato___Tomato_Yellow_Leaf_Curl_Virus
- Tomato___Tomato_mosaic_virus
- Tomato___healthy

### 9.4 Class Mapping Logic

Class labels are not stored in a separate file. They are inferred from directory names and then sorted alphabetically. This is important because:

- the training notebook uses TensorFlow directory loading, which sorts class folders,
- the desktop app also sorts folder names from `dataset/train`,
- the model output index must match this exact sorted order.

If folder names are changed, removed, or reordered manually, model predictions can be mapped to the wrong class labels.

### 9.5 Current Dataset Assumptions and Issues

- The dataset does not contain a `non_leaf` class, even though the app contains logic for it.
- The dataset appears derived from a crop leaf disease collection rather than an indoor-only plant dataset.
- The app assumes that the `dataset/train` folder remains available at runtime so it can reconstruct class names.
- There is no explicit metadata file describing label-to-index mapping.

## 10. Data Preprocessing

The preprocessing logic is mainly documented in `notebooks/01_data_preprocessing.ipynb`.

### 10.1 Path Detection

The notebook uses a helper function `find_project_root(...)` to locate the project root by checking for the presence of `dataset/train` and `dataset/valid`. This improves portability when the notebook is opened from different working directories.

### 10.2 Class Detection

The notebook defines `get_class_names(train_dir)` and reads all subdirectories inside `dataset/train`. The class names are sorted alphabetically.

### 10.3 Image Counting

The notebook defines `count_images_per_class(...)` and counts images using the allowed extensions:

```text
.jpg, .jpeg, .png, .bmp, .tif, .tiff
```

This step is useful for checking class balance and confirming that every class exists in both train and validation directories.

### 10.4 Sample Visualization

The notebook uses OpenCV and Matplotlib to display one sample image per class. This is useful for visually confirming that the images and labels match expected leaf categories.

### 10.5 TensorFlow Dataset Loading

The preprocessing notebook uses:

```text
tf.keras.utils.image_dataset_from_directory(...)
```

Configuration used:

- image size: `224 x 224`
- batch size: `32`
- labels: inferred from folder names
- label mode in preprocessing notebook: `int`
- training shuffle: enabled with `seed=42`
- validation shuffle: disabled

### 10.6 Normalization

Images are normalized using:

```text
tf.keras.layers.Rescaling(1.0 / 255)
```

This converts pixel values from `[0, 255]` to `[0, 1]`, which is standard practice for CNN training stability.

### 10.7 Prefetching

The notebook uses `prefetch(tf.data.AUTOTUNE)` to improve input pipeline performance. Prefetching overlaps data preparation and model execution for better throughput.

### 10.8 Batch Verification

The notebook verifies that one batch from both train and validation datasets has shape:

- images: `(32, 224, 224, 3)`
- labels: `(32,)` in preprocessing

This confirms that the dataset loader is generating the expected tensor shape.

### 10.9 Label Handling Across Notebooks

There is a small but valid difference across notebooks:

- preprocessing notebook uses integer labels for inspection,
- training and evaluation notebooks use categorical one-hot labels for `categorical_crossentropy`.

This is not a bug, but it should be understood when reproducing the workflow.

## 11. Model Design and Architecture

### 11.1 Actual Baseline Architecture

The baseline model is a `Sequential` CNN. The architecture was confirmed from both the training notebook and the saved `outputs/model_baseline.h5` metadata.

```text
Input: 224 x 224 x 3
Conv2D(32, 3x3, ReLU)
MaxPooling2D(2x2)
Conv2D(64, 3x3, ReLU)
MaxPooling2D(2x2)
Conv2D(128, 3x3, ReLU)
MaxPooling2D(2x2)
Flatten
Dense(128, ReLU)
Dense(38, Softmax)
```

### 11.2 Layer Details from Saved Model

The evaluated model summary shows:

- total parameters: `11,173,864`
- trainable parameters: `11,173,862`
- non-trainable parameters: `0`
- output classes: `38`

Intermediate output shapes recorded by the evaluation notebook:

- Conv2D -> `(None, 222, 222, 32)`
- MaxPooling2D -> `(None, 111, 111, 32)`
- Conv2D -> `(None, 109, 109, 64)`
- MaxPooling2D -> `(None, 54, 54, 64)`
- Conv2D -> `(None, 52, 52, 128)`
- MaxPooling2D -> `(None, 26, 26, 128)`
- Flatten -> `(None, 86528)`
- Dense -> `(None, 128)`
- Dense -> `(None, 38)`

### 11.3 Why This Structure Was Chosen

This architecture is a straightforward baseline CNN. It is suitable for an academic project because:

- it is easy to understand and explain,
- it demonstrates the core CNN pipeline clearly,
- it can learn spatial image features,
- it is simpler to train than large transfer learning models,
- it is enough to achieve reasonable validation accuracy on the current dataset.

### 11.4 Activation Functions

- `ReLU` is used in convolution and hidden dense layers to introduce non-linearity.
- `Softmax` is used in the output layer to convert raw scores into class probabilities that sum to `1.0`.

### 11.5 How the Number of Classes Is Determined

The number of output units is determined by:

```text
num_classes = len(train_ds.class_names)
```

In the current repository, `num_classes = 38`, so the final dense layer has `38` neurons.

### 11.6 Softmax Output Explanation

Softmax produces a probability distribution over all classes. The class with the highest probability becomes the predicted class. However, softmax confidence is not the same as real-world certainty. A model can still be very confident about a wrong class, especially when it sees an image outside its training distribution.

## 12. Model Training Process

The training pipeline is implemented in `notebooks/02_model_training.ipynb`.

### 12.1 Step-by-Step Training Flow

1. Detect the project root and dataset paths.
2. Load the training and validation datasets using `image_dataset_from_directory`.
3. Resize all images to `224 x 224`.
4. Use `label_mode='categorical'` for one-hot encoded labels.
5. Normalize images using `Rescaling(1.0 / 255)`.
6. Prefetch the datasets.
7. Build the baseline CNN.
8. Compile with Adam optimizer and categorical crossentropy loss.
9. Train the model for `10` epochs.
10. Plot training and validation accuracy/loss.
11. Save the trained model.

### 12.2 Compile Configuration

The actual compile settings are:

```text
optimizer='adam'
loss='categorical_crossentropy'
metrics=['accuracy']
```

### 12.3 Training Configuration

- Epochs: `10`
- Batch size: `32`
- Input size: `224 x 224`
- Number of steps per epoch shown in the notebook: `2197`

### 12.4 Recorded Training Progress

The notebook recorded the following final epoch results:

- Training accuracy at epoch 10: `0.9876`
- Training loss at epoch 10: `0.0404`
- Validation accuracy at epoch 10: `0.9076`
- Validation loss at epoch 10: `0.4912`

The best validation accuracy during training was:

- `0.9247` at epoch 8

This suggests that the model learns the dataset well but may begin to overfit as training continues, because training accuracy keeps improving while validation performance fluctuates.

### 12.5 Model Saving

The training notebook uses:

```text
OUTPUT_DIR = Path('outputs')
model_path = OUTPUT_DIR / 'model_baseline.h5'
model.save(model_path)
```

### 12.6 Important Path Issue

This is one of the most important reproducibility issues in the repository:

- the app expects the model at `outputs/model_baseline.h5` relative to the project root,
- the training notebook saves to `Path('outputs')` relative to the current working directory.

If the notebook is run from inside the `notebooks/` directory, the model may be saved to:

```text
notebooks/outputs/model_baseline.h5
```

The notebook output itself shows this happened during at least one run:

```text
Saved model to: D:\personal\indoor-plant-disease-detection\notebooks\outputs\model_baseline.h5
```

For the desktop app to work, the final model file must be available at:

```text
outputs/model_baseline.h5
```

### 12.7 What Can Go Wrong During Training

- dataset path is not found,
- TensorFlow cannot load the dataset,
- insufficient RAM or long training time,
- model saved to the wrong folder,
- class folders differ between training and runtime,
- training metrics look good but generalization remains limited on new images.

## 13. Model Evaluation

The evaluation pipeline is implemented in `notebooks/03_model_evaluation.ipynb`.

### 13.1 Validation Metrics Reported

The actual notebook outputs are:

- Validation loss: `0.4912`
- Validation accuracy: `0.9076`
- Macro precision: `0.9140`
- Macro recall: `0.9069`
- Average inference time per image: `108.70 ms`
- Baseline model file size: `127.92 MB`

### 13.2 Meaning of Validation Loss

Validation loss measures how far the predicted probability distribution is from the true labels on unseen validation data. Lower loss is generally better. A lower validation loss means the model probabilities align better with correct answers. In this project, a validation loss of `0.4912` indicates useful predictive ability, but it is not low enough to claim perfect calibration or perfect robustness.

### 13.3 Meaning of Validation Accuracy

Validation accuracy measures the percentage of validation images for which the top predicted class matches the true label. In this project, `0.9076` means the model correctly classified about `90.76%` of validation images from the available dataset.

### 13.4 Difference Between Accuracy and Confidence

Accuracy and confidence are not the same:

- accuracy is a dataset-level performance metric,
- confidence is a single-prediction probability score produced by softmax.

The model can be accurate overall but still wrong on specific images. It can also show high confidence on a wrong class, especially when an input image is outside the distribution of the training data.

### 13.5 Why Confidence Can Be High

This project uses a softmax output layer. Softmax always produces a class distribution, even if the input image is poor, unfamiliar, or unrelated. That is why the app adds a confidence threshold of `0.70` to reduce obviously weak predictions.

Observed project behavior supports this point:

- three checked validation images produced confidences of `1.0000`, `0.9964`, and `1.0000`,
- two stored captured images in `outputs/captured/` produced predictions with confidences `0.9849` and `0.8643`.

These numbers show that the model often outputs very strong scores. That is useful for ranking classes, but it does not guarantee real-world correctness on every image.

### 13.6 Current Known Behavior

Based on the repository outputs:

- the model performs strongly on the validation split,
- the model can become highly confident on individual samples,
- the app relies primarily on confidence thresholding to reject weak predictions,
- explicit invalid-image handling through the `non_leaf` class is not fully active because the dataset does not currently contain that class.

### 13.7 Evaluation Visuals

The evaluation notebook also includes:

- a full confusion matrix plotted with Matplotlib,
- class-by-class predictions collected from the validation set.

The confusion matrix is useful for viva discussion, but because there are `38` classes, it is visually dense and harder to read without zooming.

## 14. Desktop Application Overview

The desktop application is implemented entirely in `app-ui/main.py`.

### 14.1 General Structure

The app contains:

- shared configuration and theme settings,
- class-name loading from the dataset,
- model loading and prediction functions,
- webcam capture support,
- reusable UI helpers,
- the main `App` window,
- four screen classes.

### 14.2 Shared Layout

The application uses:

- a shared top header with project branding and status chips,
- a central body area where screens are raised one at a time,
- a shared footer with project title and offline note.

The layout intentionally avoids scrolling and instead uses frame-based navigation.

### 14.3 Welcome Page

The welcome page provides:

- project introduction,
- "Start Diagnosis" button,
- benefit highlights,
- simple three-step workflow explanation.

This page is mainly a presentation layer for the first impression.

### 14.4 Start Diagnosis / Home Page

The home page provides:

- upload image button,
- capture image button,
- capture guidelines,
- model readiness panel,
- class count indicator,
- dataset readiness indicator,
- model file readiness indicator,
- explanation of next steps.

### 14.5 Preview Page

The preview page provides:

- large responsive image preview box,
- file name,
- file size,
- image dimensions,
- quality checklist,
- "Change Image" button,
- "Analyze Image" button.

If Pillow is missing, the page shows a preview-unavailable message instead of the image.

### 14.6 Result Page

The result page has two modes:

- success mode
- fallback mode

Success mode shows:

- detected condition,
- health status badge,
- interpretation text,
- confidence,
- advice.

Fallback mode shows:

- analysis unavailable badge,
- reason message,
- file reminder,
- tips for getting a better image.

### 14.7 Fallback Handling

Fallback output is used when:

- no valid image is selected,
- class names are unavailable,
- Pillow is missing,
- the model cannot be loaded,
- the confidence is below `0.70`,
- the predicted class is `non_leaf`.

### 14.8 Shared Header and Footer

The shared header and footer are implemented across all screens. This gives the app a consistent identity and keeps navigation visually stable.

## 15. Features of the Application

The current application supports the following features:

- image upload from local storage,
- image capture from webcam,
- local storage of captured images in `outputs/captured/`,
- image preview before analysis,
- automatic resizing to the model input size,
- model prediction using TensorFlow/Keras,
- confidence display with labels such as High / Moderate / Low,
- health status display,
- short recommendation text,
- fallback handling for low confidence or invalid analysis conditions,
- offline local processing with no account or internet requirement,
- persistent header and footer across screens.

Important implementation notes:

- The app uses a cached loaded model for repeated predictions.
- Confidence is displayed using capped formatting so values below exact `1.0` do not display as `100.0%`.
- The app currently does not use the available TFLite model for inference.
- There is no scroll behavior implemented; the UI depends on fixed screen layouts.

## 16. Step-by-Step Installation Guide

This section is written for beginners.

### 16.1 Install Python

1. Install Python from a source appropriate for your system.
2. During installation, ensure Python is added to PATH if your installer offers that option.
3. Verify installation:

```text
python --version
```

### 16.2 Open the Project Folder

Open PowerShell or Command Prompt and move to the project root:

```text
cd D:\personal\indoor-plant-disease-detection
```

### 16.3 Optional: Create a Virtual Environment

```text
python -m venv .venv
.venv\Scripts\activate
```

### 16.4 Install Required Packages

```text
pip install tensorflow numpy pillow opencv-python matplotlib notebook
```

Notes:

- `tkinter` is usually included with standard Python on Windows.
- `notebook` is needed to run the Jupyter notebooks locally.
- TensorFlow runs on CPU in the inspected environment.

### 16.5 Confirm Folder Placement

Make sure the following folders and files exist:

```text
dataset/train/
dataset/valid/
outputs/model_baseline.h5
app-ui/main.py
```

### 16.6 Dataset Placement

The dataset must remain under:

```text
dataset/train/<class folders>
dataset/valid/<class folders>
```

Do not flatten the dataset into a single folder because the code depends on the class-based folder structure.

### 16.7 Model Placement

The desktop app expects the trained model at:

```text
outputs/model_baseline.h5
```

If training created the model under `notebooks/outputs/`, copy or move it to `outputs/`.

## 17. Dependencies

### 17.1 Core Runtime Dependencies

- Python
- TensorFlow
- NumPy
- Pillow
- OpenCV
- Tkinter

### 17.2 Training and Evaluation Dependencies

- Matplotlib
- Jupyter Notebook

### 17.3 Standard Library Modules Used

- pathlib
- datetime
- typing
- tkinter.filedialog
- tkinter.messagebox

### 17.4 Requirements-Style Installation Section

```text
tensorflow
numpy
pillow
opencv-python
matplotlib
notebook
```

### 17.5 Suggested Single Install Command

```text
pip install tensorflow numpy pillow opencv-python matplotlib notebook
```

### 17.6 Optional Dependency Note

If you want to regenerate the Word documentation in this repository using the provided helper script, no external package is required because the script creates a basic `.docx` file using Python standard libraries only.

## 18. Step-by-Step Guide to Train the Model

### 18.1 Start Jupyter Notebook

From the project root:

```text
jupyter notebook
```

If the command is not found:

```text
python -m notebook
```

### 18.2 Run the Notebooks in Order

Recommended order:

1. `notebooks/01_data_preprocessing.ipynb`
2. `notebooks/02_model_training.ipynb`
3. `notebooks/03_model_evaluation.ipynb`
4. `notebooks/04_model_optimization.ipynb`

### 18.3 What to Check Before Training

- `dataset/train` exists
- `dataset/valid` exists
- images are inside class folders
- TensorFlow imports correctly
- enough disk space is available for model files

### 18.4 How to Know Training Is Running Correctly

Expected signs:

- notebook prints the correct project root,
- notebook prints `Found 70295 files belonging to 38 classes.`,
- notebook prints `Found 17572 files belonging to 38 classes.`,
- training begins with `Epoch 1/10`,
- each epoch shows around `2197/2197` steps.

### 18.5 After Training

The notebook saves the model as:

```text
outputs/model_baseline.h5
```

But remember the current notebook code uses a relative path. Confirm the actual saved location after training.

### 18.6 How to Confirm the Model Exists

Check for the file:

```text
outputs/model_baseline.h5
```

If it does not exist there, search for:

```text
notebooks/outputs/model_baseline.h5
```

### 18.7 Optimization Step

Run `notebooks/04_model_optimization.ipynb` after the baseline model is ready. It generates:

```text
outputs/model_optimized.tflite
```

The notebook reports a size reduction from `127.92 MB` to `10.67 MB`, which is a `91.66%` reduction.

## 19. Step-by-Step Guide to Run the Application

### 19.1 Open the Project Root

```text
cd D:\personal\indoor-plant-disease-detection
```

### 19.2 Run the App

```text
python .\app-ui\main.py
```

### 19.3 What Should Happen

- the Tkinter window opens,
- the welcome screen appears,
- header and footer are visible,
- "Start Diagnosis" takes the user to the home screen.

### 19.4 How to Test Upload

1. Click `Start Diagnosis`.
2. Click `Upload Image`.
3. Select a supported image file.
4. Verify that the preview screen appears.

### 19.5 How to Test Camera Capture

1. Click `Capture Image`.
2. A webcam window should open.
3. Press `SPACE` to capture.
4. Press `ESC` to cancel.
5. Captured images should be saved inside `outputs/captured/`.

### 19.6 How to Test Prediction

1. Select an image.
2. On the preview screen, click `Analyze Image`.
3. Wait for prediction.
4. Confirm that the result screen displays either:
   - success mode with diagnosis, or
   - fallback mode with guidance.

## 20. Step-by-Step Guide to Use the Application

### 20.1 Upload Image Workflow

1. Launch the app.
2. Click `Start Diagnosis`.
3. Choose `Upload Image`.
4. Select a clear image of a single leaf.
5. Review the image on the preview screen.
6. Click `Analyze Image`.

### 20.2 Camera Capture Workflow

1. Launch the app.
2. Click `Start Diagnosis`.
3. Choose `Capture Image`.
4. Position the leaf clearly in front of the camera.
5. Press `SPACE` to capture.
6. Review the captured image on the preview screen.
7. Click `Analyze Image`.

### 20.3 How to Read the Result

The result screen shows:

- detected class name,
- confidence score,
- health status,
- interpretation,
- recommendation.

### 20.4 How to Interpret Confidence

- High confidence means the predicted class probability is relatively strong.
- Moderate confidence means the model has a noticeable preference but not extreme certainty.
- Low confidence means the result should be treated carefully.

In this project, any prediction below `0.70` is rejected and shown as fallback.

### 20.5 How to Restart Analysis

From the result screen:

- click `New Analysis` to choose another image,
- click `Back to Preview` if you want to review the same image again.

## 21. Troubleshooting Guide

### 21.1 Model File Not Found

Symptom:

- the app cannot load the model,
- a fallback or error is shown,
- logs indicate missing `outputs/model_baseline.h5`.

Cause:

- model file was not trained,
- model was saved to `notebooks/outputs/` instead of `outputs/`.

Fix:

- confirm the model exists,
- move or copy it to `outputs/model_baseline.h5`.

### 21.2 Dataset Path Not Found

Symptom:

- class names are unavailable,
- home screen shows dataset missing or empty,
- app cannot map prediction indices to labels.

Cause:

- `dataset/train` or `dataset/valid` is missing,
- project root detection failed,
- dataset was moved outside the repository structure.

Fix:

- restore the `dataset/` folder structure,
- keep `train/` and `valid/` inside `dataset/`.

### 21.3 Predicted Class Index Out of Range

Symptom:

- app raises or logs `Predicted class index is out of range.`

Cause:

- model outputs and class folder list do not match,
- training-time classes differ from runtime dataset classes.

Fix:

- use the same dataset structure that was used during training,
- do not rename or reorder class folders after training,
- retrain the model if class folders changed.

### 21.4 Wrong Class Mapping

Symptom:

- prediction seems to map to the wrong disease name.

Cause:

- class order mismatch between training and runtime,
- runtime folder names changed,
- a class folder was added or removed after training.

Fix:

- keep the dataset folder names unchanged,
- consider storing a permanent class-label file in future versions.

### 21.5 Camera Not Opening

Symptom:

- capture window does not appear,
- warning message says camera is unavailable.

Cause:

- webcam not connected,
- camera permission issue,
- OpenCV is missing,
- another application is already using the camera.

Fix:

- reconnect or free the camera,
- install OpenCV,
- restart the app.

### 21.6 OpenCV Missing

Symptom:

- camera capture feature does not work.

Fix:

```text
pip install opencv-python
```

### 21.7 Pillow Missing

Symptom:

- preview is unavailable,
- image loading fails in the app.

Fix:

```text
pip install pillow
```

### 21.8 TensorFlow Warning About Compiled Metrics

Symptom:

- warning appears when loading the model:
- `compiled metrics have yet to be built`

Meaning:

- this warning is common when loading a compiled Keras model before evaluation,
- it does not necessarily mean the model is broken.

Fix:

- safe to ignore for inference-only usage,
- the app already loads the model with `compile=False`.

### 21.9 TensorFlow GPU Support Warning on Windows

Symptom:

- warning indicates GPU support is not available on native Windows for newer TensorFlow versions.

Meaning:

- the project can still run on CPU,
- this is a performance note, not a fatal error.

Fix:

- continue on CPU, or
- use WSL2 / other supported acceleration methods if needed.

### 21.10 UI Clipping or Small Window Issues

Symptom:

- content looks crowded or clipped.

Cause:

- window smaller than intended,
- display scaling issues.

Fix:

- maximize the application,
- keep the window above the minimum size `980 x 680`.

### 21.11 Non-Leaf Image Problems

Symptom:

- unrelated images still receive a disease prediction.

Cause:

- the model is forced to choose one of the 38 classes,
- the current dataset does not include a true `non_leaf` class.

Fix:

- use clear leaf images only,
- add a `non_leaf` class in future dataset versions,
- raise the confidence threshold if too many weak predictions occur.

### 21.12 Wrong Save Path for Model

Symptom:

- training completed successfully but the app still says model is missing.

Cause:

- training notebook saved to `notebooks/outputs/`.

Fix:

- move the trained file into the root `outputs/` folder or update the notebook save path to `PROJECT_ROOT / 'outputs'`.

### 21.13 Outputs Folder Confusion

Current repository behavior:

- `outputs/` at the project root is the runtime location used by the app and evaluation notebook,
- `notebooks/outputs/` may be created accidentally during training if the notebook is run from its own directory.

Use the project-root `outputs/` folder as the final source of truth for deployment.

## 22. Testing Checklist

Use this checklist before demonstration or submission:

- App launches without crashing.
- Welcome screen is visible.
- `Start Diagnosis` button opens the home screen.
- Upload dialog opens correctly.
- A valid image moves to the preview screen.
- Preview image displays correctly.
- File name, file size, and dimensions appear.
- Webcam window opens when `Capture Image` is pressed.
- `SPACE` captures and stores an image.
- `ESC` cancels capture safely.
- Model file loads successfully.
- Prediction completes on a sample validation image.
- Result page shows diagnosis, confidence, and advice.
- Low-confidence or invalid analysis path shows fallback UI.
- `New Analysis` returns to the home screen.
- `Back to Preview` returns to the preview screen.
- Header and footer remain visible across screens.

## 23. Limitations

The current repository has the following limitations:

- The dataset is not truly indoor-only. It includes many crop leaf classes.
- There is no real `non_leaf` class in the dataset, even though the app contains code for it.
- The model is a simple baseline CNN, not a transfer learning model.
- No data augmentation is implemented in the visible training pipeline.
- The model can produce high confidence on out-of-distribution images.
- Confidence values are not calibrated beyond thresholding and display formatting.
- The application depends on the runtime dataset folder to rebuild class names.
- The desktop app uses the `.h5` model, not the optimized `.tflite` model.
- The system is desktop-only in its current user-facing form.
- There is no persistent history, user management, or automated reporting export.
- There is no formal unit testing or integration test suite.
- The top docstring in `app-ui/main.py` still describes the UI as a prototype with placeholder inference, even though the current code loads a real model. This is a documentation inconsistency inside the codebase.

## 24. Future Enhancements

Practical future improvements for this exact project include:

- add a true `non_leaf` class for invalid image rejection,
- collect a dataset that is specifically focused on indoor houseplants,
- use transfer learning models such as MobileNet, EfficientNet, or ResNet,
- apply data augmentation for better generalization,
- save and load a fixed class-label mapping file,
- integrate the existing TFLite model into the desktop app,
- convert the solution into a mobile app for Android or cross-platform deployment,
- improve confidence calibration,
- provide richer recommendations and care guidance,
- add image history and result logging,
- include cloud sync or online backup if required,
- add explainability visualizations for viva and user trust,
- export prediction reports as PDF or CSV.

## 25. Conclusion

This project successfully demonstrates the end-to-end development of a plant disease detection system using deep learning and local desktop inference. The repository includes a complete workflow: organized dataset, preprocessing notebook, training notebook, evaluation notebook, optimization notebook, trained baseline model, optimized TFLite model, and a Tkinter desktop application for practical use.

From an academic perspective, the project is valuable because it clearly shows how machine learning moves from experimentation to deployment. It also gives strong discussion points for data organization, CNN design, evaluation metrics, confidence interpretation, deployment constraints, and future optimization.

From a practical perspective, the application provides a simple offline diagnosis workflow that can assist students and beginner users. Although the current dataset and model have limitations, the project establishes a strong baseline that can be extended into a more robust and domain-specific indoor plant health assistant.

## 26. Viva / Presentation Preparation Notes

### 26.1 Likely Viva Questions and Answers

1. What is the main aim of this project?

To detect plant leaf disease classes from images using a deep learning model and present the result through a desktop application that runs locally on the device.

2. Why did you use deep learning instead of traditional image processing only?

Because disease patterns vary in texture, color, and shape. CNNs learn these features automatically from data and are more flexible than handcrafted rules.

3. Which model architecture is used in the project?

A baseline sequential CNN with three convolution layers, three max-pooling layers, one flatten layer, one dense hidden layer of 128 units, and a 38-class softmax output layer.

4. What is the input size of the model?

The model input size is `224 x 224 x 3`.

5. How are class labels determined?

They are inferred from the dataset folder names and sorted alphabetically. The app repeats the same sorted-folder logic at runtime.

6. What accuracy did the model achieve?

The evaluation notebook reports validation accuracy `0.9076`, macro precision `0.9140`, and macro recall `0.9069`.

7. What is the difference between confidence and accuracy?

Accuracy is the overall percentage of correct predictions on the validation set. Confidence is the probability score for a single prediction. A prediction can have high confidence and still be wrong.

8. Why does the app have a fallback result?

Because the classifier always outputs some class. The fallback screen reduces misleading predictions when confidence is below the chosen threshold or when the input cannot be analyzed properly.

9. Is the project really using Edge AI?

Yes, in the sense that inference is performed locally on the device without cloud dependency. In addition, a quantized TFLite model has been created. However, the current app still uses the baseline `.h5` model rather than the TFLite file.

10. What are the main limitations of the current system?

The dataset is not truly indoor-only, there is no real `non_leaf` class, the model is a simple baseline CNN, and the app still depends on the dataset folders for class names.

11. Why is there a TensorFlow Lite model if the app uses the H5 model?

The TFLite model is part of the optimization stage and demonstrates deployment readiness for lighter edge inference, but it has not yet been integrated into the desktop UI.

12. What improvement would you implement first after this submission?

I would first add a true `non_leaf` class and a fixed class-label mapping file, because that would improve runtime reliability and reduce incorrect diagnosis on unrelated images.

## 27. Notes for Final Submission

- No README file or project note file was found in the inspected repository root, so this documentation was derived directly from the code, notebooks, dataset structure, and saved artifacts.
- No curated screenshots were found in the repository. Screenshots can be added later to the documentation if required by the university.
- The current documentation reflects the repository state inspected on March 11, 2026.
