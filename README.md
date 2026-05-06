# QR Generator & Scanner

A Flutter application for generating and scanning QR codes.

## Features

- **QR Code Generator**: Generate QR codes from text input
- **QR Code Scanner**: Scan QR codes using camera
- **Read from Image**: Pick and read QR codes from gallery images
- **Copy to Clipboard**: Copy scanned QR code content

## Getting Started

### Prerequisites

- Flutter SDK 3.9.2 or higher
- Android SDK / iOS SDK

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

### Run

```bash
flutter run
```

### Build APK

```bash
flutter build apk --debug
```

## Dependencies

- `mobile_scanner`: QR code scanning
- `qr_flutter`: QR code generation
- `image_picker`: Pick images from gallery
- `path_provider`: File system access
- `permission_handler`: Runtime permissions