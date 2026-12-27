# Changelog

## 3.1.2

- Restore the stock PAN component before waiting for disconnect during shutdown.
- Omit phone identifiers from diagnostics and use a separate log tag to exclude buffered legacy entries.
- Verified the shutdown and fresh-log fixes on-car with HMG-API 2.0.0. HMG-API 1.1.0 passed SDK checks, and on-car testing with 1.1.0 is pending.

## 3.1.1

- Add a wireframe globe and Bluetooth launcher icon in day, night, and disabled variants.

## 3.1.0

- Stable HMG-API release based on the tested 3.1.0-alpha.1 package.
- Support HMG-API 1.1.0 and later, with the published 1.1.0 SDK as the build target.

## 3.1.0-alpha.1

- First HMG-API package, built against the HMG-API 2.0 release branch.
- Declare the APK, launcher entry and supervised background service through `mod.json`.
- Use HMG-API's service lifecycle and persistent service log.
- Preserve and restore the stock PAN component's original enabled state.
- Carry over the Bluetooth PAN 3.1 state machine and broad Gen5W eligibility.
