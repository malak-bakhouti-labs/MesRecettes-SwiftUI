"""Take genuine screenshots of the live iOS Simulator upon XCTest requests.

The UI test writes a marker and waits for a confirmation. This host-side
process records the screen using Apple's native simctl screenshot utility.
"""
import subprocess
import sys
import time
from pathlib import Path

udid, output = sys.argv[1:3]
device = Path.home() / "Library" / "Developer" / "CoreSimulator" / "Devices" / udid / "data"
output = Path(output)
output.mkdir(parents=True, exist_ok=True)
names = ("01-RecipeList", "02-Search", "03-RecipeDetail", "04-FavoriteToggle")
print("En attente des demandes de capture XCTest.", flush=True)
while True:
    roots = list(device.glob("Containers/Data/Application/*/Documents/MesRecettesCaptureRequests"))
    roots.extend(device.glob("Documents/MesRecettesCaptureRequests"))
    for root in roots:
        for name in names:
            request = root / (name + ".request")
            claimed = root / (name + ".claimed")
            if not request.is_file() or claimed.exists():
                continue
            claimed.touch()
            destination = output / (name + ".png")
            print(f"Capture de l'écran du simulateur actif : {name}", flush=True)
            try:
                subprocess.run(
                    ["xcrun", "simctl", "io", udid, "screenshot", "--type=png", str(destination)],
                    check=True, timeout=100,
                )
                with destination.open("rb") as image:
                    if image.read(8) != b"\x89PNG\r\n\x1a\n":
                        raise RuntimeError("Fichier invalide")
                (root / (name + ".done")).touch()
                print(f"Capture enregistrée : {destination.name}", flush=True)
            except Exception as exc:
                destination.unlink(missing_ok=True)
                (root / (name + ".failed")).touch()
                print(f"Échec de capture {name}: {exc}", flush=True)
    time.sleep(0.5)
