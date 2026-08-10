# OpenSetup

OpenSetup is a mobile application designed to discover and configure OpenWrt devices in setup mode on your local network.

## Disclaimer

**This project is not affiliated with Ubiquiti, UISP, or any other proprietary entity.** All names, logos, and implementations are original and independent.

## Features

- **Device Discovery**: Automatically discovers OpenWrt setup devices on common local IP addresses.
- **Manual Device Addition**: Add devices manually by entering their IPv4 address.
- **Device Details**: View device information including hostname, MAC address, model, and OpenWrt version.
- **WiFi Configuration**: Configure WiFi SSID, password, hidden SSID toggle, and country code.
- **Admin Configuration**: Set admin password and device hostname.
- **Apply Settings**: Send configuration to the device and apply changes.
- **Status Feedback**: Clear indication of operation success or failure.

## Limitations

- Works only on local networks (no internet connectivity required).
- Discovery is limited to known setup IPs: 192.168.99.1, 192.168.1.1, 192.168.0.1.
- Does not perform aggressive network scanning.
- Requires OpenWrt devices to expose a compatible REST API.
- Self-signed certificates may require user confirmation in production.

## Prerequisites

- Flutter SDK (stable channel)
- Dart 3.x
- Android Studio or Xcode for platform-specific builds

## Getting Started

### Bootstrap

Initialize the project and install dependencies:

```bash
make bootstrap
```

### Run Tests

Execute all tests:

```bash
make test
```

### Analyze Code

Run static analysis:

```bash
make analyze
```

### Format Code

Format all Dart files:

```bash
make format
```

## GitHub Actions CI

The repository includes a CI workflow that runs on every push and pull request:

- Checks out the code
- Sets up Flutter stable
- Runs `flutter pub get`
- Validates code formatting
- Runs static analysis
- Executes all tests

No APK or IPA builds are performed in CI to keep it fast and stable.

## Security Notes

- **Local Network Only**: This app operates exclusively on local networks. Do not expose the OpenWrt setup API to the WAN.
- **No Telemetry**: The app does not collect or transmit any user data.
- **HTTPS Recommended**: Use HTTPS in production environments if possible.
- **Self-Signed Certificates**: Devices may use self-signed certificates; users should verify authenticity before proceeding.
- **Private IPs Only**: The app validates and accepts only private IPv4 addresses.

## License

MIT License - See LICENSE file for details.
