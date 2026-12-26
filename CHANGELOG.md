# Changelog

## 1.0.0

- Initial release of `nimbasms_flutter`.
- Added support for sending SMS.
- Added support for retrieving all messages.
- Added support for retrieving a specific message by ID.
- Added support for retrieving account details.
- Added support for retrieving the list of contacts.
- Added support for creating a new contact.
- Added support for retrieving the list of groups.
- Added support for creating a verification.


## [1.0.1] - 2024-09-06

### Changed

- Renamed class `NimbasSms` to `NimbaSMS` for consistency.
- Renamed method `sendSms` to `send` for simplicity.

### Added

- Added a detailed **Usage** section in the documentation with examples for sending SMS, managing contacts, retrieving messages, etc.

### Fixed

- Minor improvements to the documentation and code consistency.

## [1.0.2] - 2024-10-07

### Changed
- Updated the `web` package dependency to version `^1.1.0` for improved web support and compatibility.

### Fixed
- Minor adjustments and optimizations for better performance on the web platform.

## [1.1.0] - 2026-12-26

### Added
- `NimbaSMS.viaServer`: the app calls your own server, which holds the credentials.

### Fixed
- Identifiers are encoded in URLs.

### Security
- The documentation no longer shows credentials inside an app. Regenerate the secret of any account used in a published app.
