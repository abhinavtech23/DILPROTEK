# DilProtek

DilProtek is an AI-powered cardiovascular health ecosystem built with **Flutter** and a **Python (Flask + scikit-learn)** machine learning backend. It combines predictive heart risk scoring, an interactive 3D heart digital twin, on-device ML Kit scanning, vocal biomarker analysis, and real-time doctor-patient connectivity.

---

## Core Features

- **Heart Risk Predictor & 3D Digital Twin:** Input clinical vitals (age, resting blood pressure, cholesterol, max heart rate, chest pain type) to compute a cardiac risk score via the ML backend, visualized alongside an interactive 3D heart model (`model_viewer_plus`).
- **Dr. DilProtek AI Assistant:** Conversational cardiac assistant and context-aware bottom sheet providing personalized guidance on diet, exercise, and lab results.
- **Vocal Biomarkers (Voice Stress):** Records voice samples (`record`) to evaluate vocal stress patterns.
- **Smart Food Scanner:** Uses live camera input and Google ML Kit image labeling (`google_mlkit_image_labeling`) matched against `assets/daily_food_nutrition_dataset.csv` to flag high-sodium and high-cholesterol foods.
- **Lab Report Decoder:** Extracts text from uploaded blood reports or prescriptions using on-device OCR (`google_mlkit_text_recognition`) and sends it to Dr. DilProtek AI for plain-language interpretation.
- **Doctor Connect:** Link verified cardiologist IDs via Firebase Authentication and Cloud Firestore so physicians can access synced cardiac reports.

---

## Tech Stack

### Frontend (`lib/`)
- **Framework:** Flutter (Dart SDK `>=3.2.0 <4.0.0`)
- **Backend & Auth:** Firebase Core, Firebase Auth, Cloud Firestore
- **AI & Vision:** Google ML Kit (Image Labeling & Text Recognition), `model_viewer_plus` (GLB 3D rendering), OpenRouter (`deepseek/deepseek-r1`)
- **UI & Media:** `google_fonts` (`Plus Jakarta Sans`), `flutter_animate`, `flutter_markdown`, `camera`, `image_picker`, `record`, `permission_handler`

### Backend (`backend/`)
- **Server:** Flask + Flask-CORS
- **ML Pipeline:** `scikit-learn`, `joblib`, `numpy` (`heart_model.pkl`, `scaler.pkl`)

---

## Project Structure

```text
DILPROTEK/
├── android/                        # Android Gradle project & Firebase config
├── assets/
│   ├── daily_food_nutrition_dataset.csv
│   └── lowpoly_human_heart.glb     # 3D heart digital twin model
├── backend/
│   ├── app.py                      # Flask REST API (/ and /predict)
│   ├── heart_model.pkl             # Trained cardiac risk classifier
│   ├── scaler.pkl                  # Feature scaler for inference
│   └── requirements.txt            # Python dependencies
├── lib/
│   ├── core/
│   │   ├── constants/              # App constants & API configuration
│   │   ├── theme/                  # AppTheme design tokens & Material 3 theme
│   │   └── utils/                  # Input validators
│   ├── data/
│   │   ├── models/                 # FoodItem & HealthReport models
│   │   ├── repositories/           # Food CSV repository
│   │   └── services/               # ApiService, AuthService, DoctorService, StressAiService
│   ├── presentation/
│   │   ├── screens/                # Auth, Home, Heart, Food, Voice, Doctor, Chatbot
│   │   └── widgets/                # AiDoctorSheet, DigitalHeartTwin, chat & form widgets
│   ├── report/                     # Lab report OCR decoder screen
│   ├── firebase_options.dart       # FlutterFire configuration
│   └── main.dart                   # Application entry point
└── pubspec.yaml                    # Flutter dependencies & assets
```

---

## Getting Started

### Prerequisites
- **Flutter SDK** (`3.x`, Dart `>=3.2.0 <4.0.0`)
- **Python 3.10+**
- **Android Studio / Android SDK** (for Android emulator or physical device)

### 1. Start the Python ML Backend

```powershell
# Create and activate virtual environment (if not already created)
python -m venv .venv
.\.venv\Scripts\Activate.ps1

# Install backend dependencies
pip install -r backend/requirements.txt

# Run the Flask server on port 5000
python backend/app.py
```

The server listens on `http://0.0.0.0:5000`:
- `GET /` — Health check (`DilProtek Backend is Running!`)
- `POST /predict` — Accepts patient vital JSON and returns `{ "risk_score": <float>, "status": "success" }`

> **Note:** Update `_pythonBackendUrl` in `lib/data/services/api_service.dart` to match your machine's LAN IP (for physical devices) or `http://10.0.2.2:5000/predict` (for Android emulators). If the backend is unreachable, `ApiService` falls back to a local risk estimation.

### 2. Run the Flutter App

```powershell
# Install Flutter packages
flutter pub get

# Verify there are no static analysis issues
flutter analyze

# Launch on a connected device or Android emulator
flutter run
```
