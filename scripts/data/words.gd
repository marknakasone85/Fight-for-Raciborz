extends RefCounted
## The game in Polish (the owner's choice: Polish first, English if you pick it on the first screen). The game is written in
## English; PL gives the Polish for each line. Words.of(s) turns a line into the chosen language, numbers and names in it
## included (a key with %d or %s matches any number or name there). Profile.data["lang"]: "pl" or "en".
## Lines not here yet stay in English.

const PL := {
	# ---- the first screen
	"The Fight for Racibórz": "Walka o Racibórz",
	"One real town. Eight hundred years of not giving in.": "Jedno prawdziwe miasto. Osiemset lat niepoddawania się.",
	"Your name": "Twoje imię",
	"Friend": "Przyjaciel",
	"Play": "Graj",
	"Play with friends on this Wi-Fi": "Graj z przyjaciółmi w tej sieci Wi-Fi",
	"Phase 0:  The Fall.  Racibórz today": "Etap 0:  Upadek.  Racibórz dziś",
	"Phase 1:  1241.  The Mongols at the gate": "Etap 1:  1241.  Mongołowie u bram",
	"Start at stage %d:  %s": "Zacznij od części %d:  %s",
	"Easy: for younger players": "Łatwy: dla młodszych graczy",
	"Normal": "Normalny",
	"Hard": "Trudny",
	"Blood": "Krew",
	"Won %d times.  In the castle well: %d gold złoty": "Wygrane: %d.  W zamkowej studni: %d złotych",
	"Racibórz today": "Racibórz dziś",
	"Walk around on my own": "Pospaceruj sam",
	"Open my town to friends on this Wi-Fi": "Otwórz miasto dla przyjaciół w tej sieci Wi-Fi",
	"Ask friends for a code": "Pytaj przyjaciół o kod",
	"Quit": "Wyjdź",
	"Friends' towns on this Wi-Fi": "Miasta przyjaciół w tej sieci Wi-Fi",
	"Nobody yet. When somebody on this Wi-Fi opens their town, it shows here by itself.": "Jeszcze nikogo. Kiedy ktoś w tej sieci otworzy swoje miasto, pojawi się tutaj sam.",
	"Join %s's town   (%d here)": "Dołącz do miasta: %s   (tu: %d)",
	"Join %s's town again": "Wróć do miasta: %s",
	"The host's 4-digit code": "Czterocyfrowy kod gospodarza",
	"Friends on this Wi-Fi can see your town in their list.": "Przyjaciele w tej sieci Wi-Fi widzą twoje miasto na swojej liście.",
	"A different version of the game: put the newest one on both computers.": "Inna wersja gry: zainstaluj najnowszą na obu komputerach.",
	"Leave, back to the first screen": "Wyjdź do pierwszego ekranu",
	"Back to the town": "Wróć do miasta",
	"the last train": "ostatni pociąg", "the road from the east": "droga ze wschodu", "the Zamkowy bridge": "Most Zamkowy", "the castle gate": "brama zamku",
	"the market": "rynek", "the bridge": "most", "the gate": "brama", "the arrow": "strzała",
	# ---- keys
	"W A S D  walk     Shift  run     Space  jump     left button  fight     right button  hold them off\nmouse wheel or Q E  another weapon     R  eat     F  talk, buy, use, ride     G  set a trap     T  another trap     H  hide this     Esc  menu":
		"W A S D  chodzenie     Shift  bieg     Spacja  skok     lewy przycisk  walka     prawy przycisk  osłona\nkółko myszy lub Q E  inna broń     R  jedzenie     F  rozmowa, zakupy, użycie, jazda     G  pułapka     T  inna pułapka     H  ukryj     Esc  menu",
	"W A S D  walk     Shift  run     Space  jump     click  use your weapon     mouse wheel or Q E  change it\nF  fly     H  hide this     Esc  menu\n":
		"W A S D  chodzenie     Shift  bieg     Spacja  skok     klik  użyj broni     kółko myszy lub Q E  zmień ją\nF  lot     H  ukryj     Esc  menu\n",
	"F  get into the car": "F  wsiądź do samochodu",
	"F  get out     W S  faster, slower     A D  steer     Shift  floor it": "F  wysiądź     W S  szybciej, wolniej     A D  skręcaj     Shift  gaz do dechy",
	# ---- every level
	"You're down": "Leżysz", "Somebody will help you up": "Ktoś pomoże ci wstać",
	"You're hungry. R to eat": "Jesteś głodny. R, żeby zjeść",
	"You're hungry. R to eat.": "Jesteś głodny. R, żeby zjeść.",
	"You're not hungry.": "Nie jesteś głodny.",
	"You've already got one.": "Już to masz.",
	"Come back with %d gold złoty.": "Wróć, kiedy będziesz miał %d złotych.",
	"%s: %d gold złoty each.": "%s: po %d złotych dla każdego.",
	"RAGE: you hit %d%% harder": "GNIEW: bijesz o %d%% mocniej",
	"%s. Rage makes you hit harder.": "%s. Gniew dodaje ci siły.",
	"One of ours is down": "Jeden z naszych padł",
	"Up! Up, you're no use to me lying down.": "Wstawaj! Wstawaj, na leżąco nic mi po tobie.",
	"On your feet. I can't do that again.": "Na nogi. Drugi raz tego nie zrobię.",
	"Press the number to buy   ·   F to go": "Naciśnij numer, żeby kupić   ·   F, żeby odejść",
	"You have %d gold złoty": "Masz %d złotych",
	"%d gold złoty": "%d złotych",
	"facing %s,  %d m above the sea": "kierunek: %s,  %d m n.p.m.",
	"north": "północ", "north-east": "północny wschód", "east": "wschód", "south-east": "południowy wschód", "south": "południe", "south-west": "południowy zachód",
	"west": "zachód", "north-west": "północny zachód",
	"Polski": "Polski", "English": "English",
	"yours": "twoje",
	"%d gold": "%d zł",
	"hungry": "głodny", "starving: you can't run": "głodujesz: nie możesz biec",
	"Stay and eat as long as you like. Esc to leave.": "Zostań i jedz, ile chcesz. Esc, żeby wyjść.",
	# ---- today's weapons and things
	"Grot": "Grot", "VIS 100": "VIS 100", "Fire axe": "Topór strażacki", "Hunting rifle": "Sztucer myśliwski", "UKM-2000": "UKM-2000",
	"The rifle the Polish army carries today, made in Radom.": "Karabinek, który nosi dziś polskie wojsko. Zrobiony w Radomiu.",
	"The army's pistol today, made in Radom, and named after the Vis of 1935.": "Dzisiejszy pistolet wojska, z Radomia, nazwany po Visie z 1935 roku.",
	"The hunter's own, with a telescope on it. Slow, and it doesn't miss.": "Myśliwego, z lunetą. Wolny i nie chybia.",
	"From the fire station on ul. Wileńska. For doors, mostly.": "Ze straży pożarnej na ulicy Wileńskiej. Głównie do drzwi.",
	"The Polish army's machine gun, made in Tarnów.": "Karabin maszynowy polskiego wojska, z Tarnowa.",
	"the army's pistol": "pistolet wojskowy", "for doors, and close up": "do drzwi i z bliska", "slow, far, through a vest": "wolny, daleki, przebija kamizelkę",
	"the machine gun": "karabin maszynowy",
	"Helmet": "Hełm", "14% less harm": "o 14% mniej obrażeń", "Plate vest": "Kamizelka kuloodporna", "38% less harm": "o 38% mniej obrażeń",
	"Police riot shield": "Tarcza policyjna", "hold the right button behind it": "trzymaj prawy przycisk i schowaj się za nią",
	"Bread": "Chleb", "+40 food, +22 health": "+40 sytości, +22 zdrowia",
	"Żurek": "Żurek", "sour rye soup with sausage: +45 food, +30 health": "żur z kiełbasą: +45 sytości, +30 zdrowia",
	"Kabanosy": "Kabanosy", "thin dry sausages: +30 food, +30 health": "suche kiełbaski: +30 sytości, +30 zdrowia",
	"Tea with lemon": "Herbata z cytryną", "+8 food, +10 health, warm hands": "+8 sytości, +10 zdrowia, ciepłe ręce",
	"First-aid kit": "Apteczka", "+80 health, no food": "+80 zdrowia, bez jedzenia",
	"Tyre spikes": "Kolczatka", "spikes to scatter (G): hurt and slow whoever walks on them": "kolce do rozsypania (G): ranią i spowalniają",
	"Barbed wire": "Drut kolczasty", "3 m of wire on stakes (G): nobody walks through": "3 m drutu na palikach (G): nikt nie przejdzie",
	"Petrol bottle": "Butelka z benzyną", "throw it (G): fire on the ground for ten seconds": "rzuć ją (G): ogień na ziemi przez dziesięć sekund",
	# ---- cut-scenes
	"Space: skip": "Spacja: pomiń",
	"A town on the Oder, in the south of Poland, at the edge of Silesia. A castle older than the town's charter, a market square, and churches older than Poland's kings.":
		"Miasto nad Odrą, na południu Polski, na skraju Śląska. Zamek starszy niż prawa miejskie, rynek i kościoły starsze niż polscy królowie.",
	"Wednesday, late March": "Środa, koniec marca",
	"The war has come from every side at once, and Poland is falling back town by town. The last train from the east is coming in.":
		"Wojna przyszła ze wszystkich stron naraz, a Polska cofa się miasto po mieście. Wjeżdża ostatni pociąg ze wschodu.",
	"Ul. Bosacka": "Ulica Bosacka",
	"The old road east, to Opole and Kraków, goes under the railway here. Tonight it's the only way in, and the last soldiers of the rear guard are holding it.":
		"Stara droga na wschód, do Opola i Krakowa, przechodzi tu pod torami. Dziś w nocy to jedyna droga do miasta, a trzymają ją ostatni żołnierze straży tylnej.",
	"The castle bridge. In 1945, on Good Friday before dawn, the retreating army blew it up. The town built it again. It has always been built again.":
		"Most zamkowy. W 1945 roku, w Wielki Piątek przed świtem, wycofująca się armia go wysadziła. Miasto odbudowało go. Zawsze go odbudowywano.",
	"The castle of Racibórz": "Zamek w Raciborzu",
	"The seat of the Piast dukes of Racibórz since the 1200s, on what was an island in the Oder. In January 1241 it threw back the Mongols.":
		"Siedziba piastowskich książąt raciborskich od XIII wieku, na dawnej wyspie na Odrze. W styczniu 1241 roku odparł Mongołów.",
	"The chapel of St Thomas": "Kaplica św. Tomasza",
	"Built around 1290 by Duke Przemysław, after he sheltered the Bishop of Wrocław here. They call it the pearl of Silesian Gothic. Tonight it's the field hospital.":
		"Zbudowana około 1290 roku przez księcia Przemysława, który dał tu schronienie biskupowi wrocławskiemu. Nazywają ją perłą śląskiego gotyku. Dziś w nocy to szpital polowy.",
	"Dawn": "Świt",
	"There was no Polish flag in the castle. A white tablecloth from the brewery and a red banner from the chapel, sewn together, go up on the gatehouse.":
		"W zamku nie było polskiej flagi. Biały obrus z browaru i czerwony sztandar z kaplicy, zszyte razem, idą w górę na bramie.",
	"The bells": "Dzwony",
	"The chapel's little bell rings, and one by one the churches of the town answer. That's the sound of winning in this game.":
		"Dzwoni mały dzwon kaplicy, a kościoły miasta odpowiadają jeden po drugim. Tak brzmi zwycięstwo w tej grze.",
	"Racibórz, January 1241": "Racibórz, styczeń 1241",
	"A wooden town behind a palisade: a market, the church of St James, and the duke's castle over the frozen Oder. From the east comes news of an army nobody here has ever seen.":
		"Drewniane miasto za palisadą: rynek, kościół św. Jakuba i zamek książęcy nad zamarzniętą Odrą. Ze wschodu przychodzą wieści o wojsku, jakiego nikt tu nie widział.",
	"The Mongols": "Mongołowie",
	"Riders from the steppe, thousands of them, who have burned Kraków and crossed the Vistula. The town can't be held. Everybody goes to the castle, over the river.":
		"Jeźdźcy ze stepu, tysiące, którzy spalili Kraków i przeszli Wisłę. Miasta nie da się utrzymać. Wszyscy idą do zamku, za rzekę.",
	"The castle": "Zamek",
	"The castle on its island has one way in: the gate. The Mongols have come round it on every side.": "Do zamku na wyspie prowadzi jedna droga: brama. Mongołowie otoczyli go ze wszystkich stron.",
	"The legend": "Legenda",
	"The story goes that one arrow from these walls killed their leader, and that they carved his head in stone. The well in the yard is older than the story.":
		"Opowiadają, że jedna strzała z tych murów zabiła ich wodza i że wyrzeźbiono jego głowę w kamieniu. Studnia na dziedzińcu jest starsza niż ta opowieść.",
	"The castle holds": "Zamek się trzyma",
	"In April the Mongols beat the Polish knights at Legnica. The next year they went home. Racibórz castle never fell to them.":
		"W kwietniu Mongołowie pokonali polskie rycerstwo pod Legnicą. Rok później wrócili do siebie. Zamek w Raciborzu nigdy im nie uległ.",
	# ---- the Fall: titles
	"The last train": "Ostatni pociąg", "The road from the east": "Droga ze wschodu", "The Zamkowy bridge": "Most Zamkowy", "The castle gate": "Brama zamku",
	"Racibórz, Wednesday, late March": "Racibórz, środa, koniec marca", "Ul. Bosacka, where it goes under the railway": "Ulica Bosacka, pod wiaduktem kolejowym",
	"Night": "Noc", "The last hours of the night": "Ostatnie godziny nocy",
	"%d.  %s": "%d.  %s",
	"The Fall.  Bread and salt": "Upadek.  Chlebem i solą",
	"The captain meets you at the gate with a loaf and a pinch of salt": "Kapitan wita cię w bramie bochenkiem chleba i szczyptą soli",
	# ---- the Fall: who speaks
	"The driver": "Maszynista", "The President, on the station's loudspeakers": "Prezydent, z głośników na dworcu", "Somebody on the platform": "Ktoś na peronie",
	"A priest with a storm lantern": "Ksiądz z lampą naftową", "The priest": "Ksiądz", "The wounded soldier": "Ranny żołnierz", "A soldier at the back": "Żołnierz z tyłu",
	"A soldier who's staying": "Żołnierz, który zostaje", "Sergeant Kowalczyk": "Sierżant Kowalczyk", "The ambulance driver": "Kierowca karetki",
	"The engineer": "Saper", "The old woman on the bridge": "Staruszka na moście", "The captain": "Kapitan", "An old man by the well": "Starzec przy studni",
	"At the bottom of the well": "Na dnie studni",
	# ---- the Fall: what they say
	"There's no more line. This is Racibórz.": "Dalej nie ma torów. To jest Racibórz.",
	"People of Poland. Hold on. Look after each other. Wherever you are now, that is Poland, and that is where ...": "Polacy. Wytrwajcie. Dbajcie o siebie nawzajem. Gdziekolwiek teraz jesteście, tam jest Polska, i tam właśnie ...",
	"... and then only static.": "... a potem już tylko szum.",
	"What's that humming? ... Up there. Everybody down!": "Co tak buczy? ... Tam, w górze. Padnij!",
	"Stay close to the light, all of you. The Church of the Assumption. It's not far. Follow me, and bring the handcart.": "Trzymajcie się blisko światła. Do kościoła Wniebowzięcia. To niedaleko. Za mną, i weźcie wózek.",
	"In you go. There's soup, and the chapel's warm. In the Polish chapel they're writing the names of the missing on the wall.": "Wchodźcie. Jest zupa, w kaplicy ciepło. W Kaplicy Polskiej piszą na ścianie imiona zaginionych.",
	"I can't stand up. You can. ... Take it. There's a full one in it.": "Ja już nie wstanę. Ty możesz. ... Weź go. Magazynek jest pełny.",
	"The road's still open in the east. There are people on it. Who can walk?": "Droga na wschodzie jest jeszcze otwarta. Są na niej ludzie. Kto może iść?",
	"Take it. I'm staying here with the others. Short bursts, and keep your head down.": "Weź go. Ja zostaję z resztą. Krótkie serie i nie wychylaj się.",
	"Movement past the railway! A patrol, on foot. Let them come into the light.": "Ruch za torami! Patrol, pieszo. Niech wejdą w światło.",
	"Engine! A scout car, and men behind it. Rifles won't do much to it: get round its side, or get the hunter's rifle on it.": "Silnik! Wóz zwiadowczy, a za nim ludzie. Karabinki mało mu zrobią: zajdź go z boku albo weź na niego sztucer myśliwego.",
	"That's bought us ten minutes. Fall back! Two of ours are hit: carry them to the ambulance. I'll cover you.": "Mamy dziesięć minut. Wycofać się! Dwóch naszych jest rannych: zanieście ich do karetki. Osłaniam was.",
	"Got them. I'm going for the bridge, and so should you. Everybody back!": "Mam ich. Jadę na most i wy też. Wszyscy z powrotem!",
	"Mind my leg. ... Mind it!": "Uważaj na nogę. ... Uważaj!",
	"Don't drop me. Please don't drop me.": "Nie upuść mnie. Proszę, nie upuść.",
	"Orders: when they reach the roundabout, the bridge goes up. Get across, all of you.": "Rozkaz: kiedy dojdą do ronda, most wylatuje w powietrze. Przechodźcie, wszyscy.",
	"Not again. In forty-five they blew this bridge up with my father standing on it. I'm not moving.": "Nie znowu. W czterdziestym piątym wysadzili ten most razem z moim ojcem. Nie ruszę się stąd.",
	"Go on, go round me. I'm not in a hurry.": "Idź, obejdź mnie. Ja się nie spieszę.",
	"Leave those! ... She won't move, will she. Fine. Fine! Take them off, and be quick about it. Red wires first.": "Zostaw to! ... Ona się nie ruszy, prawda? Dobrze. Dobrze! Zdejmujcie je, i to szybko. Najpierw czerwone kable.",
	"Pulling the wires out, one at a time. Stay with it.": "Wyciągasz kable, jeden po drugim. Nie odchodź.",
	"You let go of it.": "Puściłeś to.",
	"A charge off the bridge: %d of 4.": "Ładunek zdjęty z mostu: %d z 4.",
	"Then we hold it. Here they come, with the car!": "To go utrzymamy. Idą, i mają wóz!",
	"Look. Up there. Somebody's lighting the castle's windows.": "Patrzcie. Tam w górze. Ktoś zapala światło w oknach zamku.",
	"I've lost six cities. I'm not good at this. But this one has walls.": "Straciłem sześć miast. Nie jestem w tym dobry. Ale to ma mury.",
	"There's one machine gun and not much for it. Short bursts. The barricade's in the gate; the sandbags hold the south.": "Jest jeden karabin maszynowy i mało amunicji. Krótkie serie. Barykada stoi w bramie, worki z piaskiem bronią południa.",
	"In 1241 the Mongols stood where they'll stand. One arrow from these walls killed their leader. They carved his head in stone. It's in the museum over the river.": "W 1241 roku Mongołowie stali tam, gdzie oni staną. Jedna strzała z tych murów zabiła ich wodza. Wyrzeźbili jego głowę w kamieniu. Jest w muzeum za rzeką.",
	"Mortars! Keep moving, don't bunch up. And here's the car: let it come close, it's blind on its sides.": "Moździerze! Ruszajcie się, nie stójcie w kupie. A tu wóz: niech podjedzie, z boków jest ślepy.",
	"The last of them. Hold on: it's nearly light.": "Ostatni. Wytrzymajcie: już prawie świta.",
	"Somebody's found a white tablecloth in the brewery, and somebody else a red banner in the chapel.": "Ktoś znalazł w browarze biały obrus, a ktoś inny w kaplicy czerwony sztandar.",
	"Four hundred mouths. Food for five days. ... Who here can grow a potato?": "Czterysta gąb do wykarmienia. Jedzenia na pięć dni. ... Kto tu umie wyhodować ziemniaka?",
	"A rope, and on it an old iron chest. Inside, wrapped in oilcloth: a crossbow bolt, a rusty key, a sabre's hilt, a medal and a Solidarity badge. Every age of this town is in there. Start the next one from the menu: 1241, the Mongols at the gate.":
		"Lina, a na niej stara żelazna skrzynia. W środku, zawinięte w ceratę: bełt od kuszy, zardzewiały klucz, rękojeść szabli, medal i znaczek Solidarności. Każdy wiek tego miasta. Następny zacznij z menu: 1241, Mongołowie u bram.",
	"%s on the handcart: %d of 3.": "%s na wózku: %d z 3.",
	"A wounded man in the ambulance": "Ranny w karetce",
	"You got everybody to the church": "Wszyscy doszli do kościoła",
	"The road held": "Droga się utrzymała", "The bridge still stands": "Most stoi", "The flag is up on the castle": "Flaga na zamku",
	# ---- the Fall: goals and notes
	"Help unload. The handcart takes three things out of the six on the platform": "Pomóż rozładować. Na wózek zmieszczą się trzy rzeczy z sześciu na peronie",
	"Listen": "Słuchaj",
	"There's a wounded soldier by the door": "Przy drzwiach leży ranny żołnierz",
	"Eat something at the door. Get warm": "Zjedz coś przy drzwiach. Ogrzej się",
	"The church: %d m": "Do kościoła: %d m",
	"Hold the road while the people get past. Buy them minutes": "Utrzymaj drogę, póki ludzie przechodzą. Kup im czas",
	"Hold the road": "Utrzymaj drogę",
	"Carry the wounded to the ambulance": "Zanieś rannych do karetki",
	"Back to the Zamkowy bridge": "Z powrotem na Most Zamkowy",
	"Wounded in the ambulance: %d of 2": "Rannych w karetce: %d z 2",
	"%d of them   ·   %d people got past": "Wrogów: %d   ·   przeszło ludzi: %d",
	"There's an old woman in the middle of the bridge": "Na środku mostu stoi staruszka",
	"Take the four charges off the bridge": "Zdejmij z mostu cztery ładunki",
	"Charges off: %d of 4": "Zdjęte ładunki: %d z 4",
	"Hold the bridge": "Utrzymaj most",
	"%d of them left": "Zostało wrogów: %d",
	"%d of them": "Wrogów: %d",
	"Get ready: the armoury and the kitchen are in the yard": "Przygotuj się: zbrojownia i kuchnia są na dziedzińcu",
	"They'll try before dawn: %d": "Spróbują przed świtem: %d",
	"Hold the gate": "Utrzymaj bramę",
	# ---- the Fall: F
	"F   Put the %s on the handcart (%d of 3)": "F   Połóż na wózku: %s (%d z 3)",
	"F   Kneel by the wounded soldier": "F   Uklęknij przy rannym żołnierzu",
	"F   Lift him into the ambulance": "F   Włóż go do karetki",
	"F   Pick him up (you can't shoot while you carry him)": "F   Podnieś go (niosąc go, nie możesz strzelać)",
	"F   Talk to the old woman": "F   Porozmawiaj ze staruszką",
	"F   Pull the wires out and take the charge off": "F   Wyrwij kable i zdejmij ładunek",
	"F   Look down the well": "F   Zajrzyj do studni",
	"flour": "mąka", "seed potatoes": "sadzeniaki", "medicine": "leki", "ammunition": "amunicja", "a radio": "radio", "blankets": "koce",
	"Flour": "Mąka", "Seed potatoes": "Sadzeniaki", "Medicine": "Leki", "Ammunition": "Amunicja", "A radio": "Radio", "Blankets": "Koce",
	# ---- the Fall: shops
	"Soup at the church door": "Zupa przy drzwiach kościoła", "Eat. You're soaked. Everybody's soaked.": "Jedz. Jesteś przemoczony. Wszyscy są przemoczeni.",
	"Sergeant Kowalczyk's crate": "Skrzynia sierżanta Kowalczyka", "Helmets, vests, plasters. Take what fits and pay what you can.": "Hełmy, kamizelki, plastry. Bierz, co pasuje, i płać, ile możesz.",
	"Mr Wawrzyniec, the hunter": "Pan Wawrzyniec, myśliwy", "Forty years I've shot boar on the Oder. Never thought I'd do this.": "Czterdzieści lat strzelałem do dzików nad Odrą. Nie myślałem, że dożyję czegoś takiego.",
	"The engineers' truck": "Ciężarówka saperów", "We've got wire and spikes. What we haven't got is time.": "Mamy drut i kolce. Nie mamy czasu.",
	"The castle armoury": "Zbrojownia zamkowa", "Wire, petrol, and what the police left behind.": "Drut, benzyna i to, co zostawiła policja.",
	"The castle kitchen": "Kuchnia zamkowa", "Four hundred people and one stove. Eat quickly.": "Czterysta osób i jedna kuchenka. Jedz szybko.",
}

static var _patterns: Array = []          # [regex, Polish] for the keys with numbers or names in them


static func lang() -> String:
	return str(Profile.data.get("lang", "pl"))


## The line in the chosen language
static func of(s: String) -> String:
	if s == "" or lang() != "pl":
		return s
	if PL.has(s):
		return PL[s]
	if _patterns.is_empty():
		for k: String in PL:
			if "%d" in k or "%s" in k:
				var re := RegEx.new()
				var p := "^" + _escape(k).replace("%%", "%").replace("%d", "(-?\\d+)").replace("%s", "(.+?)") + "$"
				if re.compile(p) == OK:
					_patterns.append([re, PL[k]])
	for q: Array in _patterns:
		var m: RegExMatch = (q[0] as RegEx).search(s)
		if m:
			var parts: Array = []
			for i in range(1, m.get_group_count() + 1):
				parts.append(of(m.get_string(i)))
			var out: String = q[1]
			for v: String in parts:                  # (fill in each %d or %s in turn)
				var at := mini(out.find("%d") if out.find("%d") >= 0 else 99999, out.find("%s") if out.find("%s") >= 0 else 99999)
				if at >= out.length():
					break
				out = out.substr(0, at) + v + out.substr(at + 2)
			return out.replace("%%", "%")
	return s


static func _escape(s: String) -> String:
	var out := ""
	for c in s:
		out += ("\\" + c) if c in ".^$*+?()[]{}|\\" else c
	return out


## Every fixed line on every screen in Polish too (Godot translates a label whose whole text matches)
static func setup() -> void:
	var t := Translation.new()
	t.locale = "pl"
	for k: String in PL:
		if not ("%d" in k or "%s" in k):
			t.add_message(k, PL[k])
	TranslationServer.add_translation(t)
	TranslationServer.set_locale(lang())
