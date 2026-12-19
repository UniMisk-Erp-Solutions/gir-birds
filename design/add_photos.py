import json, glob, os
from pathlib import Path
src = Path.home() / "Desktop" / "Gir birds photo"
def one(pattern):
    found = sorted(src.glob(pattern)); assert len(found) == 1, (pattern, found); return found[0].name
# Pictures for birds already in the app.
old = [("peafowl","01.png"),("painted_francolin",str(Path.home() / "Downloads" / "Gemini_Generated_Image_f9cca3687a818a17.png")),
       ("sandgrouse","05.png"),("green_pigeon","06.png"),("spotted_dove","07.png"),("parakeet","08.png"),("barbet","09.png")]
new = [
("mottled_wood_owl","Mottled Wood*","Mottled Wood Owl","ટપકાંવાળું વન ઘુવડ","चितकबरा वन उल्लू"),
("spotted_owlet","Spotted Owlet*","Spotted Owlet","ચીબરી","खूसट उल्लू"),
("serpent_eagle","Crested Serpent*","Crested Serpent Eagle","સાપમાર ગરુડ","सर्प चील"),
("hawk_eagle","Crested Hawk*","Changeable Hawk-Eagle","મોરબાજ","मोरबाज़"),
("indian_robin","Indian Robin*","Indian Robin","દેવચકલી","कलचिड़ी"),
("fantail","White-browed*","White-browed Fantail","નાચણ","नाचन"),
("oriole","Black-hooded*","Black-hooded Oriole","કાળા માથાનો પીળક","काले सिर वाला पीलक"),
("sunbird","Purple Sunbird*","Purple Sunbird","જાંબલી શક્કરખોરો","बैंगनी शक्करखोरा"),
("thick_flowerpecker","Thick-billed*","Thick-billed Flowerpecker","જાડી ચાંચનો ફૂલસૂંઘણો","मोटी चोंच वाला फूलचुक्की"),
("pale_flowerpecker","Gir Flowerpecker*","Pale-billed Flowerpecker","ફૂલસૂંઘણો","फूलचुक्की"),
("pintail","Northern Pintail*","Northern Pintail","સિંગપર","सींकपर"),
("shoveler","8b4b*","Northern Shoveler","ગયણો","तिदारी"),
("gadwall","0eb0*","Gadwall","લુહાર બતક","मैल"),
("wigeon","4b8b*","Eurasian Wigeon","પિયાસણ","पियासन"),
("teal","9228*","Common Teal","નાની મુરઘાબી","छोटी मुर्गाबी"),
("garganey","Garganey*","Garganey","ચેતવા","चैता"),
("osprey","Osprey*","Osprey","માછીમાર","मछलीमार"),
("verditer","Verditer*","Verditer Flycatcher","નીલ માખીમાર","नीलकंठी मक्खीमार"),
("red_flycatcher","Red-breasted*","Red-breasted Flycatcher","લાલ છાતી માખીમાર","लाल सीना मक्खीमार"),
("pitta","Indian Pitta*","Indian Pitta","નવરંગ","नवरंग"),
("jacana","Bronze*","Bronze-winged Jacana","કાંસ્ય-પાંખ જળમાંજર","जल पीपी"),
("forest_1","5445.jpeg","Gir Forest Birds","ગીર જંગલનાં પક્ષીઓ","गिर वन के पक्षी"),
("forest_2","7854.jpeg","Peafowl in Dry Forest","સૂકા જંગલમાં મોર","सूखे जंगल में मोर"),
("forest_3","WhatsApp*","Monsoon in Gir","ગીરમાં ચોમાસું","गिर में मानसून"),
]
lines = [f"{i}|0|{f}" for i, f in old] + [f"{i}|1|{one(p)}" for i, p, *_ in new]
Path("add_photos.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
p = Path("gir_app/assets/data/wildlife.json"); s = p.read_text(encoding="utf-8")
have = {x["id"] for x in json.loads(s)["scenes"]}
rows = [json.dumps({"id": i, "asset": f"assets/puzzles/birds/{i}.jpg", "en": en, "gu": gu, "hi": hi, "animals": [], "facts": []}, ensure_ascii=False)
        for i, _, en, gu, hi in new if i not in have]
if rows:
    end = s.rindex("]")
    p.write_text(s[:end].rstrip() + ",\n    " + ",\n    ".join(rows) + "\n  " + s[end:], encoding="utf-8")
print("scenes:", len(json.loads(p.read_text(encoding="utf-8"))["scenes"]))
