#!/bin/bash
# Génère de véritables captures via XCTest dans le simulateur iOS.
# Ne modifie pas le code source. Aucune publication ni transmission réseau.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$PWD"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Ce script doit être exécuté sur un Mac avec Xcode."
  exit 1
fi
if ! xcodebuild -version >/dev/null 2>&1; then
  echo "Xcode complet n'est pas disponible. Ouvrez Xcode et terminez sa configuration."
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 est nécessaire pour sélectionner le simulateur et nommer les captures."
  exit 1
fi

echo "Sélection d'un simulateur iPhone disponible..."
SDK_VERSION="$(xcrun --sdk iphonesimulator --show-sdk-version)"
DEVICES="$(xcrun simctl list devices available -j)"
UDID="$(printf '%s' "$DEVICES" | python3 -c '
import json, re, sys
devices = json.load(sys.stdin).get("devices", {})
sdk = tuple(int(n) for n in re.findall(r"\d+", sys.argv[1]))
candidates = []
for runtime, items in devices.items():
    if "SimRuntime.iOS-" not in runtime:
        continue
    version = tuple(int(n) for n in re.findall(r"\d+", runtime.split("iOS-")[-1]))
    for d in items:
        if "iPhone" not in d.get("name","") or not d.get("isAvailable",True):
            continue
        if version < (16,) or version[0] != sdk[0]:
            continue
        name = d["name"]
        # Grand écran préféré pour laisser tous les éléments visibles.
        priority = ("Pro Max" in name or "Plus" in name, version[:2] == sdk[:2], d.get("state")=="Booted", version)
        candidates.append((priority, d["udid"]))
if candidates:
    print(max(candidates)[1])
' "$SDK_VERSION")"
if [[ -z "$UDID" ]]; then
  echo "Aucun simulateur iPhone compatible avec le SDK $SDK_VERSION disponible."
  echo "Installez un runtime iOS dans Xcode > Settings > Platforms/Components, puis réessayez."
  exit 1
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
RUN="$ROOT/Captures-Xcode/$STAMP"
PNG="$RUN/PNG"
mkdir -p "$PNG"
RESULT="$RUN/MesRecettes.xcresult"
ATTACHMENTS="$RUN/Attachments"
LOG="$RUN/xcodebuild.log"
echo "Simulateur : $UDID"
# Le simulateur peut déjà être démarré. bootstatus attend qu'il soit prêt.
xcrun simctl bootstatus "$UDID" -b
if [[ -z "${CI:-}" ]]; then open -a Simulator || true; fi

echo "Compilation et scénario de test : liste, recherche, détail, favori."
echo "Cela peut prendre plusieurs minutes la première fois."
python3 "$ROOT/capturer_simulateur.py" "$UDID" "$PNG" &
CAPTURE_PID=$!
trap 'kill "$CAPTURE_PID" 2>/dev/null || true' EXIT
set +e
xcodebuild \
  -project "$ROOT/MesRecettes.xcodeproj" \
  -scheme MesRecettes \
  -configuration Debug \
  -destination "platform=iOS Simulator,id=$UDID" \
  -parallel-testing-enabled NO \
  -derivedDataPath "$RUN/DerivedData" \
  -resultBundlePath "$RESULT" \
  -only-testing:MesRecettesUITests/MesRecettesUITests/testRecipeWorkflow \
  CODE_SIGNING_ALLOWED=NO test 2>&1 | tee "$LOG"
TEST_STATUS=${PIPESTATUS[0]}
set -e
kill "$CAPTURE_PID" 2>/dev/null || true
wait "$CAPTURE_PID" 2>/dev/null || true
trap - EXIT

if [[ ! -d "$RESULT" ]]; then
  echo "Aucun résultat Xcode disponible. Consultez le journal : $LOG"
  exit 1
fi

echo "Vérification des captures réellement enregistrées pendant le test..."
if [[ -s "$PNG/01-RecipeList.png" && -s "$PNG/02-Search.png" && -s "$PNG/03-RecipeDetail.png" && -s "$PNG/04-FavoriteToggle.png" ]]; then
  EXPORT_STATUS=0
  echo "Les quatre captures simctl sont disponibles."
elif xcrun xcresulttool export attachments --path "$RESULT" --output-path "$ATTACHMENTS"; then
  set +e
  python3 "$ROOT/extraire_captures.py" "$ATTACHMENTS" "$PNG"
  EXPORT_STATUS=$?
  set -e
else
  echo "L'export automatique nécessite Xcode 16 ou une version ultérieure."
  echo "Ouvrez $RESULT dans Xcode et exportez les pièces jointes 01 à 04."
  if [[ -z "${CI:-}" ]]; then open "$RESULT" || true; fi
  exit 1
fi

if [[ -z "${CI:-}" ]]; then open "$PNG" || true; fi
echo "Dossier des captures : $PNG"
if [[ "$TEST_STATUS" -ne 0 || "$EXPORT_STATUS" -ne 0 ]]; then
  echo "Le scénario ou l'export n'a pas terminé complètement."
  echo "Les éventuelles captures partielles sont dans le dossier PNG."
  echo "Consultez $LOG ou ouvrez $RESULT dans Xcode pour le diagnostic."
  exit 1
fi
echo "Terminé : les 4 fichiers PNG ont été exportés."
