"""Renomme uniquement les captures XCTest présentes dans le manifest réel."""
import json
import shutil
import sys
from pathlib import Path

wanted = ("01-RecipeList", "02-Search", "03-RecipeDetail", "04-FavoriteToggle")
source = Path(sys.argv[1])
destination = Path(sys.argv[2])
data = json.loads((source / "manifest.json").read_text(encoding="utf-8"))

def walk(value):
    if isinstance(value, dict):
        if "exportedFileName" in value:
            yield value
        for child in value.values():
            yield from walk(child)
    elif isinstance(value, list):
        for child in value:
            yield from walk(child)

found = {}
for attachment in walk(data):
    name = str(attachment.get("suggestedHumanReadableName", ""))
    filepath = source / str(attachment["exportedFileName"])
    try:
        filepath.resolve().relative_to(source.resolve())
    except ValueError:
        continue
    if not filepath.is_file() or filepath.suffix.lower() != ".png":
        continue
    # Un extrait non-PNG ou un autre attachement ne devient jamais une preuve.
    with filepath.open("rb") as file:
        if file.read(8) != b"\x89PNG\r\n\x1a\n":
            continue
    for prefix in wanted:
        if name.startswith(prefix):
            found.setdefault(prefix, filepath)

destination.mkdir(parents=True, exist_ok=True)
for prefix in wanted:
    if prefix in found:
        shutil.copy2(found[prefix], destination / (prefix + ".png"))
        print("Exportée :", prefix + ".png")
    else:
        print("Manquante :", prefix)
if len(found) != len(wanted):
    sys.exit(1)
