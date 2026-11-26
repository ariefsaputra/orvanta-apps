# ORVANTA HRIS

Flutter application for ORVANTA HRIS.

## Current status

The login screen is a UI-only implementation. The sign-in button is disabled
until the Laravel authentication contract and backend availability have been
verified and authentication is implemented. No credentials are submitted.

The employee add-one and batch-import screens are UI previews only. Input,
template download, file selection, and submission are disabled until the
Laravel employee creation and import contracts and authorization are verified.

## Development

The project requires a Dart SDK compatible with the constraint in
`pubspec.yaml`. Run `flutter analyze` and `flutter test` to check the project.
