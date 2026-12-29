"""Only choose supported screenshot families, never resize an arbitrary device."""
import json
import sys

family = sys.argv[1]
all_devices = json.load(sys.stdin)["devices"]
devices = [d for runtime, items in sorted(all_devices.items(), reverse=True)
           if "iOS" in runtime
           for d in items if d.get("isAvailable", True)]
if family == "iphone":
    names = ("iPhone 17 Pro", "iPhone 17", "iPhone 16 Pro", "iPhone 15 Pro", "iPhone 14 Pro")
    def matches(name, pattern): return name == pattern
elif family == "ipad":
    names = ("iPad Pro 13-inch", "iPad Pro (13-inch)", "iPad Air 13-inch", "iPad Air (13-inch)", "iPad Pro (12.9-inch)")
    def matches(name, pattern): return name.startswith(pattern)
else:
    raise SystemExit("Unknown simulator family")
for pattern in names:
    for device in devices:
        if matches(device["name"], pattern):
            print(device["udid"])
            sys.exit(0)
raise SystemExit("No compatible simulator for screenshot family " + family)
