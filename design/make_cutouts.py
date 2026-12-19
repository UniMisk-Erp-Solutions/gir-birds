"""10 birds with different main foods: cutout prompts for the body-part puzzle and the food list."""
from pathlib import Path

BIRD = (
    "Hand-painted watercolor illustration with fine ink outline, the same style for a whole bird set. "
    "One single {bird}. Full body in exact side view, facing left, standing, wings folded, tail straight out "
    "and fully visible, both legs and feet visible and not overlapping. Head, beak, body, wing, tail and legs "
    "clearly separate shapes for a body-part puzzle. Plain pure white background, no ground, no branch, "
    "no shadow, no plants, no text. Square 1:1, bird centred with a small margin."
)
FOOD = (
    "Hand-painted watercolor illustration with fine ink outline. {food}, alone, centred, "
    "plain pure white background, no shadow, no text. Square 1:1."
)

# (folder, bird description, main food, food picture)
PICKS = [
    ("13_Crested_Serpent_Eagle", "Crested Serpent Eagle, dark brown with white-spotted belly, yellow face and eyes, black-and-white crest", "Snakes", "One small coiled snake"),
    ("27_Osprey", "Osprey, dark brown back, white underparts, dark eye stripe, hooked beak", "Fish", "One silver freshwater fish"),
    ("10_Indian_Eagle-Owl", "Indian Eagle-Owl, streaked brown, ear tufts, orange eyes", "Rats and mice", "One brown field rat"),
    ("18_Purple_Sunbird", "male Purple Sunbird, glossy purple-black, thin curved beak", "Flower nectar", "One red tubular flower"),
    ("06_Yellow-footed_Green_Pigeon", "Yellow-footed Green Pigeon, olive-green, grey cap, lilac shoulder patch, yellow feet", "Figs", "A small bunch of ripe red figs"),
    ("07_Spotted_Dove", "Spotted Dove, rosy-brown, black neck patch with white spots", "Seeds and grain", "A small heap of grain seeds"),
    ("30_Indian_Pitta", "Indian Pitta, green back, buff underparts, black eye stripe, blue wing patch, red vent, very short tail", "Earthworms", "One earthworm"),
    ("12_Spotted_Owlet", "Spotted Owlet, small, round head, yellow eyes, white spots", "Beetles", "One dark beetle"),
    ("23_Gadwall", "male Gadwall duck, grey body, black rear, white wing patch, orange legs", "Water plants", "A sprig of green underwater pond weed"),
    ("22_Northern_Shoveler", "male Northern Shoveler duck, green head, very broad spoon-shaped beak, white breast, chestnut flank", "Tiny water creatures", "A cluster of tiny water fleas and small shrimp, magnified"),
]

assert len(PICKS) == 10 and len({p[2] for p in PICKS}) == 10
base = Path(__file__).parent
rows = ["# 10 birds and their main food", "", "| No. | Bird | Main food |", "|---|---|---|"]
allp = []
for i, (name, bird, food, picture) in enumerate(PICKS, 1):
    folder = base / "cutouts" / name
    folder.mkdir(parents=True, exist_ok=True)
    label = name[3:].replace("_", " ")
    b, f = BIRD.format(bird=bird), FOOD.format(food=picture)
    (folder / "bird_prompt.txt").write_text(b, encoding="utf-8")
    (folder / "food_prompt.txt").write_text(f, encoding="utf-8")
    rows.append(f"| {i} | {label} | {food} |")
    allp.append(f"=== {label} - bird ===\n{b}\n\n=== {label} - food ({food}) ===\n{f}\n")
(base / "birds_food.md").write_text("\n".join(rows) + "\n", encoding="utf-8")
(base / "cutout_prompts.txt").write_text("\n".join(allp), encoding="utf-8")
print(len(PICKS), "birds done")
