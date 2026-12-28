# DentaWise — interactive browser preview

This is a web build of the same DentaWise Flutter application: onboarding, household benefits, estimator, expense and appointment management, sample quotes, and local demo data controls. It is not a replacement for native iPhone QA. The browser uses the original app's platform-adaptive UI, so Chrome on Windows may look different from the iOS interface.

**Fictional data only.** There is no backend, analytics, cloud sync, real insurer connection, or payment service. Input is stored in the browser's local storage. Browser or host technical metadata may be processed by their respective providers. Do not enter real personal, health, or insurance information.

## Build (Linux/macOS or CI)
Install Flutter 3.35.7. Run from repository root:
```sh
bash web-preview/build.sh /DentaWise-Mobile/
```
The source is `DentaWise_Mobile/lib/`; this script stages a minimal web target, reuses the existing iOS icon, resolves the committed lockfile, and builds the application in release mode. Engine resources are bundled locally rather than relying on an external resource CDN. Service-worker caching is disabled for predictable demo updates. For a local root-mounted preview use `bash web-preview/build.sh /` and serve the output with an HTTP server.

The workflow builds and tests the app, including Chrome tests, and uploads a self-contained static web bundle. No publication occurs until the hosting audience is approved and hosting configured. To use a public Pages preview, set Pages to GitHub Actions and deploy the uploaded artifact using the official Pages workflow. For device QA, use the separate iOS build and eventually approved signing/TestFlight.

## User testing
Open the preview in a normal browser, select **Explore sample workspace**, explore Home, Benefits, Estimate, Expenses, More, and use the test scenarios in [the usability kit](../product/07-usability-kit.md). Do not enter real information. Reset or delete fictional entries in More → Settings & demo data; browser clearing also deletes local storage. Note the browser and device used when recording feedback.
