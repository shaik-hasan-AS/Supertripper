# Supertripper 🏍️

Supertripper is a modern, Flutter-based turn-by-turn navigation prototype. Inspired by the compact, minimalist navigation displays often found on motorcycles, this project aims to provide clear, distraction-free routing instructions. 

Currently, the project is a software-only prototype. The primary in-app companion display acts as a virtual device where routing logic, maneuver translations, and visual UI behaviors are actively developed and tested before any future hardware integration.

## ✨ Features

- **Google Routes API Integration**: Fetches precise driving instructions and polyline data using `computeRoutes`.
- **Maneuver Translation**: Parses complex Google maneuver instructions into compact, easy-to-read direction codes suited for small displays.
- **Virtual Companion Display**: Renders the active navigation instruction on a clean 200x200 simulated hardware display interface.
- **Offline Simulation Mode**: Load an offline demo route to test the UI and simulated routing without making actual API network requests.
- **Dynamic Simulation**: Simulates vehicle speed, distance countdowns, and automatic step transitions to mimic real-world driving.
- **Hardware-Ready Payloads**: Previews the compact data packets that will eventually be transmitted over BLE to a physical microcontroller display.

## 🚀 How to Replicate / Run Locally

Follow these steps to set up the project on your local machine:

### 1. Prerequisites
- **Flutter SDK**: Ensure you have [Flutter](https://docs.flutter.dev/get-started/install) installed (version 3.x+ recommended).
- **Google Maps API Key**: You need a valid Google Cloud API key with the **Routes API** enabled.

### 2. Clone the Repository
```bash
git clone https://github.com/shaik-hasan-AS/Supertripper.git
cd Supertripper
```

### 3. Environment Setup
The project uses `flutter_dotenv` to securely manage API keys without committing them to the repository.

1. In the root of the project, duplicate `.env.example` and rename it to `.env`:
   ```bash
   cp .env.example .env
   ```
2. Open the `.env` file and replace the placeholder with your actual Google Maps API Key:
   ```
   GOOGLE_MAPS_API_KEY=AIzaSyYourActualKeyHere...
   ```
   *(Note: The `.env` file is intentionally ignored by `.gitignore` to prevent leaking keys. Never commit this file.)*

### 4. Install Dependencies
```bash
flutter pub get
```

### 5. Run the Application
You can run the app on any supported emulator, simulator, or connected physical device:
```bash
flutter run
```
**Tip**: If you are just working on the UI and want to save API quotas, tap **"Load offline demo route"** in the app to run the simulator entirely offline!

## 🧪 Quality Checks

Before contributing or building, ensure the codebase is clean and tests are passing:

```bash
flutter analyze
flutter test
```

## 🗺️ Software Roadmap

1. Add current-location permission handling and foreground GPS tracking.
2. Request dynamic routes using live device coordinates and draw the route polyline on a map view.
3. Consolidate the simulation engine and live GPS updates behind a unified navigation interface.
4. Implement active-step detection, automatic rerouting, ETA calculations, and remaining trip distance.
5. Add the ability to save and load favorite destinations.
6. Introduce a transport interface (e.g., BLE) to broadcast navigation payloads to external hardware.

*(Note: Actual physical hardware, background navigation services, offline maps, and iOS-specific foreground services are intentionally outside the scope of the current milestone.)*
