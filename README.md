# Indoor Plant Disease Detection App

## 1. Project Overview

This project is a Flutter mobile application that analyzes a plant leaf image and predicts a disease class using a TensorFlow Lite model running on the device.

The project appears to have been built as a Final Year Project (FYP) style plant health assistant. It combines:

- a Flutter mobile app for the user interface
- a TensorFlow Lite model for offline image classification
- local history saving using `shared_preferences`
- optional Supabase authentication, remote scan history, and image upload
- preserved Python notebooks and scripts for dataset preprocessing, training, evaluation, and model conversion

### What the app does

The user selects a leaf image from the camera or gallery, reviews the image, and starts AI analysis. The app preprocesses the image, runs TensorFlow Lite inference locally, maps the prediction to a readable disease name, and shows a result screen with:

- predicted disease name
- confidence score
- short explanation
- treatment/care guidance
- save-to-history option

If the user saves the result:

- it is always stored locally on the device
- if Supabase is configured and the user is logged in, the app also tries to upload the image and save history remotely

### Important accuracy note

Although the app name says "Indoor Plant Disease Detection", the current trained classes come from a PlantVillage-style crop disease dataset. That means the deployed model is not specifically trained on real indoor houseplant photos. Real-world performance may vary, especially with:

- indoor lighting
- cluttered backgrounds
- leaf angles not seen during training
- plant species not included in the dataset

## 2. Main Features

The sections below list only features that are actually implemented in the current codebase.

### Implemented features

- Flutter mobile app UI
- Image selection from gallery
- Image capture from camera
- Image preview before analysis
- On-device TensorFlow Lite inference
- Disease label prediction
- Confidence score display
- Result screen with short explanation and care tips
- Save result to local history
- Local scan history display
- Optional email/password authentication with Supabase
- Optional remote scan history loading from Supabase
- Optional image upload to Supabase Storage
- Logout button when Supabase auth is enabled


## 3. Technologies Used

### Flutter / Dart

- Flutter
- Dart
- Material 3 UI
- Named-route navigation

### Flutter packages used in `pubspec.yaml`

- `flutter`
- `flutter_litert`
- `google_fonts`
- `image_picker`
- `path`
- `shared_preferences`
- `supabase_flutter`

### Python / AI / ML

These are used in the notebooks and scripts preserved in the repository.

- Python
- TensorFlow / Keras
- TensorFlow Lite conversion
- OpenCV (`cv2`) in notebooks
- Matplotlib in notebooks

### Android / Build tools

- Android SDK
- Gradle
- Kotlin
- Java 17 for Android build config

### Backend / Cloud

- Supabase Authentication
- Supabase Database table for scan history
- Supabase Storage bucket for uploaded scan images

## 4. Complete Setup Guide: How to Run on a Different PC

This section explains how to run the project from scratch on another computer.

### A. Required software installation

Install the following tools first.

#### For Flutter app development

1. Flutter SDK
2. Android Studio
3. Android SDK
4. Android SDK Command-line Tools
5. A device target:
   - Android emulator, or
   - physical Android phone
6. Git

#### For Android release builds

1. Java / JDK
2. `keytool` for generating a signing key if you plan to sign release builds properly

#### For Python / ML workflow

Install Python only if you want to inspect notebooks, retrain the model, evaluate the model, or convert the model again.

Recommended:

1. Python 3.x
2. Jupyter Notebook or VS Code with notebook support
3. TensorFlow
4. OpenCV
5. Matplotlib

### B. Flutter setup

After installing Flutter and Android Studio:

1. Open a terminal.
2. Check installation:

```bash
flutter doctor
```

3. Accept Android licenses:

```bash
flutter doctor --android-licenses
```

4. If Windows shows symlink or Developer Mode issues:
   - Open Windows Settings
   - Go to `Privacy & security` -> `For developers`
   - Enable `Developer Mode`

5. To use a physical Android phone:
   - Enable Developer Options on the phone
   - Enable USB Debugging
   - Connect the phone by USB
   - Confirm the authorization popup on the phone

6. Check connected devices:

```bash
flutter devices
```

### C. Project setup

#### 1. Get the project

Clone with Git or copy the project folder to your PC.

```bash
git clone <your-repository-url>
cd indoor-plant-disease-detection-app
```

If you did not clone from Git, simply open a terminal in the project root folder.

#### 2. Install Flutter packages

```bash
flutter pub get
```

#### 3. Verify important assets exist

Make sure these files are present:

- `assets/ml/model_optimized.tflite`
- `assets/ml/labels.json`
- `assets/data/disease_profiles.json`

These assets are declared in `pubspec.yaml` and are required by the app.

#### 4. Configure Supabase if you want auth + cloud history

The app reads client-side values from:

- `lib/core/config/supabase_config.dart`

The current file contains placeholder/default-style values in code. Before using your own project, replace them with your own:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

Preferred approach:

- pass them as Dart define values during build/run, or
- replace the placeholder defaults manually for your local environment

Example:

```bash
flutter run --dart-define=SUPABASE_URL=YOUR_SUPABASE_URL --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

If Supabase is not configured correctly, the app still runs, but:

- auth is skipped
- home page opens directly
- history remains local-only

#### 5. Run the app

```bash
flutter run
```

Or run with Supabase values:

```bash
flutter run --dart-define=SUPABASE_URL=YOUR_SUPABASE_URL --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

### D. Common commands

```bash
flutter doctor
flutter doctor --android-licenses
flutter pub get
flutter devices
flutter run
flutter clean
flutter build apk --release
flutter build appbundle
```

### E. Common errors and fixes

#### Android SDK not found

Fix:

- Install Android Studio
- Open SDK Manager
- Install Android SDK
- Re-run `flutter doctor`

#### `sdkmanager` not found

Fix:

- Install Android SDK Command-line Tools from Android Studio SDK Manager
- Make sure Android SDK paths are configured correctly

#### NDK `source.properties` missing

The Android project specifies an NDK version in `android/app/build.gradle.kts`.

Fix:

- Open Android Studio SDK Manager
- Install the required NDK version
- If needed, install side-by-side NDK packages

#### Developer Mode / symlink issue on Windows

Fix:

- Enable Windows Developer Mode
- Restart terminal and try again

#### Phone not detected

Fix:

- Enable USB debugging
- Install phone USB drivers if needed
- Use `flutter devices`
- Confirm device authorization popup

#### Supabase RLS blocking history insert or select

Fix:

- Create correct RLS policies for `scan_history`
- Make sure authenticated users can read and insert only their own rows
- Make sure storage bucket policies also allow upload/read as needed

#### Model asset not found

Fix:

- Make sure `pubspec.yaml` lists the asset
- Make sure the file exists at `assets/ml/model_optimized.tflite`
- Run `flutter clean`
- Run `flutter pub get`
- Run the app again

## 5. Environment Configuration

### Where configuration is stored

Supabase client configuration is stored in:

- `lib/core/config/supabase_config.dart`

This file uses:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

through `String.fromEnvironment(...)`.

### What must be changed before real deployment

You should replace or provide:

- `YOUR_SUPABASE_URL`
- `YOUR_SUPABASE_ANON_KEY`

Manual value note:

```text
TODO: Replace client Supabase values with your own project values before production use.
```

### What should not be committed publicly

Do not commit:

- Supabase service role key
- database admin passwords
- personal production secrets

### Important security note

- The Supabase anon key is acceptable for a Flutter client app.
- The Supabase service role key must never be used inside Flutter code.

### Current limitation in this repository

The current `supabase_config.dart` file contains hardcoded default values instead of a dedicated `.env` file system. That should be treated carefully before sharing or deploying the project.

## 6. Supabase Setup Guide

Supabase is optional in this project. If it is not configured, the app still works with local-only history.

### Step 1: Create a Supabase project

1. Go to Supabase
2. Create a new project
3. Copy:
   - project URL
   - anon public key

### Step 2: Enable email authentication

The app uses email/password authentication only.

Enable:

- Email auth provider

### Step 3: Create the `scan_history` table

The app expects a table named:

- `scan_history`

Based on the actual Dart code, the app reads/writes these fields:

- `id`
- `user_id`
- `disease_name`
- `confidence`
- `created_at`
- `image_url`

### Recommended SQL example

This SQL matches the fields the app actually uses.

```sql
create table if not exists public.scan_history (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  disease_name text not null,
  confidence double precision not null default 0,
  created_at timestamptz not null default now(),
  image_url text
);
```

### Step 4: Enable Row Level Security

```sql
alter table public.scan_history enable row level security;
```

### Step 5: Recommended RLS policies

The app inserts history using the current authenticated user's `user_id` and fetches rows filtered by `user_id`.

#### Select own history

```sql
create policy "Users can view their own scan history"
on public.scan_history
for select
to authenticated
using (auth.uid() = user_id);
```

#### Insert own history

```sql
create policy "Users can insert their own scan history"
on public.scan_history
for insert
to authenticated
with check (auth.uid() = user_id);
```

#### Optional delete own history

The current Flutter app does not delete history records, but if you want future support:

```sql
create policy "Users can delete their own scan history"
on public.scan_history
for delete
to authenticated
using (auth.uid() = user_id);
```

### Step 6: Create the Storage bucket

The app uploads images to a bucket named:

- `scan-images`

This bucket name comes from:

- `lib/features/history/data/datasources/history_storage_datasource.dart`

### Storage notes

The app currently calls `getPublicUrl(...)`, which means:

- the bucket should be public, or
- you must later modify the code to use signed URLs instead

### How the app saves history

When the user taps `Save result`:

1. the result is saved locally first
2. if Supabase auth is enabled and the user is logged in:
   - the image is uploaded to `scan-images`
   - a row is inserted into `scan_history`

### How the app reads history

- If the user is not logged in: local history is loaded from `SharedPreferences`
- If the user is logged in and Supabase is enabled: remote history is loaded from `scan_history`

### Important current behavior

In the present code:

- authenticated history page reads remote history only
- local and remote history are not merged automatically

So if remote save fails, the item may exist locally but not appear on the authenticated history screen.

## 7. Dataset Explanation

The active dataset folder is:

- `dataset/`

### Current dataset structure

```text
dataset/
  train/
    <class folders>
  valid/
    <class folders>
```

### What `train` means

`train/` contains the images used to train the model.

### What `valid` means

`valid/` contains validation images used during evaluation while developing the model.

### Current repository status

The active dataset directory does not contain a separate `test/` folder.

### Why test data matters

A proper `test` set is important because:

- training data teaches the model
- validation data helps tune the model
- test data checks final real performance on unseen data

If test data is skipped, final model performance can look better than it really is.

### Current dataset size observed in this repository

- 38 classes
- about 70,295 training images
- about 17,572 validation images

### Limitation

The dataset is based on crop disease classes and not specifically real-world indoor houseplant mobile photos. That can reduce performance when users scan everyday indoor plants.

## 8. AI Model Explanation

### Model type

The training notebook shows a simple baseline CNN built with Keras:

- convolution layers
- max pooling
- dense layer
- softmax output

This baseline model is saved as:

- `outputs/model_baseline.h5`

### Training flow

The preserved notebook flow is:

1. `01_data_preprocessing.ipynb`
   - detect classes
   - count images
   - visualize samples
   - build TensorFlow datasets
   - resize to `224x224`
   - normalize to `[0, 1]`

2. `02_model_training.ipynb`
   - load datasets
   - build baseline CNN
   - train model
   - save `.h5` model

3. `03_model_evaluation.ipynb`
   - evaluate on validation set
   - compute accuracy
   - compute macro precision and recall
   - visualize confusion matrix
   - check approximate inference time

4. `04_model_optimization.ipynb`
   - convert baseline model to TensorFlow Lite
   - apply dynamic range quantization
   - compare file sizes

### TensorFlow Lite conversion

Conversion logic is also preserved in:

- `scripts/convert_model_to_tflite.py`

It:

- loads `outputs/model_baseline.h5`
- converts it to TFLite
- enables `tf.lite.Optimize.DEFAULT`
- writes `outputs/model_optimized.tflite`
- optionally syncs the model to `assets/ml/model_optimized.tflite`

### Deployed model and labels

Runtime model used by Flutter:

- `assets/ml/model_optimized.tflite`

Runtime labels used by Flutter:

- `assets/ml/labels.json`

The labels file contains:

- model output index
- raw class label
- display name
- healthy/not healthy flag
- disease profile lookup key

### Preprocessing used by the app

In Flutter, preprocessing is implemented in:

- `lib/features/diagnosis/data/services/image_preprocessor.dart`

The app:

1. reads image bytes
2. decodes the image
3. resizes it to `224 x 224`
4. converts pixel values from RGBA to RGB
5. normalizes RGB values by dividing by `255.0`
6. reshapes to `[1, 224, 224, 3]`

### Prediction and confidence flow

1. Flutter loads the TFLite model
2. Flutter loads label metadata from `labels.json`
3. The app runs inference on the preprocessed tensor
4. Output probabilities are sorted from highest to lowest
5. Top predictions are built
6. The best result is mapped to a readable disease label
7. The result is checked against a confidence threshold of `0.70`
8. If confidence is too low, the app shows an unclear/low-confidence result instead of pretending certainty

### Treatment and explanation flow

The predicted label includes a `diseaseKey`, which is used to look up:

- description
- symptoms
- treatment
- next steps

from:

- `assets/data/disease_profiles.json`

### Current model limitations

- Not specifically trained for indoor plant species
- Real mobile photos may differ from training images
- No separate deployed test-set validation inside app
- Background clutter can affect classification
- Lighting and blur can reduce confidence
- Some labels use generic fallback disease profile text

## 9. Application Architecture

### High-level architecture

The project uses a feature-based Flutter folder structure. The app is mostly local-first, with optional cloud features through Supabase.

### Simple flow diagram

```text
Flutter App
-> Auth Gate
-> Home Screen
-> Camera / Gallery
-> Image Preview
-> TFLite Model
-> Result Screen
-> Local History
-> Optional Supabase History + Storage
```

### Layer explanation

#### UI layer

Located mainly in:

- `lib/features/*/presentation/`
- `lib/shared/widgets/`

This layer shows pages, buttons, cards, and navigation.

#### Service / data layer

Located in:

- `lib/features/*/data/`
- `lib/core/services/`

This layer handles:

- image picking
- local storage
- Supabase auth/database/storage
- TFLite inference
- result mapping

#### Model / inference layer

Located in:

- `lib/features/diagnosis/domain/`
- `lib/features/diagnosis/data/services/`
- `assets/ml/`

This layer contains:

- diagnosis result models
- labels
- TFLite runtime model
- preprocessing and inference logic

#### Backend / database layer

There is no custom backend server in this repository.

Cloud responsibilities are handled by:

- Supabase Auth
- Supabase Database
- Supabase Storage

#### Local vs cloud responsibilities

Local:

- image selection
- TensorFlow Lite inference
- result display
- local history saving

Cloud:

- email/password login
- remote history records
- scan image upload

## 10. Folder Structure

Below is a simplified tree of the real project structure.

```text
.
├── android/
├── assets/
│   ├── data/
│   │   └── disease_profiles.json
│   ├── images/
│   └── ml/
│       ├── labels.json
│       └── model_optimized.tflite
├── archive/
│   ├── desktop_ui_reference/
│   ├── docs_reference/
│   ├── runtime_artifacts/
│   └── scratch/
├── dataset/
│   ├── train/
│   └── valid/
├── docs/
│   ├── Indoor_Plant_Disease_Detection_FYP_Documentation.md
│   ├── Indoor_Plant_Disease_Detection_FYP_Documentation.docx
│   ├── README_DOCUMENTATION_NOTE.txt
│   └── generate_fyp_docx.py
├── ios/
├── lib/
│   ├── app/
│   ├── core/
│   ├── features/
│   │   ├── auth/
│   │   ├── diagnosis/
│   │   ├── history/
│   │   ├── home/
│   │   └── scan/
│   ├── shared/
│   └── main.dart
├── notebooks/
│   ├── 01_data_preprocessing.ipynb
│   ├── 02_model_training.ipynb
│   ├── 03_model_evaluation.ipynb
│   └── 04_model_optimization.ipynb
├── outputs/
│   ├── model_baseline.h5
│   └── model_optimized.tflite
├── scripts/
│   └── convert_model_to_tflite.py
├── test/
│   └── widget_test.dart
├── pubspec.yaml
└── README.md
```

### Folder purpose summary

- `android/`: Android platform runner and build configuration
- `assets/`: model files, label mapping, and disease metadata used by the app
- `archive/`: old desktop-era code and generated reference artifacts
- `dataset/`: training and validation image dataset
- `docs/`: current formal project documentation
- `ios/`: iOS platform runner and configuration
- `lib/`: active Flutter app source code
- `notebooks/`: ML workflow notebooks
- `outputs/`: trained and converted model outputs
- `scripts/`: Python helper scripts for model conversion
- `test/`: Flutter test files

## 11. Important File-by-File Explanation

This section focuses on the files that matter most for understanding the project.

### Root files

#### `pubspec.yaml`

Purpose:

- defines Flutter dependencies
- registers model and metadata assets

Important because:

- without the listed assets, model loading will fail
- package list explains app capabilities like image picking and Supabase

#### `README.md`

Purpose:

- main project documentation for evaluators and developers

### Entry point and app shell

#### `lib/main.dart`

Purpose:

- app entry point

Main logic:

- calls `WidgetsFlutterBinding.ensureInitialized()`
- initializes Supabase through `SupabaseBootstrap.initialize()`
- starts the Flutter app

Connection to app flow:

- this is where every app run begins

#### `lib/app/app.dart`

Purpose:

- defines the top-level `PlantDiseaseApp`

Main logic:

- creates `MaterialApp`
- sets title
- applies app theme
- connects router

#### `lib/app/router.dart`

Purpose:

- defines named routes and route transitions

Routes used:

- `/` -> auth gate
- `/auth` -> login/signup
- `/preview` -> image preview
- `/result` -> diagnosis result
- `/history` -> history page

#### `lib/app/theme.dart`

Purpose:

- builds the application theme

Main logic:

- Material 3 theme setup
- typography with `google_fonts`
- button, chip, app bar, input, and card styles

#### `lib/app/design_tokens.dart`

Purpose:

- central visual constants

Contains:

- colors
- gradients
- spacing
- radii
- shadows

### Core configuration and utilities

#### `lib/core/config/supabase_config.dart`

Purpose:

- stores Supabase URL and anon key access logic

Main logic:

- reads `SUPABASE_URL`
- reads `SUPABASE_ANON_KEY`
- exposes `isConfigured`

Important note:

- this is the main file to review when setting up Supabase on another machine

#### `lib/core/services/supabase/supabase_bootstrap.dart`

Purpose:

- initializes Supabase only when config is available

Main logic:

- checks config
- calls `Supabase.initialize(...)`
- tracks initialization state

#### `lib/core/services/supabase/supabase_client_provider.dart`

Purpose:

- provides access to `Supabase.instance.client`

#### `lib/core/constants/app_constants.dart`

Purpose:

- shared runtime constants

Important values:

- app title
- model input size = `224`
- confidence threshold = `0.70`
- top prediction count = `3`
- max local history entries = `50`

#### `lib/core/constants/asset_paths.dart`

Purpose:

- central paths for:
  - TFLite model
  - labels
  - disease profiles

#### `lib/core/utils/result_formatters.dart`

Purpose:

- formats confidence values as percentages

#### `lib/core/utils/image_formatters.dart`

Purpose:

- formats image/file sizes for display

#### `lib/core/services/permission_service.dart`

Purpose:

- placeholder permission service

Current state:

- not properly implemented yet
- currently always returns `true`

### Authentication feature

#### `lib/features/auth/data/datasources/auth_remote_datasource.dart`

Purpose:

- direct Supabase auth access

Main logic:

- sign up
- sign in
- sign out
- get current user
- listen to auth state changes

#### `lib/features/auth/data/repositories/auth_repository.dart`

Purpose:

- app-facing auth abstraction

Main logic:

- exposes `isAuthEnabled`
- exposes `currentUser`
- wraps login/signup/logout methods

#### `lib/features/auth/domain/models/app_user.dart`

Purpose:

- simple app user model

Fields:

- `id`
- `email`

#### `lib/features/auth/presentation/pages/auth_gate_page.dart`

Purpose:

- decides whether to show auth screen or home screen

Main logic:

- if Supabase is unavailable, go straight to home
- if Supabase is enabled, show auth or home based on current session

#### `lib/features/auth/presentation/pages/auth_page.dart`

Purpose:

- login/signup screen

Main logic:

- email validation
- password validation
- signup with confirmation check
- login
- error messages with snackbars

#### `lib/features/auth/presentation/utils/auth_error_message.dart`

Purpose:

- converts auth exceptions to readable messages

#### `lib/features/auth/application/auth_controller.dart`

Purpose:

- simple auth state controller

Current state:

- present in code but not used in the active UI flow

### Home feature

#### `lib/features/home/presentation/pages/home_page.dart`

Purpose:

- main home screen after startup/auth

Main logic:

- show scan CTA
- open image source sheet
- handle gallery selection
- handle camera capture
- open preview page
- load latest local scan preview
- open history
- logout when auth is enabled

Connection to app flow:

- this is the main user starting point for scanning

#### `lib/features/home/presentation/widgets/recent_scan_preview_card.dart`

Purpose:

- shows the latest saved scan on the home page

Main logic:

- preview image
- disease label
- confidence
- tap to reopen result

#### `home_action_button.dart`, `home_quick_option_card.dart`, `home_section_header.dart`

Purpose:

- reusable home widgets

Current state:

- present in repository
- not used in current `home_page.dart`

### Scan feature

#### `lib/features/scan/data/image_picker_service.dart`

Purpose:

- wrapper around `image_picker`

Main logic:

- pick from camera
- pick from gallery
- return a `SelectedImage`

#### `lib/features/scan/domain/models/selected_image.dart`

Purpose:

- stores selected image path, name, and source

#### `lib/features/scan/presentation/pages/image_preview_page.dart`

Purpose:

- shows selected image before analysis

Main logic:

- display image preview
- show quality tips
- allow retake or replace
- start diagnosis by navigating to result page

#### `lib/features/scan/presentation/widgets/image_source_sheet.dart`

Purpose:

- bottom sheet for choosing camera or gallery

#### `lib/features/scan/presentation/widgets/preview_header.dart`

Purpose:

- stylized header for preview screen

#### `lib/features/scan/application/scan_session_controller.dart`

Purpose:

- holds selected image / analyzing state

Current state:

- present but not used in active flow

### Diagnosis / AI feature

#### `lib/features/diagnosis/data/services/image_preprocessor.dart`

Purpose:

- converts image file into model-ready tensor

Main logic:

- file read
- image decode
- resize to 224
- normalize to `[0,1]`
- create NHWC float tensor

#### `lib/features/diagnosis/data/services/tflite_inference_service.dart`

Purpose:

- loads TFLite model and label metadata
- runs inference

Main logic:

- load `model_optimized.tflite`
- validate tensor shapes/types
- load and validate `labels.json`
- run inference
- build ranked predictions

#### `lib/features/diagnosis/data/services/diagnosis_mapper.dart`

Purpose:

- converts raw inference outputs into user-friendly diagnosis results

Main logic:

- map top predictions
- check confidence threshold
- load disease profiles
- select treatment and next steps
- build fallback result if confidence is too low

#### `lib/features/diagnosis/data/repositories/diagnosis_repository.dart`

Purpose:

- coordinates inference + mapping

Main logic:

- run inference service
- map result
- catch unexpected errors and return safe fallback result

#### `lib/features/diagnosis/domain/models/diagnosis_result.dart`

Purpose:

- main diagnosis object returned to UI

Contains:

- display name
- raw label
- confidence
- health status
- advice
- disease profile
- top predictions
- error state

#### `lib/features/diagnosis/domain/models/disease_profile.dart`

Purpose:

- disease explanation model loaded from JSON

#### `lib/features/diagnosis/domain/models/prediction_item.dart`

Purpose:

- top prediction entry model

#### `lib/features/diagnosis/presentation/pages/result_page.dart`

Purpose:

- result screen after analysis

Main logic:

- run diagnosis in `initState`
- show loading view
- show success result or fallback result
- show confidence
- show care tips
- save result to history
- start another scan

This is one of the most important files in the app.

#### `lib/features/diagnosis/presentation/widgets/analysis_loading_view.dart`

Purpose:

- custom animated loading view while model analysis is running

#### `lib/features/diagnosis/presentation/widgets/fallback_card.dart`

Purpose:

- warning card for low-confidence or unclear results

#### `lib/features/diagnosis/presentation/widgets/treatment_card.dart`

Purpose:

- displays treatment/advice block

#### `confidence_meter.dart`, `diagnosis_severity_badge.dart`, `top_predictions_list.dart`

Purpose:

- extra diagnosis widgets

Current state:

- present in code
- not used on the active result page

#### `lib/features/diagnosis/application/diagnosis_controller.dart`

Purpose:

- simple diagnosis controller

Current state:

- not used in the active UI flow

### History feature

#### `lib/features/history/data/datasources/history_local_datasource.dart`

Purpose:

- saves history locally using `SharedPreferences`

Main logic:

- read JSON array from local storage
- parse to `ScanHistoryItem`
- save trimmed history list back to storage

#### `lib/features/history/data/datasources/history_remote_datasource.dart`

Purpose:

- Supabase database access for history table

Main logic:

- select history rows for current user
- insert history row
- map Supabase row to `ScanHistoryItem`

#### `lib/features/history/data/datasources/history_storage_datasource.dart`

Purpose:

- uploads scan images to Supabase Storage

Main logic:

- upload image file to `scan-images/<user_id>/...`
- generate public URL

#### `lib/features/history/data/repositories/history_repository.dart`

Purpose:

- central history logic

Main logic:

- get local history
- get current-user history from remote if authenticated
- save result locally
- try to upload image remotely
- try to save row remotely

#### `lib/features/history/domain/models/scan_history_item.dart`

Purpose:

- data model for history entries

Fields:

- `id`
- `imagePath`
- `predictedLabel`
- `confidence`
- `timestamp`

#### `lib/features/history/presentation/pages/history_page.dart`

Purpose:

- full history screen

Main logic:

- load history future
- show summary card
- render list of saved entries
- reopen result page when possible

#### `lib/features/history/presentation/widgets/history_list_item.dart`

Purpose:

- visual history row/card

Main logic:

- show local image if available
- show network image preview if URL exists
- show disease label, confidence, timestamp

#### `lib/features/history/application/history_controller.dart`

Purpose:

- simple history controller

Current state:

- not used in active flow

### Shared UI widgets

Important shared widgets used across screens:

- `lib/shared/widgets/app_shell.dart`
- `lib/shared/widgets/entrance_motion.dart`
- `lib/shared/widgets/error_view.dart`
- `lib/shared/widgets/info_chip.dart`
- `lib/shared/widgets/loading_view.dart`
- `lib/shared/widgets/pressable_scale.dart`
- `lib/shared/widgets/primary_button.dart`
- `lib/shared/widgets/secondary_button.dart`
- `lib/shared/widgets/surface_card.dart`

#### `lib/shared/widgets/prediction_card.dart`

Purpose:

- simple card widget

Current state:

- present but unused

### ML assets and scripts

#### `assets/ml/model_optimized.tflite`

Purpose:

- deployed model used by Flutter for offline inference

#### `assets/ml/labels.json`

Purpose:

- maps output indexes to readable class information

#### `assets/data/disease_profiles.json`

Purpose:

- contains explanation and treatment text used on result page

#### `scripts/convert_model_to_tflite.py`

Purpose:

- converts baseline Keras model to optimized TFLite model

### Training and documentation files

#### `notebooks/01_data_preprocessing.ipynb`

Purpose:

- dataset inspection and TensorFlow dataset creation

#### `notebooks/02_model_training.ipynb`

Purpose:

- baseline CNN training

#### `notebooks/03_model_evaluation.ipynb`

Purpose:

- validation-based evaluation

#### `notebooks/04_model_optimization.ipynb`

Purpose:

- TFLite conversion and optimization

#### `docs/Indoor_Plant_Disease_Detection_FYP_Documentation.md`

Purpose:

- main editable long-form FYP documentation

#### `docs/generate_fyp_docx.py`

Purpose:

- helper script to generate `.docx` documentation

### Platform-specific files

#### `android/app/build.gradle.kts`

Purpose:

- Android app build configuration

Important current notes:

- placeholder-style application ID still present
- release uses debug signing config in current state

#### `android/app/src/main/AndroidManifest.xml`

Purpose:

- Android app manifest

Important current note:

- `INTERNET` is not declared in main manifest, only in debug/profile manifests

#### `ios/Runner/Info.plist`

Purpose:

- iOS app configuration

Important current note:

- camera/photo usage descriptions are missing for `image_picker`

## 12. Main Flow Explanation

This is the actual runtime flow of the current app.

### Step 1: User opens app

- `main.dart` starts the app
- Supabase initialization is attempted
- router opens the auth gate

### Step 2: Auth gate decides next screen

- If Supabase is not configured: user goes directly to Home
- If Supabase is configured:
  - no session -> Auth page
  - active session -> Home page

### Step 3: User logs in or signs up

If auth is enabled:

- user enters email and password
- login or signup is sent to Supabase
- successful auth returns user to Home through auth state stream

### Step 4: User starts a scan

On Home page:

- user taps `Scan Plant`
- source sheet opens
- user chooses camera or gallery

### Step 5: User selects or captures an image

`image_picker` returns:

- file path
- image name
- source type

The app creates a `SelectedImage`.

### Step 6: Preview page appears

The preview page:

- shows the selected image
- asks the user to check image clarity
- allows image replacement
- allows user to start AI analysis

### Step 7: Model analyzes the image

When user taps `Run AI analysis`:

- app navigates to result page
- result page calls diagnosis repository
- image is preprocessed
- TFLite model runs inference
- output is ranked
- highest result is mapped to display text and disease profile

### Step 8: Result is shown

If confidence is high enough:

- disease name is shown
- confidence is shown
- care/treatment summary is shown

If confidence is too low:

- unclear result UI is shown instead

### Step 9: User saves result

If user taps `Save result`:

- result is saved locally
- if authenticated and Supabase is enabled:
  - image upload is attempted
  - remote database insert is attempted

### Step 10: History is displayed

History page loads:

- local history if unauthenticated
- remote history if authenticated and Supabase is enabled

## 13. Result Screen Explanation

The result screen is implemented in:

- `lib/features/diagnosis/presentation/pages/result_page.dart`

### What it shows

#### Disease name

The main predicted class display name, for example a readable disease label from `labels.json`.

#### Confidence score

The confidence score is shown as a percentage. It comes from the highest output probability returned by the model.

#### Treatment / advice

The app looks up the disease profile using `diseaseKey` and shows:

- short description
- quick care tips
- treatment/advice

#### Save result action

If saving is allowed for that screen instance:

- user can tap `Save result`
- result goes to history

#### Scan again action

The user can return to the home screen and start a new scan.

### Low-confidence behavior

If the confidence is lower than `0.70`, the app does not present it as a confident diagnosis. Instead it shows:

- result unclear state
- retry guidance
- follow-up advice

## 14. History Saving Explanation

### When save happens

Save happens only when the user taps:

- `Save result`

on the result screen.

### What data is saved locally

The local history item contains:

- generated `id`
- image path
- predicted label
- confidence
- timestamp

### What data is sent to Supabase

If the user is authenticated and Supabase is enabled, the app sends:

- `user_id`
- `disease_name`
- `confidence`
- `created_at`
- `image_url`

### How `user_id` is used

The app filters scan history by the authenticated user ID. This is why each user should only read and write their own rows.

### Why RLS is required

Without RLS:

- one user could potentially read another user's data
- inserts/selects may behave insecurely

With correct RLS:

- each user sees only their own history

### Why history may not display if policies are wrong

If RLS is missing or misconfigured:

- insert may fail
- select may fail
- remote history page may appear empty

This is especially important because the authenticated history page currently reads remote history instead of merging with local history.

## 15. Build and Release Guide

### Debug run

For normal development:

```bash
flutter run
```

### Release APK build

```bash
flutter build apk --release
```

Typical output:

- `build/app/outputs/flutter-apk/app-release.apk`

### App Bundle build

```bash
flutter build appbundle
```

Typical output:

- `build/app/outputs/bundle/release/app-release.aab`

### Signing key overview

For proper production release, you usually need:

- a keystore file
- alias name
- key password
- store password

Current project state:

- release build is still configured to use the debug signing config
- this is fine for testing, not for production distribution

Manual value note:

```text
TODO: Replace debug signing with a proper release keystore before publishing.
```

### Additional Android release notes

Before production release, also review:

- application ID in `android/app/build.gradle.kts`
- `INTERNET` permission in main Android manifest
- Supabase production keys

## 16. Known Issues / Limitations

These limitations are based on the current project state.

- The model may perform poorly on real-world indoor plant images because the training classes are crop-disease based.
- There is no separate `test` dataset folder in the active dataset directory, so final evaluation is not as strong as it should be.
- Lighting, blur, background clutter, and leaf angle can reduce prediction quality.
- Some disease labels use generic fallback treatment text from `default_detected_class`.
- Authenticated history currently loads remote history only and does not merge with local history.
- Remote history items may display but not reopen correctly because result reopening expects a local file path.
- Android release builds currently miss the main `INTERNET` permission needed for Supabase features.
- iOS permission descriptions for camera and photo access are missing.
- Release signing is not production-ready yet.
- Permission handling service is still a stub and not fully integrated.

## 17. Future Improvements

Possible future improvements for the project:

- train on real indoor plant leaf images
- create a proper train/validation/test split
- improve dataset realism and augmentation
- use more robust mobile-friendly architectures
- add calibration and better confidence handling
- improve result screen with top predictions and richer explanations
- improve UI/UX further for evaluator demo flow
- merge local and remote history cleanly
- add delete/edit history support
- add offline/online sync strategy
- use signed URLs instead of public storage URLs if privacy is needed
- add admin dashboard or analytics panel
- expand disease treatment knowledge base
- add better permission handling for Android and iOS

## 18. Conclusion

Indoor Plant Disease Detection App is a Flutter-based mobile project that demonstrates how AI can be integrated into a user-friendly plant diagnosis workflow. The application lets a user capture or select a leaf image, run offline TensorFlow Lite inference directly on the device, view a readable diagnosis with confidence and care guidance, and save the result to local history with optional Supabase-based authentication and cloud history support.

From an FYP perspective, the project is strong because it includes:

- a working mobile application
- a preserved ML training and optimization pipeline
- deployed on-device AI inference
- optional backend integration through Supabase
- formal project documentation assets

At the same time, the current repository still has practical improvement areas, especially around production deployment, platform permissions, remote history behavior, and real-world model accuracy. Those limitations should be stated honestly in any academic presentation or evaluation.

## 19. Quick Reference

### Main runtime files

- `lib/main.dart`
- `lib/features/home/presentation/pages/home_page.dart`
- `lib/features/scan/presentation/pages/image_preview_page.dart`
- `lib/features/diagnosis/presentation/pages/result_page.dart`
- `lib/features/history/presentation/pages/history_page.dart`

### Main ML files

- `assets/ml/model_optimized.tflite`
- `assets/ml/labels.json`
- `assets/data/disease_profiles.json`
- `scripts/convert_model_to_tflite.py`
- `notebooks/*.ipynb`

### Main backend files

- `lib/core/config/supabase_config.dart`
- `lib/core/services/supabase/supabase_bootstrap.dart`
- `lib/features/auth/data/datasources/auth_remote_datasource.dart`
- `lib/features/history/data/datasources/history_remote_datasource.dart`
- `lib/features/history/data/datasources/history_storage_datasource.dart`

