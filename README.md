# Supertripper

A Flutter turn-by-turn navigation prototype inspired by compact motorcycle
navigation displays. The current project is software-only: the in-app companion
display acts as the virtual device while routing and navigation behavior are
developed.

## Current Features

- Fetch driving steps from Google Routes API (`computeRoutes`)
- Parse Google maneuver values into compact direction codes
- Render the active instruction on a 200x200 companion display
- Load an offline demo route without an API request
- Simulate speed, distance countdown, and automatic step changes
- Preview the compact packet that can later be sent to hardware

## Run Locally

1. Create `.env` from `.env.example`.
2. Add a Google Maps Platform key with Routes API enabled.
3. Restrict the key to the Android app and required Google API before sharing
   or distributing a build.
4. Run the app:

```bash
flutter pub get
flutter run
```

The API is optional for UI development. Use **Load offline demo route** to run
the simulator without network access.

## Quality Checks

```bash
flutter analyze
flutter test
```

## Software Roadmap

1. Add current-location permission and foreground GPS tracking.
2. Request routes using coordinates and draw the route polyline on a map.
3. Move simulation and live GPS updates behind one navigation engine.
4. Add active-step detection, rerouting, ETA, and trip distance.
5. Add saved favorite destinations.
6. Introduce a transport interface; BLE can be added later as one output.

Hardware, background navigation, offline maps, and iOS support are intentionally
outside the current milestone.
