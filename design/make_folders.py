"""Creates images/<NN_Bird>/prompt.txt for the 30 Gir birds."""
from pathlib import Path

COMMON = (
    "Hand-painted watercolor illustration with fine ink detail, warm natural light, rich greens, ochres and earth tones, "
    "a storybook nature-guide look. Portrait 2:3 aspect ratio (1024x1536 or larger). "
    "Location: Gir National Park, Saurashtra, Gujarat, India, a hilly dry deciduous forest of teak, "
    "flame-of-the-forest, acacia and ber, with rocky streams and reddish-brown earth. {season} "
    "Main subject: {bird} Setting: {scene} "
    "Also show {gir}, small and secondary so the bird stays the clear subject. "
    "Composition for a 6-piece puzzle cut into 2 columns and 3 rows of equal squares: one single continuous scene. "
    "Top third: tree canopy, sky or distant cliffs with its own clear landmarks. "
    "Middle third: the main bird, large and whole. "
    "Bottom third: ground, rocks, plants or water. "
    "Add one or two more birds of the same species, smaller, in other squares. "
    "Every square must hold a distinct, recognisable detail, with no plain sky, plain water or empty area, "
    "and a clear up and down so a rotated piece is noticeable. Left and right sides must look different. "
    "Anatomically correct birds. No grid lines, frame, border, text, watermark or people."
)

# (folder name, bird description, background scenario)
BIRDS = [
    ("Indian_Peafowl", "Adult male Indian Peafowl (Pavo cristatus), blue neck, fan crest, train raised in full display.",
     "Gir dry teak forest after the first monsoon rain, wet red soil, rocks, a small stream, fresh leaves, golden morning light."),
    ("Painted_Francolin", "Male Painted Francolin (Francolinus pictus), rufous face, dark body densely spotted white, calling from a rock.",
     "Open scrub grassland with tall golden grass, lichen-covered boulders, thorny bushes and small wildflowers at sunrise."),
    ("Grey_Francolin", "Grey Francolin (Ortygornis pondicerianus), finely barred grey-brown body, buff throat with thin black necklace, walking.",
     "Sandy dirt track through dry thorn scrub, euphorbia cactus, acacia, scattered seed heads, warm evening light."),
    ("Jungle_Bush_Quail", "A small covey of Jungle Bush Quail (Perdicula asiatica), male with barred underparts and chestnut throat with white face stripe.",
     "Stony forest floor among dry grass tufts, fallen teak leaves, pebbles and low shrubs, soft morning light."),
    ("Painted_Sandgrouse", "Pair of Painted Sandgrouse (Pterocles indicus), male with orange-buff barred plumage, black and white forehead bands.",
     "Rocky semi-arid ground at dusk beside a tiny waterhole, gravel, dry grass, thorn bushes, orange and violet sky."),
    ("Yellow-footed_Green_Pigeon", "Yellow-footed Green Pigeon (Treron phoenicopterus), olive-green with grey cap, lilac shoulder patch and bright yellow feet.",
     "Perched in a fruiting banyan tree full of red-orange figs and glossy leaves, hanging roots, blue sky gaps."),
    ("Spotted_Dove", "Spotted Dove (Spilopelia chinensis), rosy-brown breast, black neck patch with white spots, perched.",
     "Flowering flame-of-the-forest (Butea monosperma) branch with vivid orange blossoms, village-edge forest behind."),
    ("Plum-headed_Parakeet", "Pair of Plum-headed Parakeets (Psittacula cyanocephala), male with plum-red head and black collar, female with grey head, long blue-green tails.",
     "Fruiting wild fig and jamun branches in bright forest, green leaves, purple and red fruit."),
    ("Coppersmith_Barbet", "Coppersmith Barbet (Psilopogon haemacephalus), crimson forehead and breast, yellow eye-ring and throat, green back, streaked belly.",
     "Clinging beside its round nest hole in a dead branch of a fig tree covered with small ripe figs and leaves."),
    ("Indian_Eagle-Owl", "Indian Eagle-Owl (Bubo bengalensis), large, ear tufts, orange eyes, streaked brown plumage.",
     "Rocky ravine ledge at twilight, textured cliffs, creepers, dry shrubs, a river below and a rising moon."),
    ("Mottled_Wood_Owl", "Mottled Wood Owl (Strix ocellata), round head without ear tufts, dark eyes, concentric-ringed facial disc, mottled plumage.",
     "Roosting on a gnarled branch of an old dense tamarind tree, textured bark, dappled late-afternoon light."),
    ("Spotted_Owlet", "Two Spotted Owlets (Athene brama), small, yellow eyes, white eyebrows, white-spotted grey-brown plumage.",
     "Huddled at the hollow of an old neem tree, rough bark, green leaves, warm evening glow."),
    ("Crested_Serpent_Eagle", "Crested Serpent Eagle (Spilornis cheela), dark brown with white spots on belly, bare yellow face, yellow eyes, black-and-white crest.",
     "Perched on a bare branch above a forest stream with mossy rocks and riverine trees."),
    ("Changeable_Hawk-Eagle", "Changeable Hawk-Eagle (Nisaetus cirrhatus), pale streaked underparts, long pointed crest, strong feathered legs.",
     "Perched high on a teak tree overlooking rolling dry deciduous Gir forest and hills under a cloudy sky."),
    ("Indian_Robin", "Male Indian Robin (Copsychus fulicatus), glossy black, brown back, chestnut vent, tail cocked high.",
     "On a weathered stone wall with cactus, dry grass, small yellow flowers and scrub behind."),
    ("White-browed_Fantail", "White-browed Fantail (Rhipidura aureola), broad white eyebrow, dark upperparts, white underparts, tail fully fanned.",
     "Shaded riverine woodland with twisting vines, green foliage, small insects and sunlit spots over water."),
    ("Black-hooded_Oriole", "Male Black-hooded Oriole (Oriolus xanthornus), golden yellow body, black head, red bill and eye.",
     "Blossoming red silk-cotton (Bombax ceiba) tree with large red flowers and blue sky."),
    ("Purple_Sunbird", "Male breeding Purple Sunbird (Cinnyris asiaticus), glossy purple-blue-black, thin curved bill, sipping nectar.",
     "Flowering shrub full of red and orange blossoms, buds and leaves, a few butterflies, bright morning."),
    ("Thick-billed_Flowerpecker", "Thick-billed Flowerpecker (Dicaeum agile), tiny, plain olive-grey, short stout bill, faint breast streaks, reddish eye.",
     "Among clusters of ripe fig and mistletoe berries with dense textured leaves."),
    ("Pale-billed_Flowerpecker", "Pale-billed Flowerpecker (Dicaeum erythrorhynchos), tiny, plain olive-brown above, whitish below, pale pinkish curved bill.",
     "Flowering and fruiting mistletoe clusters on a mango branch, orange tubular flowers, glossy leaves."),
    ("Northern_Pintail", "Male Northern Pintail (Anas acuta), chocolate head, white neck stripe, long pointed tail, swimming with a female.",
     "Winter wetland with reeds, lotus leaves, ripples and reflections, soft misty sunrise."),
    ("Northern_Shoveler", "Male Northern Shoveler (Spatula clypeata), green head, huge spatula bill, white breast, chestnut flanks.",
     "Shallow winter marsh with duckweed, water plants, sedges and a muddy bank."),
    ("Gadwall", "Pair of Gadwalls (Mareca strepera), male grey with black rear and white wing patch, female mottled brown.",
     "Reservoir edge with submerged weeds, rocks, dry winter grasses and forested hills behind."),
    ("Eurasian_Wigeon", "Male Eurasian Wigeon (Mareca penelope), chestnut head, cream-yellow forehead, grey flanks, with a female.",
     "Calm lake with grassy banks to graze, water lilies and clear evening reflections."),
    ("Common_Teal", "Male Common Teal (Anas crecca), chestnut head with green eye patch, small size, with a female.",
     "Quiet reed-fringed pool with cattails, floating leaves and dragonflies in golden light."),
    ("Garganey", "Male Garganey (Spatula querquedula), purplish-brown head with broad white eyebrow stripe, grey flanks, with a female.",
     "Flooded grassy wetland with pink water lilies, sedges and ripples under a blue winter sky."),
    ("Osprey", "Osprey (Pandion haliaetus), white underparts, dark eye stripe, rising from water gripping a fish.",
     "Large reservoir with splashing water, dead tree stumps, rocky shore and Gir hills."),
    ("Verditer_Flycatcher", "Male Verditer Flycatcher (Eumyias thalassinus), entire body bright turquoise blue, black mask between eye and bill.",
     "Winter forest clearing, mossy branch, berries, creepers and sunlit green-and-amber foliage."),
    ("Red-breasted_Flycatcher", "Male Red-breasted Flycatcher (Ficedula parva), orange-red throat, grey-brown back, white patches at tail base, tail cocked.",
     "Cool winter woodland, lichen-covered twigs, yellow and green leaves, small white blossoms."),
    ("Indian_Pitta", "Indian Pitta (Pitta brachyura), green back, buff underparts, black eye stripe, blue wing patch, red vent, short tail.",
     "Lush monsoon forest floor with leaf litter, ferns, mushrooms, wet rocks and raindrops."),
]

# One Gir detail per bird, in list order, drawn small in the background.
GIR = [
    "chital deer drinking at the stream", "a mongoose among the rocks", "a chital herd far along the track",
    "a nilgai browsing in the distance", "a chinkara standing near the waterhole", "grey langurs eating figs on a far branch",
    "a Maldhari forest hamlet with a thorn fence far behind", "a grey langur with its young in the trees", "a palm squirrel on the trunk",
    "a porcupine on the riverbank below", "a sambar deer among the trunks far below", "a palm squirrel on a lower branch",
    "a marsh crocodile basking on a rock in the stream", "an Asiatic lion resting on a distant rocky ridge", "a chital deer grazing behind the wall",
    "a sambar deer wading in the shallows", "grey langurs sitting in a far tree", "chital deer below the flowering shrubs",
    "a grey langur feeding in the far canopy", "a palm squirrel on the mango branch", "a marsh crocodile resting on the far bank",
    "a sambar deer drinking at the far edge", "a marsh crocodile's head just above the water near the weeds", "nilgai on the far grassy bank",
    "chital deer at the far side of the pool", "a sambar deer standing among the far sedges", "a marsh crocodile on a rocky shore",
    "a grey langur on a distant branch", "a chital stag in the woodland behind", "an Asiatic lion walking far off between the teak trunks",
]

assert len(BIRDS) == len(GIR) == 30
root = Path(__file__).parent / "images"
for i, ((name, bird, scene), gir) in enumerate(zip(BIRDS, GIR), 1):
    if i <= 20:
        status, season, look = "Resident", "Year-round", ""
    elif i <= 29:
        status, season, look = "Migrant", "Winter", "Season: winter, cool soft light."
    else:
        status, season, look = "Migrant", "Monsoon breeding visitor", "Season: monsoon, wet and green."
    folder = root / f"{i:02d}_{name}"
    folder.mkdir(parents=True, exist_ok=True)
    prompt = COMMON.format(bird=bird, scene=scene, gir=gir, season=look)
    (folder / "prompt.txt").write_text(prompt, encoding="utf-8")
    info = f"Bird: {name.replace('_', ' ')}\nStatus: {status}\nSeason in Gir: {season}\n"
    (folder / "info.txt").write_text(info, encoding="utf-8")
print(len(BIRDS), "folders in", root)
