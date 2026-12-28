"""Check the compiled unsigned iOS artifact; does not claim App Review approval."""
import pathlib
import plistlib
import sys

bundle = pathlib.Path(sys.argv[1])
assert bundle.is_dir(), "Missing iOS app bundle"
with (bundle / "Info.plist").open("rb") as f:
    info = plistlib.load(f)
assert info["CFBundleIdentifier"] == "ca.dentawise.demo.dentawise"
assert info["CFBundleDisplayName"] == "DentaWise"
assert (bundle / info["CFBundleExecutable"]).is_file()
assert int(info["MinimumOSVersion"].split(".")[0]) >= 13
assert (bundle / "PrivacyInfo.xcprivacy").is_file()
manifests = sorted(bundle.rglob("PrivacyInfo.xcprivacy"))
assert len(manifests) >= 4, "Unexpected missing app or dependency privacy manifests"
for path in manifests:
    with path.open("rb") as f:
        manifest = plistlib.load(f)
    assert manifest.get("NSPrivacyTracking", False) is False, path
    assert not manifest.get("NSPrivacyTrackingDomains", []), path
    assert not manifest.get("NSPrivacyCollectedDataTypes", []), path
    for entry in manifest.get("NSPrivacyAccessedAPITypes", []):
        assert entry.get("NSPrivacyAccessedAPIType"), path
        assert entry.get("NSPrivacyAccessedAPITypeReasons"), path
    print("Privacy manifest present:", path.relative_to(bundle))
print("Verified unsigned bundle:", info["CFBundleIdentifier"],
      "minimum iOS", info["MinimumOSVersion"])
