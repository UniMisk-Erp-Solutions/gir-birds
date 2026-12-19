"""One file with a 16:9 prompt for all 30 birds: 1-10 convert the app's pictures, 11-30 are new."""
from pathlib import Path
import re

base = Path(__file__).parent
ids = ["peafowl", "painted_francolin", "grey_francolin", "bush_quail", "sandgrouse",
       "green_pigeon", "spotted_dove", "parakeet", "barbet", "eagle_owl"]
LAYOUT = (
    "Composition for a jigsaw puzzle: one continuous wide scene. Keep every bird whole and inside the "
    "central three quarters of the width, with only scenery near the left and right edges. Canopy, sky or "
    "cliffs at the top, the main bird large in the middle, ground, rocks, plants or water at the bottom. "
    "Add one or two more birds of the same species, smaller. Every part of the picture must have distinct "
    "detail, with no large plain or empty area. Anatomically correct birds. "
    "No grid lines, frame, border, text, watermark or people."
)

out = ["PART A - birds 1 to 10: attach the old picture named in each title, then paste the prompt.\n"]
for n, key in enumerate(ids, 1):
    text = (base / "landscape" / key / "prompt.txt").read_text(encoding="utf-8")
    out.append(f"=== {n}. {key}  (attach landscape\\{key}\\reference.webp) ===\n{text}\n")

out.append("PART B - birds 11 to 30: no old picture, paste the prompt only.\n")
for folder in sorted((base / "images").iterdir())[10:]:
    text = (folder / "prompt.txt").read_text(encoding="utf-8")
    text, a = re.subn(r"Portrait 2:3 aspect ratio \(1024x1536 or larger\)\.", "Landscape 16:9 aspect ratio (1920x1080 or larger).", text)
    text, b = re.subn(r"Composition for a 6-piece puzzle.*$", lambda m: LAYOUT, text, flags=re.S)
    assert a == b == 1, folder.name
    number, name = folder.name.split("_", 1)
    out.append(f"=== {int(number)}. {name.replace('_', ' ')} ===\n{text}\n")

result = "\n".join(out)
(base / "horizontal_prompts.txt").write_text(result, encoding="utf-8")
print(result.count("=== ") , "prompts")
print(out[1]); print(out[12])
