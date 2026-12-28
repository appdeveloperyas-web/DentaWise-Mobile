# DentaWise — interactive browser preview

This is a web build of the same DentaWise Flutter application: onboarding, household benefits, estimator, expense and appointment management, sample quotes, and local demo data controls. It is not a replacement for native iPhone QA. The browser uses the original app's platform-adaptive UI, so Chrome on Windows may look different from the iOS interface.

**Fictional data only.** There is no backend, analytics, cloud sync, real insurer connection, or payment service. Input is stored in the browser's local storage. Browser or host technical metadata may be processed by their respective providers. Do not enter real personal, health, or insurance information.

## Build (Linux/macOS or CI)
Install Flutter 3.35.7. Run from repository root:
```sh
bash web-preview/build.sh /DentaWise-Mobile/
```
The source is `DentaWise_Mobile/lib/`; this script stages a minimal web target, reuses the existing iOS icon, resolves the committed lockfile, and builds the application in release mode. Engine resources are bundled locally rather than relying on an external resource CDN. Service-worker caching is disabled for predictable demo updates. For a local root-mounted preview use `bash web-preview/build.sh /` and serve the output with an HTTP server.

The workflow builds and tests the app, including Chrome tests. Flutter 3.35.7's rendered-pixel text contrast matcher disposes the CanvasKit image before reading its dimensions; browser onboarding tests therefore verify the actual foreground/background palette ratios (>=4.5:1) in addition to target sizes and labels, while native tests retain the existing rendered-pixel contrast assertion. The workflow and uploads a self-contained static web bundle. The product lead approved public access for this fictional-only demo. GitHub Pages is configured to use GitHub Actions. The deploy job publishes only the validated mobile-build-validation branch after all build and test steps succeed. The preview is available to anyone with the link; it is not a production health service or an App Store release. For device QA, use the separate iOS build and eventually approved signing/TestFlight.

## User testing
Open the preview in a normal browser, select **Explore sample workspace**, explore Home, Benefits, Estimate, Expenses, More, and use the test scenarios in [the usability kit](../product/07-usability-kit.md). Do not enter real information. Reset or delete fictional entries in More → Settings & demo data; browser clearing also deletes local storage. Note the browser and device used when recording feedback.
