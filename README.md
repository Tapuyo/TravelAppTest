# Airport Transfer Booking App

A Flutter mobile application that provides a clean, user-friendly interface for booking chauffeur and airport transfer services.

## Features

- **Trip Configuration**: Select between one-way or hourly services.
- **Dynamic Routing**: Add multiple stops between pickup and drop-off locations.
- **Smart Autocomplete**: Built-in Google Places-like location autocomplete using a bundled static dataset (no API keys required I removed it for now for privacy reasons, but you will see it in screen recording).
- **Form Validation**: Comprehensive input validation ensuring reliable booking data.
- **Supabase Integration**: Direct backend connection to Supabase for secure data storage.
- **Custom Theming**: Clean card-based UI with an elegant yellow/gold brand color.

## Architecture

This project follows Clean Architecture principles to maintain separation of concerns:

- `lib/core/`: Application-wide configuration and theming (`AppTheme`).
- `lib/models/`: Data structures mapping to the DB schema (`Booking`, `BookingStop`).
- `lib/screens/`: Main UI pages (`BookingScreen`).
- `lib/services/`: External integrations (`SupabaseService`).
- `lib/widgets/`: Reusable UI components (`LocationAutocomplete`, `SegmentedToggle`).

## Setup

1. **Prerequisites**
   - Flutter SDK (latest stable)
   - Dart SDK
   - Target simulators or physical devices.

2. **Installation**
   ```bash
   # Clone the specific directory or use the provided codebase
   cd airport_transfer_booking
   
   # Setup environment variables
   # Copy .env.example to .env and fill in your Supabase credentials
   cp .env.example .env
   
   # Install dependencies
   flutter pub get
   
   # For iOS, ensure CocoaPods are installed
   cd ios
   pod install
   cd ..
   ```

3. **Running the App**
   ```bash
   flutter run
   ```

## Note on Maps / Places
Initially designed to use the Google Places API, the dependency has been removed to simplify setup (no API keys or billing accounts needed). A robust local `LocationAutocomplete` widget provides a fast, responsive imitation of the Google Places API using a curated list of New York destinations.
