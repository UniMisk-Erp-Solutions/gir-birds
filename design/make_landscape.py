"""16:9 prompts for the 10 bird paintings in the app. Attach reference.webp with each prompt."""
from pathlib import Path

BIRDS = {
    "peafowl": "Indian Peafowl", "painted_francolin": "Painted Francolin",
    "grey_francolin": "Grey Francolin", "bush_quail": "Jungle Bush Quail",
    "sandgrouse": "Painted Sandgrouse", "green_pigeon": "Yellow-footed Green Pigeon",
    "spotted_dove": "Spotted Dove", "parakeet": "Plum-headed Parakeet",
    "barbet": "Coppersmith Barbet", "eagle_owl": "Indian Eagle-Owl",
}
PROMPT = (
    "Using the attached painting of the {bird} in Gir forest, make a new landscape 16:9 version "
    "(1920x1080) for a jigsaw puzzle. Keep the same art style, colours, lighting, {bird} markings, "
    "number of birds and scenery. Rearrange and extend the scene sideways; do not stretch, squash "
    "or mirror anything. Keep every bird whole and inside the central three quarters of the width, "
    "with only scenery near the left and right edges. Fill the new areas with distinct details "
    "(different trees, rocks, plants, water) so no two puzzle pieces look alike. "
    "No text, border, grid lines, watermark or people."
)

base = Path(__file__).parent / "landscape"
allp = []
for key, name in BIRDS.items():
    (base / key).mkdir(parents=True, exist_ok=True)
    p = PROMPT.format(bird=name)
    (base / key / "prompt.txt").write_text(p, encoding="utf-8")
    allp.append(f"=== {name} (attach landscape/{key}/reference.webp) ===\n{p}\n")
(base / "all_prompts.txt").write_text("\n".join(allp), encoding="utf-8")
print(len(BIRDS), "landscape prompts")
