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
	"A rope, and on it an old iron chest. Inside, wrapped in oilcloth: a crossbow bolt, a rusty key, a sabre's hilt, a medal and a Solidarity badge. Every age of this town is in there. Next, from the menu: Uncle's allotment, and then 1241, the Mongols at the gate.":
		"Lina, a na niej stara żelazna skrzynia. W środku, zawinięte w ceratę: bełt od kuszy, zardzewiały klucz, rękojeść szabli, medal i znaczek Solidarności. Każdy wiek tego miasta. Dalej, z menu: Działka wujka, a potem 1241, Mongołowie u bram.",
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
	# ---- 1241: titles and shops
	"Before dark": "Przed zmrokiem", "After dark": "Po zmroku", "The last hour of the night": "Ostatnia godzina nocy",
	"The market": "Rynek", "The bridge": "Most", "The gate": "Brama", "The arrow": "Strzała",
	"Spear": "Włócznia", "long reach": "daleki zasięg", "Hunting bow": "Łuk myśliwski", "from far away": "z daleka", "Mace": "Buzdygan",
	"goes through armour": "przebija zbroję", "Knight's sword": "Miecz rycerski", "Kettle hat": "Kapalin", "Shield with the Silesian eagle": "Tarcza ze śląskim orłem",
	"Mail shirt": "Kolczuga", "fills you up (+40 food, +22 health)": "syci (+40 sytości, +22 zdrowia)", "Smoked cheese": "Oscypek wędzony",
	"+30 food, +35 health": "+30 sytości, +35 zdrowia", "Honey": "Miód", "+15 food, +60 health": "+15 sytości, +60 zdrowia", "Beer": "Piwo",
	"+10 food, and courage for a minute": "+10 sytości i odwaga na minutę", "Healer's herbs": "Zioła znachorki", "Iron garlic": "Żelazny czosnek",
	"spikes to scatter (G): hurt, slow, throw riders": "kolce do rozsypania (G): ranią, spowalniają, zrzucają jeźdźców", "Stake fence": "Płot z zaostrzonych pali",
	"sharp stakes, 3 m (G): go round or hack through": "ostre pale, 3 m (G): trzeba obejść albo porąbać", "Pot of burning pitch": "Garnek płonącej smoły",
	"Bolko the smith, ul. Długa": "Kowal Bolko, ulica Długa", "Iron first, talking after.": "Najpierw żelazo, potem gadanie.",
	"Lasota the hunter": "Myśliwy Lasota", "A bow is for people who like to stay alive.": "Łuk jest dla tych, którzy chcą pożyć.",
	"The market women": "Przekupki", "Eat. Nobody ever won anything hungry.": "Jedz. Nikt jeszcze nie wygrał niczego na głodnego.",
	"Ofka the healer, by St James's": "Znachorka Ofka, przy św. Jakubie", "Tastes like a ditch. Works.": "Smakuje jak rów. Działa.",
	"Whatever we've got. Pay if you live.": "Co mamy, to dajemy. Zapłacisz, jak przeżyjesz.", "The soup's gone. There's bread.": "Zupy już nie ma. Jest chleb.",
	# ---- 1241: who speaks, and what they say
	"The captain of the castle": "Kasztelan", "Somebody on the bridge": "Ktoś na moście",
	"I've crossed this bridge for seventy years. Let them go round.": "Chodzę po tym moście od siedemdziesięciu lat. Niech mnie obchodzą.",
	"Mongols? I've buried three husbands. Mind the ice.": "Mongołowie? Pochowałam trzech mężów. Uważaj na lód.",
	"You go. I'm waiting for the fish.": "Idź. Ja czekam na ryby.",
	"Racibórz, January 1241. Scouts from the east, they say. Buy yourself something better than that axe.": "Racibórz, styczeń 1241. Mówią, że zwiadowcy ze wschodu. Kup sobie coś lepszego niż ta siekiera.",
	"The town can't be held. Everybody to the castle! You: stay behind them and keep the riders off.": "Miasta nie utrzymamy. Wszyscy do zamku! Ty: zostań za nimi i trzymaj jeźdźców z dala.",
	"Take a bow, everybody, and get up on the platforms.": "Każdy bierze łuk i na pomosty.",
	"They're coming back, and this time he's with them. Look: the one with the red plume.": "Wracają, i tym razem on jest z nimi. Patrzcie: ten z czerwonym pióropuszem.",
	"There's a chest down there. The old duke's crossbow, and three bolts. My grandfather swore it never missed.": "Na dole jest skrzynia. Kusza starego księcia i trzy bełty. Mój dziad przysięgał, że nigdy nie chybiła.",
	"Buy something to fight with. The smith is at the corner of ul. Długa": "Kup coś do walki. Kowal jest na rogu ulicy Długiej",
	"Riders, from the west gate! Everybody to St James's! You, with me!": "Jeźdźcy, od zachodniej bramy! Wszyscy do św. Jakuba! Ty, za mną!",
	"Defend the market": "Broń rynku",
	"More of them, from the south! Mind the archers!": "Następni, od południa! Uważajcie na łuczników!",
	"From the east too. That one's in iron: a mace, if you've got one!": "Od wschodu też. Ten jest w żelazie: buzdygan, jeśli masz!",
	"The market held": "Rynek się utrzymał",
	"That was only the front of it. The whole valley's burning. We go to the castle, now.": "To była tylko straż przednia. Płonie cała dolina. Idziemy do zamku, teraz.",
	"Get your breath back. Eat something": "Złap oddech. Zjedz coś",
	"Get the people over the bridge and into the castle": "Przeprowadź ludzi przez most do zamku",
	"Behind you!": "Za tobą!",
	"There's something in the water. Mother of God, there's people in the water!": "Coś jest w wodzie. Matko Boska, w wodzie są ludzie!",
	"Utopki! The drowned. The river gives them back when there's war. Keep them off the people!": "Utopki! Topielcy. Rzeka oddaje ich, kiedy jest wojna. Nie dopuśćcie ich do ludzi!",
	"%d safe   ·   %d on the road": "Bezpiecznych: %d   ·   w drodze: %d",
	"That's everybody. Now you! Run, we're shutting the gate!": "To już wszyscy. Teraz ty! Biegiem, zamykamy bramę!",
	"Get inside the castle": "Wejdź do zamku", "%d saved": "Uratowanych: %d", "%d people saved": "Uratowanych: %d",
	"Shut it! ... Good. Now they'll have to knock.": "Zamykać! ... Dobrze. Teraz muszą zapukać.",
	"The gate is shut": "Brama zamknięta",
	"Get ready. Bread and iron are in the yard; the platforms are by the gate": "Przygotuj się. Chleb i żelazo są na dziedzińcu, pomosty przy bramie",
	"They'll be here in %d": "Będą tu za %d",
	"They've built a ram. It's nothing without the men who push it: shoot the men!": "Zbudowali taran. Bez ludzi, którzy go pchają, jest niczym: strzelajcie do ludzi!",
	"The noise has brought the drowned up the hill. They don't care whose side they're on. They only like the living.": "Hałas przywiódł topielców na wzgórze. Nie obchodzi ich, kto po czyjej stronie. Lubią tylko żywych.",
	"The gate held": "Brama wytrzymała", "The yard held": "Dziedziniec się utrzymał",
	"They're pulling back. ... No. They're making room for somebody.": "Cofają się. ... Nie. Robią miejsce dla kogoś.",
	"Eat, and see to the gate": "Zjedz i dopilnuj bramy",
	"Our arrows don't reach him, and when they do they bounce. But there's an old story about the well in this yard.": "Nasze strzały do niego nie dolatują, a jak dolecą, to się odbijają. Ale jest stara opowieść o studni na tym dziedzińcu.",
	"Go down the well in the castle yard": "Zejdź do studni na zamkowym dziedzińcu",
	"He won't come near while it's quiet. Ring the chapel bell": "Nie podejdzie, póki jest cicho. Uderz w dzwon kaplicy",
	"He's coming to see who rings. To the platforms. One shot": "Idzie zobaczyć, kto dzwoni. Na pomosty. Jeden strzał",
	"The dead stop when it rings. And look: he's riding in!": "Umarli stają, kiedy dzwoni. I patrzcie: on wjeżdża!",
	"He's turning back. Ring it again! I'll find you more bolts.": "Zawraca. Dzwoń jeszcze raz! Znajdę ci więcej bełtów.",
	"Ring the chapel bell again": "Uderz w dzwon jeszcze raz",
	"... In the throat. Just like my grandfather said.": "... W gardło. Tak jak mówił mój dziad.",
	"1241.  The castle holds": "1241.  Zamek się trzyma", "Every bell in the town is ringing": "Dzwonią wszystkie dzwony w mieście",
	"The gate's gone! Hold them in the yard!": "Brama padła! Trzymajcie ich na dziedzińcu!",
	"The barricade's gone! Hold them in the yard!": "Barykada padła! Trzymajcie ich na dziedzińcu!",
	"the market women sell bread": "przekupki sprzedają chleb",
	"No bolts left. Lasota has more by the well.": "Nie ma już bełtów. Lasota ma więcej przy studni.",
	"Nothing to eat: %s.": "Nie ma nic do jedzenia: %s.", "You're hungry. R to eat; %s.": "Jesteś głodny. R, żeby zjeść; %s.",
	"somebody always has soup: the church door, the sergeant, the castle kitchen": "ktoś zawsze ma zupę: przy kościele, u sierżanta, w zamkowej kuchni",
	"F   Get down": "F   Zsiądź", "F   Get off the wagon": "F   Zejdź z wozu", "F   Ride the horse": "F   Dosiądź konia",
	"F   Drive the wagon (people can ride in the back)": "F   Powoź wozem (ludzie mogą jechać z tyłu)",
	"F   Go down the well on the rope": "F   Zejdź do studni po linie", "F   Ring the chapel bell": "F   Uderz w dzwon kaplicy",
	"Iron! A mace or a crossbow goes through it; a blade mostly doesn't.": "Żelazo! Buzdygan albo kusza je przebiją; ostrze raczej nie.",
	"It doesn't even slow him down. Only the crossbow from the well will do it.": "Nawet go to nie spowolniło. Tylko kusza ze studni da radę.",
	"No traps. The smith sells iron garlic and stake fences; the castle armoury has pitch.": "Brak pułapek. Kowal sprzedaje żelazny czosnek i pale, zbrojownia zamkowa ma smołę.",
	"  (right button)": "  (prawy przycisk)", "%d bolts": "Bełty: %d", "  (R to eat)": "  (R: jedz)", "  (G to use, T for another)": "  (G: użyj, T: inna)", "shield (right button)": "tarcza (prawy przycisk)",
	"Defend": "Broń", "Hold": "Utrzymaj", "1 minute": "1 minuta", "%d minutes": "%d min",
	"%d people of Racibórz got to the castle alive.\n%d Mongols and drowned didn't.\nIt took you %s.\n\nYour %d gold złoty are in the castle well. They'll still be there in 1648.\n\n":
		"%d mieszkańców Raciborza dotarło żywych do zamku.\n%d Mongołów i topielców nie.\nZajęło ci to: %s.\n\nTwoje %d złotych leży w zamkowej studni. Będą tam jeszcze w 1648 roku.\n\n",
	"WHAT'S TRUE\nIn January 1241 a Mongol army came to Racibórz, and the castle didn't fall. In April they beat the Polish knights at Legnica, and the next year they went home. The story of the single arrow, the hunter with Lasota, and the stone head that looks at the well is an old legend of this town.\n\n":
		"CO JEST PRAWDĄ\nW styczniu 1241 roku pod Racibórz przyszło wojsko mongolskie, a zamek nie upadł. W kwietniu Mongołowie pokonali polskie rycerstwo pod Legnicą, a rok później wrócili do siebie. Opowieść o jednej strzale, myśliwym Lasocie i kamiennej głowie patrzącej na studnię to stara legenda tego miasta.\n\n",
	# ---- weapons of every age
	"The sword of the Piast knights who held this castle against the Mongols.": "Miecz piastowskich rycerzy, którzy bronili tego zamku przed Mongołami.",
	"Crossbow": "Kusza", "Slow, silent, and it goes through mail. One bolt is said to have saved the town.": "Wolna, cicha i przebija kolczugę. Podobno jeden bełt ocalił miasto.",
	"Szabla": "Szabla", "The Polish sabre: light, curved and very quick.": "Polska szabla: lekka, zakrzywiona i bardzo szybka.",
	"Hussar's lance": "Kopia husarska", "The kopia of the winged hussars, about five metres of hollowed fir.": "Kopia skrzydlatej husarii: około pięciu metrów wydrążonej jodły.",
	"War scythe": "Kosa bojowa", "A farmer's scythe with the blade set straight. With these they took the cannon at Racławice.": "Chłopska kosa z ostrzem postawionym na sztorc. Takimi zdobyto armaty pod Racławicami.",
	"Vis wz. 35": "Vis wz. 35", "Designed and made in Radom. One of the best army pistols of its time.": "Zaprojektowany i zrobiony w Radomiu. Jeden z najlepszych pistoletów wojskowych swoich czasów.",
	"Błyskawica": "Błyskawica", "\"Lightning\": the submachine gun the Polish underground built in secret workshops.": "Pistolet maszynowy, który polskie podziemie budowało w tajnych warsztatach.",
	"Woodcutter's axe": "Siekiera drwala", "Every house has one. It opens doors, logs and helmets.": "Jest w każdym domu. Otwiera drzwi, kłody i hełmy.",
	"The weapon of every town guard: long enough to stop a horse.": "Broń każdego strażnika miejskiego: dość długa, żeby zatrzymać konia.",
	"Iron on a stick. Armour doesn't help much against it.": "Żelazo na kiju. Zbroja niewiele przed nim chroni.",
	"Yew from the woods by Obora. Quick, quiet, and good against anybody without armour.": "Cis z lasów pod Oborą. Szybki, cichy i dobry na każdego bez zbroi.",
	"nobody has joined yet": "nikt jeszcze nie dołączył", "NO WORD FROM THE HOST for %d s": "BRAK WIEŚCI OD GOSPODARZA od %d s",
	"%d people came in on the road from the east while you held it.\n%d soldiers with no flag didn't get past.\nIt took you %s.\n\n":
		"%d ludzi przeszło drogą ze wschodu, kiedy jej broniłeś.\n%d żołnierzy bez flagi nie przeszło.\nZajęło ci to: %s.\n\n",
	"On the handcart: %s. Left on the platform: %s. People will remember.\n\n": "Na wózku: %s. Na peronie zostało: %s. Ludzie to zapamiętają.\n\n",
	"WHAT'S TRUE\nThe castle stands where the road from the east meets the bridge into the town. In 1945 the retreating army really did blow up the Zamkowy bridge. The Church of the Assumption has a Polish Chapel, and the town's patron is St Marcellus. The war is a story that hasn't happened.\n\n":
		"CO JEST PRAWDĄ\nZamek stoi tam, gdzie droga ze wschodu spotyka się z mostem do miasta. W 1945 roku wycofująca się armia naprawdę wysadziła Most Zamkowy. W kościele Wniebowzięcia jest Kaplica Polska, a patronem miasta jest św. Marceli. Ta wojna jest opowieścią, która się nie wydarzyła.\n\n",
	"Something's down the castle well. Esc to leave.": "Coś jest w zamkowej studni. Esc, żeby wyjść.",
	# ---- Uncle's allotment
	"Phase 0:  Uncle's allotment.  Holy Thursday": "Etap 0:  Działka wujka.  Wielki Czwartek", "across the town": "przez miasto", "the huts": "altanki",
	"Across the town": "Przez miasto", "The huts": "Altanki", "Holy Thursday, the next morning": "Wielki Czwartek, następnego ranka", "The allotments off ul. Ogrodowa": "Ogródki działkowe przy ulicy Ogrodowej",
	"the open shop on the Rynek, or Mrs Jadwiga in the gardens": "otwarty sklep na Rynku albo pani Jadwiga na działkach",
	"last year's, from the gardens: +15 food, +60 health": "zeszłoroczny, z działek: +15 sytości, +60 zdrowia", "Kluski": "Kluski", "plain dumplings: +50 food, +30 health": "kluski: +50 sytości, +30 zdrowia",
	"A shop on the Rynek, door open": "Sklep na Rynku, drzwi otwarte", "Nobody's here. There's a jar by the till: people are paying what they can.": "Nikogo tu nie ma. Przy kasie stoi słoik: ludzie płacą, ile mogą.",
	"Mrs Jadwiga's hut": "Altanka pani Jadwigi", "Take what you need. Bring back what you can.": "Bierz, co potrzebujesz. Oddasz, co zdołasz.",
	"Holy Thursday": "Wielki Czwartek",
	"Morning. The town is whole, and empty. The captain is counting: four hundred people, food for five days. Your uncle had an allotment on the far side of town.":
		"Rano. Miasto jest całe i puste. Kapitan liczy: czterysta osób, jedzenia na pięć dni. Twój wujek miał działkę na drugim końcu miasta.",
	"The allotments": "Działki",
	"Hundreds of little huts and gardens, each one somebody's whole summer. A patrol of eight is going through them, kicking doors in and filling sacks.":
		"Setki altanek i ogródków, każdy to czyjeś całe lato. Patrol ośmiu ludzi idzie przez nie, wyważa drzwi i napełnia worki.",
	"Evening Mass": "Msza wieczorna",
	"At the Gloria every bell in Racibórz rings at once. Then, as in every Catholic church on Holy Thursday, they fall silent until Easter. It's suddenly very quiet.":
		"Na Gloria dzwonią naraz wszystkie dzwony Raciborza. Potem, jak w każdym kościele katolickim w Wielki Czwartek, milkną aż do Wielkanocy. Nagle robi się bardzo cicho.",
	"One bell doesn't stop": "Jeden dzwon nie milknie",
	"It goes on and on, down by the river. The Oder is much too high, brown and quick. Somebody's standing in it up to the waist, quite still, facing the town.":
		"Dzwoni i dzwoni, nad rzeką. Odra jest za wysoka, brunatna i szybka. Ktoś stoi w niej po pas, zupełnie nieruchomo, twarzą do miasta.",
	"Your neighbour, pushing the handcart": "Sąsiad, który pcha wózek", "Your neighbour": "Sąsiad",
	"The Zamkowy bridge, still standing. The charges are at the bottom of the river.": "Most Zamkowy wciąż stoi. Ładunki leżą na dnie rzeki.",
	"The column of Our Lady. They put it up in 1727, when the plague left the town. Every shop on the square has its door open, and there's nobody in any of them.":
		"Kolumna Maryjna. Postawili ją w 1727 roku, kiedy zaraza opuściła miasto. Każdy sklep na Rynku ma otwarte drzwi i w żadnym nikogo nie ma.",
	"The old hospital. It's been shut since 2004. ... There. A light, on the second floor. It's moving. ... Not today. Keep walking.":
		"Stary szpital. Zamknięty od 2004 roku. ... Tam. Światło, na drugim piętrze. Rusza się. ... Nie dzisiaj. Idziemy dalej.",
	"Park Roth. The pond, the old trees, the concert shell. Look at the ducks: nobody's fed them for a week.": "Park Rotha. Staw, stare drzewa, muszla koncertowa. Spójrz na kaczki: od tygodnia nikt ich nie karmił.",
	"Who here can grow a potato? ... You. Your uncle had an allotment, didn't he? Take the handcart and your neighbour. Bring back what grows.":
		"Kto tu umie wyhodować ziemniaka? ... Ty. Twój wujek miał działkę, prawda? Weź wózek i sąsiada. Przynieście, co urośnie.",
	"Listen. Doors. They're going through the huts, hut by hut. Eight of them. We know these lanes and they don't.": "Słuchaj. Drzwi. Idą od altanki do altanki. Ośmiu. My znamy te alejki, a oni nie.",
	"F   Open Uncle's hut": "F   Otwórz altankę wujka", "F   Dig the first bed (stay with it)": "F   Przekop pierwszą grządkę (nie odchodź)", "F   Light the stove and cook": "F   Rozpal piec i gotuj",
	"Uncle's hut": "Altanka wujka", "A stove, a water butt, a brick oven out the back, and on the shelf a jar of last year's honey.": "Piecyk, beczka na deszczówkę, z tyłu ceglany piec, a na półce słoik zeszłorocznego miodu.",
	"Digging. Stay with it.": "Kopiesz. Nie odchodź.",
	"Flour from the handcart, warm water, a pinch of salt. Roll it, cut it, boil it till it floats. The first plain dumplings, and a loaf in the oven for the castle.":
		"Mąka z wózka, ciepła woda, szczypta soli. Rozwałkować, pokroić, gotować, aż wypłyną. Pierwsze kluski i bochenek w piecu dla zamku.",
	"Mrs Jadwiga": "Pani Jadwiga", "No flour? I've half a bag. ... Roll it thinner. Thinner! There. Now they'll float.": "Nie masz mąki? Mam pół worka. ... Cieniej rozwałkuj. Cieniej! No. Teraz wypłyną.",
	"It's seen us! Get behind something!": "Zobaczył nas! Schowaj się za czymś!", "You crossed the town": "Przeszliście przez miasto", "The allotments: %d m": "Do działek: %d m",
	"Take the handcart across the town to the allotments": "Przeprowadź wózek przez miasto na działki", "Clear the gardens: eight of them": "Oczyść działki: jest ich ośmiu",
	"They've seen us! Use the hedges!": "Zobaczyli nas! Kryj się za żywopłotami!", "More of them, from the road! By the water butts, quick!": "Następni, od drogi! Za beczki, szybko!",
	"The gardens are yours": "Działki są wasze", "A neighbour, from under a bed": "Sąsiadka, spod łóżka", "Are they gone? ... They are. Holy Mother, they are.": "Poszli? ... Poszli. Matko Święta, poszli.",
	"The first bed, dug. You plant the seed potatoes from the handcart, a foot apart, the way your uncle did.": "Pierwsza grządka przekopana. Sadzisz sadzeniaki z wózka, co trzydzieści centymetrów, tak jak wujek.",
	"No seed potatoes? Here. My husband kept these for spring. He'd want them in the ground.": "Nie masz sadzeniaków? Masz. Mój mąż trzymał je na wiosnę. Chciałby, żeby były w ziemi.",
	"Dig the first bed, in front of the hut": "Przekop pierwszą grządkę przed altanką", "Cook: the stove in the hut": "Gotuj: piecyk w altance", "A home": "Dom",
	"Somebody's got an accordion. Sit down. Eat. Nobody's going to hurry you today.": "Ktoś ma akordeon. Siadaj. Jedz. Dziś nikt cię nie pogania.",
	"Uncle's allotment.  A home": "Działka wujka.  Dom", "Next: phase 1, 1241. The river has given somebody back": "Dalej: etap 1, rok 1241. Rzeka kogoś oddała",
	"You crossed the whole town with a handcart and took the gardens back from %d soldiers.\nIt took you %s.\n\n": "Przeszedłeś z wózkiem przez całe miasto i odbiłeś działki %d żołnierzom.\nZajęło ci to: %s.\n\n",
	"WHAT'S TRUE\nThe column of Our Lady on the Rynek was put up in 1727, after the plague. The old hospital on ul. Bema has stood empty for years. On Holy Thursday the church bells ring at the Gloria and then stay silent until Easter. The allotments are real; the war isn't.\n\n":
		"CO JEST PRAWDĄ\nKolumnę Maryjną na Rynku postawiono w 1727 roku, po zarazie. Stary szpital przy ulicy Bema od lat stoi pusty. W Wielki Czwartek dzwony biją na Gloria, a potem milkną aż do Wielkanocy. Działki są prawdziwe, wojna nie.\n\n",
	"Phase 1 is next: 1241, from the menu. Esc to leave.": "Następny jest etap 1: rok 1241, z menu. Esc, żeby wyjść.",
	# ---- 2032
	"Phase 9:  2032.  The last Polish pocket": "Etap 9:  2032.  Ostatni polski przyczółek", "the camp": "obóz", "the machines": "maszyny", "the counter-attack": "kontratak",
	"The camp": "Obóz", "The machines": "Maszyny", "The counter-attack": "Kontratak",
	"Racibórz, January 2032: one of the last Polish pockets": "Racibórz, styczeń 2032: jeden z ostatnich polskich przyczółków",
	"February: they come for the castle": "Luty: idą po zamek", "August: the town comes back": "Sierpień: miasto wraca",
	"the castle kitchen has pierogi": "w zamkowej kuchni są pierogi", "Pierogi": "Pierogi", "ruskie, with potato and cheese: +45 food, +35 health": "ruskie, z ziemniakami i serem: +45 sytości, +35 zdrowia",
	"Bigos": "Bigos", "hunter's stew: +50 food, +30 health": "bigos myśliwski: +50 sytości, +30 zdrowia",
	"Pierogi. There are always pierogi. That's what we're fighting for.": "Pierogi. Zawsze są pierogi. O to przecież walczymy.",
	"Everything that doesn't need a network. Wire, petrol, and the old things off the wall.": "Wszystko, co nie potrzebuje sieci. Drut, benzyna i stare rzeczy ze ściany.",
	"Poland has been divided again. A treaty, a temporary administration, and one morning the lights, the phones and the money were switched off from far away. Racibórz is one of the last pockets still Polish.":
		"Polskę znowu podzielono. Traktat, tymczasowy zarząd, a pewnego ranka ktoś z daleka wyłączył prąd, telefony i pieniądze. Racibórz to jeden z ostatnich skrawków, które są jeszcze polskie.",
	"On the north bank, past ul. Bosacka, they've put up wire. The people they took from the villages are in there. The castle can see it from its windows.":
		"Na północnym brzegu, za ulicą Bosacką, postawili druty. Są tam ludzie zabrani z wiosek. Z okien zamku to widać.",
	"The Prime Minister of Poland": "Premier Polski",
	"Karol Nawrocki, Prime Minister of Poland": "Karol Nawrocki, premier Polski", "Prime Minister Karol Nawrocki": "Premier Karol Nawrocki",
	"Prime Minister Dominik Tarczyński, on the radio": "Premier Dominik Tarczyński, przez radio",
	"London is with Racibórz. Our lads are on the bridge, and half of them have a Polish grandmother.": "Londyn jest z Raciborzem. Nasi chłopcy są na moście, a połowa z nich ma polską babcię.",
	"The British Prime Minister, Dominik Tarczyński, sends his soldiers: in England Polish is the most spoken language after English, and Britain remembers the Polish pilots of 303 Squadron. Japan's Prime Minister, Yoshi Nakasone, sends weapons, soldiers and doctors.":
		"Premier Wielkiej Brytanii, Dominik Tarczyński, przysyła swoich żołnierzy: w Anglii po angielsku najczęściej mówi się po polsku, a Wielka Brytania pamięta polskich lotników z Dywizjonu 303. Premier Japonii, Yoshi Nakasone, przysyła broń, żołnierzy i lekarzy.",
	"He came down out of the sky over the castle, on white wings, in a dark suit and the white and red sash. He doesn't carry a gun. He doesn't need one.":
		"Zstąpił z nieba nad zamkiem na białych skrzydłach, w ciemnym garniturze i biało-czerwonej szarfie. Nie nosi broni. Nie potrzebuje jej.",
	"Drones by the hundred, and things that walk. Very few soldiers. What beats them is what doesn't need a network: stone walls, bells, bread, and the old weapons on the castle wall.":
		"Setki dronów i rzeczy, które chodzą. Bardzo mało żołnierzy. Pokonuje je to, co nie potrzebuje sieci: kamienne mury, dzwony, chleb i stara broń na zamkowym murze.",
	"Summer": "Lato", "All winter the town burned. In the summer the counter-attack comes, and this time Racibórz isn't alone.": "Całą zimę miasto płonęło. Latem przychodzi kontratak, i tym razem Racibórz nie jest sam.",
	"The Americans": "Amerykanie",
	"The President of the United States, Hakeem Al-Marylandi, leads his soldiers himself. About nine million Americans have Polish roots, and Chicago is one of the biggest Polish cities in the world.":
		"Prezydent Stanów Zjednoczonych, Hakeem Al-Marylandi, sam prowadzi swoich żołnierzy. Około dziewięciu milionów Amerykanów ma polskie korzenie, a Chicago to jedno z największych polskich miast na świecie.",
	"The British and the Japanese": "Brytyjczycy i Japończycy",
	"In England, Polish is the most spoken language after English, and the British remember the Polish pilots of 303 Squadron. Japan's Prime Minister, Yoshi Nakasone, sends weapons, soldiers and doctors.":
		"W Anglii po angielsku najczęściej mówi się po polsku, a Brytyjczycy pamiętają polskich lotników z Dywizjonu 303. Premier Japonii, Yoshi Nakasone, przysyła broń, żołnierzy i lekarzy.",
	"15 August": "15 sierpnia",
	"The Assumption, and the day of the 1920 miracle. The houses that burned are going up again, as they always have here. The young ones set the long table themselves.":
		"Wniebowzięcie i dzień Cudu nad Wisłą z 1920 roku. Spalone domy znowu rosną, jak zawsze tutaj. Młodzi sami nakrywają długi stół.",
	"Poles in the world": "Polacy w świecie",
	"Copernicus put the Sun in the middle. Maria Skłodowska-Curie won two Nobel prizes. Łukasiewicz lit the first paraffin lamp. Funk found vitamins. Modrzejewski bridged American rivers. Rejewski's team broke the Enigma.":
		"Kopernik postawił Słońce w środku. Maria Skłodowska-Curie zdobyła dwa Noble. Łukasiewicz zapalił pierwszą lampę naftową. Funk odkrył witaminy. Modrzejewski przerzucił mosty nad amerykańskimi rzekami. Zespół Rejewskiego złamał Enigmę.",
	"And more": "I więcej",
	"Chopin. Banach. Pilecki, who went into Auschwitz on purpose. Irena Sendler, who carried children out of the ghetto. John Paul II. Solidarity. And Eichendorff, the poet, born just down the road at Łubowice.":
		"Chopin. Banach. Pilecki, który dobrowolnie poszedł do Auschwitz. Irena Sendlerowa, która wynosiła dzieci z getta. Jan Paweł II. Solidarność. I Eichendorff, poeta, urodzony tuż obok, w Łubowicach.",
	"A small town in a good country.": "Małe miasto w dobrym kraju.",
	"They've got four hundred of ours behind that wire, and they think we're too scared to come out. Bring them home.": "Mają za tymi drutami czterystu naszych i myślą, że boimy się wyjść. Przyprowadź ich do domu.",
	"I'm told this is the last castle. Then this is where we stop running.": "Mówią, że to ostatni zamek. To tutaj przestajemy uciekać.",
	"The President of the United States": "Prezydent Stanów Zjednoczonych",
	"Mr Prime Minister. We'd have been here sooner, but the pierogi line at O'Hare was very long.": "Panie Premierze. Bylibyśmy wcześniej, ale kolejka po pierogi na lotnisku O'Hare była bardzo długa.",
	"F   Cut the chain on the camp gate": "F   Przetnij łańcuch na bramie obozu", "Free the people in the camp north of the castle": "Uwolnij ludzi z obozu na północ od zamku",
	"Cut the chain on the gate": "Przetnij łańcuch na bramie", "A woman from the camp": "Kobieta z obozu",
	"We heard you shooting and we didn't dare hope. ... Which way? Which way is home?": "Słyszeliśmy strzały i baliśmy się mieć nadzieję. ... Którędy? Którędy do domu?",
	"Get them to the castle. Drones are coming": "Doprowadź ich do zamku. Lecą drony", "%d home   ·   %d on the way": "W domu: %d   ·   w drodze: %d",
	"%d people out of the camp": "Uwolnionych z obozu: %d", "Hold the castle with him": "Utrzymaj zamek razem z nim",
	"They've walled off ul. Zamkowa. Hold on": "Zamurowali ulicę Zamkową. Trzymaj się", "A wall? On a Polish street? ... Stand back.": "Mur? Na polskiej ulicy? ... Odsuńcie się.",
	"Spring's coming. And in the summer we're taking the town back.": "Idzie wiosna. A latem odbijemy miasto.", "Over the bridge, and take back the Rynek": "Przez most, i odbij Rynek",
	"Bridge is ours. Rynek next. Polish friends first, please. It's your town.": "Most jest nasz. Teraz Rynek. Polscy przyjaciele pierwsi, proszę. To wasze miasto.",
	"Every bell in Racibórz is ringing, and nobody's going to stop them.": "Dzwonią wszystkie dzwony Raciborza i nikt ich nie zatrzyma.",
	"Racibórz is free": "Racibórz jest wolny", "2032.  Racibórz is free": "2032.  Racibórz jest wolny",
	"15 August: the long table on the Rynek, and one empty chair": "15 sierpnia: długi stół na Rynku i jedno puste krzesło",
	"%d people came home from the camp.\n%d of their soldiers and machines didn't.\nIt took you %s.\n\n": "Z obozu wróciło do domu %d osób.\n%d ich żołnierzy i maszyn nie.\nZajęło ci to: %s.\n\n",
	"WHAT'S TRUE\nNone of this war has happened. The people at the end are real: Copernicus, Skłodowska-Curie, Łukasiewicz, Funk, Modrzejewski, Rejewski, Chopin, Banach, Pilecki, Sendler, John Paul II, Solidarity, and Eichendorff, born at Łubowice near Racibórz. So are the Polish Americans, the Polish British and 303 Squadron.\n\n":
		"CO JEST PRAWDĄ\nTa wojna się nie wydarzyła. Ludzie z końca są prawdziwi: Kopernik, Skłodowska-Curie, Łukasiewicz, Funk, Modrzejewski, Rejewski, Chopin, Banach, Pilecki, Sendlerowa, Jan Paweł II, Solidarność i Eichendorff, urodzony w Łubowicach koło Raciborza. Prawdziwi są też Polacy w Ameryce i w Wielkiej Brytanii, i Dywizjon 303.\n\n",
	"Stay at the table as long as you like. Esc to leave.": "Zostań przy stole, ile chcesz. Esc, żeby wyjść.",
	# ---- the monster hunt
	"Monster hunt:  the drowned, the strzyga and the noon lady": "Polowanie na potwory:  topielce, strzyga i południca", "the drowned": "topielce", "the strzyga": "strzyga", "the noon lady": "południca",
	"The drowned": "Topielce", "The strzyga": "Strzyga", "The noon lady": "Południca", "The południca": "Południca",
	"A monster hunt: the Oder at night": "Polowanie na potwory: Odra nocą", "The old hospital on ul. Bema": "Stary szpital przy ulicy Bema", "Midday, in the fields": "Południe, w polu",
	"the old woman on the bridge has bread": "staruszka na moście ma chleb", "spikes to scatter (G): hurt and slow them": "kolce do rozsypania (G): ranią i spowalniają",
	"My mother sold bread to the hunters on this bridge. So do I.": "Moja matka sprzedawała chleb myśliwym na tym moście. I ja też.",
	"The monster hunt": "Polowanie na potwory",
	"The old stories of this land are full of things that wait in rivers, in empty houses and in the fields at noon. In wartime, people say, they come out.":
		"Stare opowieści tej ziemi są pełne istot, które czekają w rzekach, w pustych domach i w polu w samo południe. Mówią, że w czasie wojny wychodzą.",
	"Born with two hearts and two souls, the old people say. When she dies, one soul goes, and the other stays and hunts by night. You have to put her down twice.":
		"Rodzi się z dwoma sercami i dwiema duszami, mówią starzy ludzie. Kiedy umiera, jedna dusza odchodzi, a druga zostaje i poluje nocą. Trzeba ją położyć dwa razy.",
	"The noon lady walks the fields at midday in white, with a scythe. She asks the reapers riddles. Answer well and she goes. Answer badly, and she doesn't.":
		"Południca chodzi w południe po polach, w bieli, z kosą. Zadaje żniwiarzom zagadki. Odpowiesz dobrze, to odejdzie. Odpowiesz źle, to nie.",
	"The first hunt": "Pierwsze polowanie",
	"The drowned, the strzyga and the noon lady. The old stories have more: the leszy in the woods, the bies, and a dragon under the Wawel.":
		"Topielce, strzyga i południca. Stare opowieści mają więcej: leszego w lesie, biesa i smoka pod Wawelem.",
	"Hunting, are you? They come up on this side, where the water turns. Don't let them get hold of you: they're cold, and they don't let go.":
		"Polujesz? Wychodzą po tej stronie, gdzie woda zakręca. Nie daj się złapać: są zimni i nie puszczają.",
	"The light's in the window again. Second floor.": "W oknie znowu świeci. Drugie piętro.", "Midday. Not a breath of wind. The rye's gone quiet.": "Południe. Ani podmuchu. Żyto ucichło.",
	"What stands in the field on one leg, wears a golden head, and bows lower the fuller it gets?": "Co stoi w polu na jednej nodze, ma złotą głowę i kłania się tym niżej, im jest pełniejsze?",
	"A scarecrow": "Strach na wróble", "Rye": "Żyto", "A stork": "Bocian",
	"What runs all day and never leaves its bed?": "Co biegnie cały dzień, a nigdy nie wychodzi z łóżka?", "The Oder": "Odra", "A dog on a chain": "Pies na łańcuchu", "A clock": "Zegar",
	"What can you put in a bucket to make it lighter?": "Co można włożyć do wiadra, żeby było lżejsze?", "Feathers": "Pierze", "A hole": "Dziurę", "Water from the Oder": "Wodę z Odry",
	"Hm. A reaper who thinks.": "Hm. Żniwiarz, który myśli.", "So. The river. You've been listening to your grandmother.": "No proszę. Rzeka. Słuchałeś babci.", "A hole. ... Yes.": "Dziurę. ... Tak.",
	"Wrong.": "Źle.", "1  %s     2  %s     3  %s": "1  %s     2  %s     3  %s", "Answer her: 1, 2 or 3": "Odpowiedz jej: 1, 2 albo 3",
	"The drowned are coming up by the bridge: twelve of them": "Topielce wychodzą przy moście: dwunastu", "%d down of 12": "Pokonanych: %d z 12",
	"The drowned are back in the river": "Topielce wróciły do rzeki",
	"That's them. Now, the old hospital on ul. Bema. Something's been lighting candles in there since the war started.": "To oni. Teraz stary szpital na Bema. Coś zapala tam świeczki, odkąd zaczęła się wojna.",
	"Go to the old hospital on ul. Bema": "Idź do starego szpitala przy ulicy Bema", "The candle goes out. Something comes down the stairs, fast.": "Świeca gaśnie. Coś schodzi po schodach, szybko.",
	"The strzyga: put her down twice": "Strzyga: położyć ją dwa razy", "She's getting up. The other soul. Again!": "Wstaje. Druga dusza. Jeszcze raz!",
	"The strzyga is gone": "Strzygi już nie ma", "The window's dark. For good, this time.": "Okno jest ciemne. Tym razem na dobre.",
	"The fields by the allotments, at noon": "Pola przy działkach, w południe", "She's coming. Fight her, or run till the sun moves": "Idzie. Walcz albo uciekaj, aż słońce się przesunie",
	"The sun's moved. ... You may go.": "Słońce się przesunęło. ... Możesz iść.", "You may go. And the rye with you.": "Możesz iść. I żyto z tobą.", "The noon lady is gone": "Południca odeszła",
	"Next in the old stories: the leszy, the bies, and the dragon": "Dalej w starych opowieściach: leszy, bies i smok",
	"%d riddles answered, %d monsters put down.\nIt took you %s.\n\n": "Odpowiedzianych zagadek: %d, pokonanych potworów: %d.\nZajęło ci to: %s.\n\n",
	"WHAT'S TRUE\nUtopce (the drowned), strzygi and the południca are real Polish and Silesian folklore. The strzyga's two souls, and the noon lady's riddles in the fields at midday, are how the old stories tell it. The hunt isn't.\n\n":
		"CO JEST PRAWDĄ\nUtopce, strzygi i południca to prawdziwy polski i śląski folklor. Dwie dusze strzygi i zagadki południcy w polu w południe są takie, jak w starych opowieściach. Polowanie nie.\n\n",
	"Esc to leave.": "Esc, żeby wyjść.",
	"A young town": "Młode miasto",
	"Racibórz has been a town for only twenty-four years: Duke Kazimierz of Opole gave it its charter in 1217, and invited settlers to come and build.":
		"Racibórz jest miastem dopiero od dwudziestu czterech lat: książę opolski Kazimierz nadał mu prawa miejskie w 1217 roku i zaprosił osadników, żeby przyszli i budowali.",
	"Duke Mieszko the Fat": "Książę Mieszko Otyły",
	"The castle belongs to Duke Mieszko, Kazimierz's son, called the Fat. He is young, and he will ride to Legnica in April.":
		"Zamek należy do księcia Mieszka, syna Kazimierza, zwanego Otyłym. Jest młody, a w kwietniu pojedzie pod Legnicę.",
	"The Rynek": "Rynek",
	"The market square, laid out in the 1200s. The column of Our Lady in the middle went up in 1727, when the plague left the town.":
		"Rynek, wytyczony w XIII wieku. Kolumna Maryjna pośrodku stanęła w 1727 roku, kiedy zaraza opuściła miasto.",
	"Bullets barely slow her. The old stories say iron, up close: the axe!": "Kule ledwie ją spowalniają. Stare opowieści mówią: żelazo, z bliska. Siekiera!",
	# ---- team fights
	"Team fight:  the castle against the Rynek": "Walka drużyn:  zamek przeciw Rynkowi", "team fight": "walka drużyn", "Team fight": "Walka drużyn",
	"The castle against the Rynek": "Zamek przeciw Rynkowi", "The Whites": "Biali", "The Reds": "Czerwoni",
	"there's no food in a team fight; you'll get up again": "w walce drużyn nie ma jedzenia; i tak wstaniesz",
	"Put the other team down: first to %d": "Pokonaj drugą drużynę: kto pierwszy do %d", "%s against %s. The bridge is between you.": "%s przeciw %s. Między wami jest most.",
	"%s: %d   ·   %s: %d": "%s: %d   ·   %s: %d", "%s win.": "Wygrywają %s.", "%s win": "Wygrywają %s", "%d to %d": "%d do %d",
	"%s %d  ·  %s %d   ·   %d:%02d": "%s %d  ·  %s %d   ·   %d:%02d", "%s %d, %s %d.\n\n": "%s %d, %s %d.\n\n", "+45 food, +35 health": "+45 sytości, +35 zdrowia",
	# ---- 1648, the Wild Fields
	"Phase 2:  1648.  The Wild Fields": "Etap 2:  1648.  Dzikie Pola",
	"the wagon fort": "tabor",
	"Corpus Christi": "Boże Ciało",
	"The wagon fort": "Tabor",
	"East of Racibórz, June 1648": "Na wschód od Raciborza, czerwiec 1648",
	"Brzezie, the Thursday after Trinity": "Brzezie, czwartek po Trójcy Świętej",
	"The hill above Brzezie, noon": "Wzgórze nad Brzeziem, południe",
	"the sutler by the bridge sells bread": "markietanka przy moście sprzedaje chleb",
	"Bartosz, the hajduks' sergeant": "Bartosz, sierżant hajduków",
	"Colonel Ostap Hrycenko": "Pułkownik Ostap Hrycenko",
	"Jan the carter": "Jan, woźnica",
	"Father Melchior": "Ksiądz Melchior",
	"Old Kuba, the headman": "Stary Kuba, sołtys",
	"Zośka the sutler, by the bridge": "Zośka markietanka, przy moście",
	"Mrs Agata's inn, Brzezie": "Karczma pani Agaty, Brzezie",
	"The quartermaster's wagon": "Wóz kwatermistrza",
	"Muskets from Gdańsk, bows like the Tatars' own, and sausage. Pay what it says.": "Muszkiety z Gdańska, łuki jak tatarskie i kiełbasa. Płać, ile napisane.",
	"Pierogi first. Nobody fights well on an empty stomach, not even Cossacks.": "Najpierw pierogi. Nikt nie bije się dobrze na pusty żołądek, nawet Kozacy.",
	"Powder's dry, stakes are sharp. Take what you can carry.": "Proch suchy, pale ostre. Bierz, ile uniesiesz.",
	"Nadziak": "Nadziak",
	"the war hammer: through armour": "młot bojowy: przebija zbroję",
	"Polish horn bow": "Polski łuk refleksyjny",
	"far, quick and quiet": "daleko, szybko i cicho",
	"Wheel-lock pistol": "Pistolet kołowy",
	"one heavy shot, then a long wait": "jeden ciężki strzał, potem długie czekanie",
	"Musket": "Muszkiet",
	"the farthest and hardest; very slow": "najdalej i najmocniej; bardzo wolno",
	"Szyszak": "Szyszak",
	"the Polish lobster-tail helmet: 14% less harm": "polski hełm z ogonem: o 14% mniej obrażeń",
	"Breastplate": "Napierśnik",
	"Rye bread": "Chleb żytni",
	"Pierogi with cabbage and mushrooms": "Pierogi z kapustą i grzybami",
	"+45 food, +40 health": "+45 sytości, +40 zdrowia",
	"Kiełbasa": "Kiełbasa",
	"smoked sausage: +35 food, +30 health": "wędzona: +35 sytości, +30 zdrowia",
	"Racibórz beer": "Piwo raciborskie",
	"Mead": "Miód pitny",
	"honey wine: +12 food, +25 health": "wino z miodu: +12 sytości, +25 zdrowia",
	"The Polish war hammer: a hammer on one side, a spike on the other. It goes through a breastplate.": "Polski młot bojowy: z jednej strony obuch, z drugiej dziób. Przebija napierśnik.",
	"Short, of horn, wood and sinew, like the Tatars' own. Quicker than any musket, and quiet.": "Krótki, z rogu, drewna i ścięgien, jak tatarski. Szybszy od każdego muszkietu, i cichy.",
	"Wound up with a key; a steel wheel spins on a stone and lights the powder. One shot, then a long wait.": "Nakręcany kluczem: stalowe kółko trze o kamień i zapala proch. Jeden strzał, potem długie czekanie.",
	"Heavy and slow, and it goes through anything. Aim low, fire, and wait for the smoke to clear.": "Ciężki i powolny, a przebije wszystko. Celuj nisko, strzelaj i czekaj, aż dym opadnie.",
	"Racibórz, June 1648": "Racibórz, czerwiec 1648",
	"Far to the east the Cossacks of Bohdan Khmelnytsky have risen, and with the Tatars of Crimea beside them they have beaten the Polish armies at Żółte Wody and Korsuń.": "Daleko na wschodzie powstali Kozacy Bohdana Chmielnickiego i razem z Tatarami krymskimi rozbili wojska polskie pod Żółtymi Wodami i pod Korsuniem.",
	"A Polish town, for a while": "Polskie miasto, na jakiś czas",
	"Since 1645 the duchy of Racibórz has been pledged to the Polish kings of the Vasa family. This summer, bands of riders are crossing the open country east of the town.": "Od 1645 roku księstwo raciborskie jest w zastawie u polskich królów z rodu Wazów. Tego lata przez otwarte pola na wschód od miasta ciągną oddziały jeźdźców.",
	"Brzezie, Corpus Christi": "Brzezie, Boże Ciało",
	"The village has carried the Blessed Sacrament to altars in the open air every Corpus Christi for as long as anybody remembers. It isn't stopping for an army on the hill.": "Od niepamiętnych czasów wieś w każde Boże Ciało niesie Najświętszy Sakrament do ołtarzy pod gołym niebem. Nie przestanie dlatego, że na wzgórzu stoi wojsko.",
	"The hill above Brzezie": "Wzgórze nad Brzeziem",
	"From the top you can see to the Oder. The farmers have chained every wagon in the village into a ring: a tabor, the Cossacks' own trick.": "Ze szczytu widać aż po Odrę. Chłopi spięli łańcuchami w krąg każdy wóz ze wsi: tabor, kozacki sposób.",
	"St John's Night": "Noc Świętojańska",
	"The shortest night. On the old river the girls float wreaths of flowers with a candle in each. Far off on the other bank, other candles are floating too.": "Najkrótsza noc. Na starej rzece dziewczęta puszczają wianki z kwiatów, w każdym świeca. Daleko, przy drugim brzegu, płyną też inne świece.",
	"Racibórz, June 1648. You'll want more than that sabre out there. Zośka's wagon has muskets, if you can pay.": "Racibórz, czerwiec 1648. Tam przyda ci się coś więcej niż ta szabla. Zośka ma na wozie muszkiety, jeśli cię stać.",
	"A horn! The lookout has seen you, and he's calling the others.": "Róg! Czatownik cię wypatrzył i wzywa resztę.",
	"A lookout is watching you: %d%%": "Czatownik cię obserwuje: %d%%",
	"Buy what you need at the sutler's wagon": "Kup, co trzeba, u markietanki",
	"Two carts went over to Obora at dawn for milk, and nobody's come back. Tatars, the shepherds say. They sit their horses on the high ground and watch; if one sees you for long, he blows his horn.": "Dwa wozy pojechały o świcie do Obory po mleko i nikt nie wrócił. Tatarzy, mówią pastuchy. Siedzą na koniach na wzgórkach i patrzą; jak któryś długo cię widzi, dmie w róg.",
	"Cross the bridge and find the carts at Obora": "Przejdź przez most i znajdź wozy w Oborze",
	"Here! They've tied us to the wheels!": "Tutaj! Przywiązali nas do kół!",
	"Free the carters": "Uwolnij woźniców",
	"They took the horses and the milk and went for their friends. Forty of them, at least. Over the bridge, quick!": "Zabrali konie i mleko i pojechali po swoich. Ze czterdziestu co najmniej. Przez most, szybko!",
	"Get the carters back over the bridge": "Przeprowadź woźniców z powrotem przez most",
	"Riders, behind you! Keep them off the carters!": "Jeźdźcy, za wami! Nie dajcie im dopaść woźniców!",
	"%d carters home": "Woźniców w domu: %d",
	"That was their scouts, no more. In Brzezie they're getting ready for Corpus Christi as if nothing were happening. Get some food and go up there.": "To byli tylko ich zwiadowcy. W Brzeziu szykują się do Bożego Ciała, jakby nic się nie działo. Zjedz coś i idź tam.",
	"Eat something, and get your breath back": "Zjedz coś i złap oddech",
	"Walk with the procession to the altars. Don't be the first to fire": "Idź z procesją do ołtarzy. Nie strzelaj pierwszy",
	"We have carried the Sacrament to these altars every Corpus Christi since before the Swedes, and we're carrying it today. Whoever wants a fight can wait for the last hymn.": "Nosimy Najświętszy Sakrament do tych ołtarzy w każde Boże Ciało, odkąd pamiętają starzy, i dziś też poniesiemy. Kto chce się bić, niech poczeka do ostatniej pieśni.",
	"Who fired? ... Then it's started. Everybody into the churchyard!": "Kto strzelił? ... No to się zaczęło. Wszyscy pod kościół!",
	"Amen. ... And there they come. Everybody into the churchyard!": "Amen. ... I idą. Wszyscy pod kościół!",
	"Tatars, from the north road! They shoot from the saddle: get behind a wall!": "Tatarzy, od północnej drogi! Strzelają z siodła: za mur!",
	"And from the south, through the gardens. Muskets: when one fires, run at him before he loads again!": "I od południa, przez ogrody. Muszkiety: jak który wypali, biegnij na niego, zanim nabije!",
	"Brzezie held": "Brzezie się obroniło",
	"Brzezie's with the town, then. We've got wagons, and chains, and a hill they'll have to climb. Up you go: we'll bring the rest.": "To Brzezie jest z miastem. Mamy wozy, łańcuchy i wzgórze, na które będą musieli wleźć. Idźcie na górę, resztę przywieziemy.",
	"Eat something. The farmers are taking their wagons up the hill": "Zjedz coś. Chłopi wiozą wozy na wzgórze",
	"Tantum ergo Sacramentum ... The last hymn. Go in peace.": "Przed tak wielkim Sakramentem ... Ostatnia pieśń. Idźcie w pokoju.",
	"The last hymn is ending": "Kończy się ostatnia pieśń",
	"The first altar. Bless this village, its fields and its people.": "Pierwszy ołtarz. Pobłogosław tę wieś, jej pola i jej ludzi.",
	"The second altar. Bless the rye, the barley, and the hands that cut them.": "Drugi ołtarz. Pobłogosław żyto, jęczmień i ręce, które je żną.",
	"The third altar. Bless the town over the river, and the King, and keep the war from our door.": "Trzeci ołtarz. Pobłogosław miasto za rzeką i Króla, i trzymaj wojnę z dala od naszych drzwi.",
	"Birch boughs on every altar, as every year. Afterwards everybody takes a twig home for luck. The Cossacks on the hill haven't moved. They're watching the procession, not us.": "Brzozowe gałązki przy każdym ołtarzu, jak co roku. Potem każdy zabierze gałązkę do domu na szczęście. Kozacy na wzgórzu ani drgną. Patrzą na procesję, nie na nas.",
	"Defend the church": "Broń kościoła",
	"Every wagon in Brzezie, and a hundred of them coming. Stakes and caltrops in the gaps, and keep your head below the boards.": "Każdy wóz z Brzezia, a ich idzie setka. Pale i żelazny czosnek w przejścia, a głowa poniżej desek.",
	"Get ready. Caltrops and stakes in the two ways in (G); buy at the quartermaster's wagon": "Przygotuj się. Żelazny czosnek i pale w oba wejścia (G); kupisz u kwatermistrza",
	"From the east! Hold the gap, and let them come to you!": "Od wschodu! Trzymać przejście i niech sami podejdą!",
	"Hold the wagon fort": "Utrzymaj tabor",
	"Tatars! They ride round and round and shoot over the boards. Heads down, and shoot the horses' riders when they turn!": "Tatarzy! Krążą dookoła i strzelają ponad deskami. Głowy w dół, a strzelajcie do jeźdźców, kiedy zawracają!",
	"They're up on the old mound: from there their muskets see right into the ring. Somebody take that mound off them!": "Weszli na stary kopiec: stamtąd ich muszkiety widzą cały krąg. Niech ktoś ich z tego kopca zrzuci!",
	"Take the mound": "Zdobądź kopiec",
	"%d on the mound": "Na kopcu: %d",
	"The mound is ours": "Kopiec jest nasz",
	"That's the colonel himself, with the white feather. Everything they've got. And here's Kuba with two more muskets. Hold!": "To sam pułkownik, ten z białym piórem. Rzucają wszystko, co mają. A tu Kuba z dwoma muszkietami więcej. Trzymać się!",
	"Hold the ring": "Utrzymaj krąg",
	"The colonel's down. ... They're carrying him off. That's the end of it.": "Pułkownik padł. ... Wynoszą go. To koniec.",
	"He'd thrown his sabre down. ... They'll remember that, on both sides.": "On już rzucił szablę. ... Zapamiętają to, po obu stronach.",
	"No? ... As you like. We'll take our own wounded, then.": "Nie? ... Jak chcecie. Sami zabierzemy swoich rannych.",
	"Enough! ... Enough. I have eleven wounded in that hollow and I want them back, and you can have your farmer's boy. Will you shake on it?": "Dość! ... Dość. Mam jedenastu rannych w tamtym jarze i chcę ich z powrotem, a wy dostaniecie swojego chłopaka. Podamy sobie ręce?",
	"Go out to the colonel at the east gap. F to shake his hand": "Wyjdź do pułkownika przy wschodnim przejściu. F, by podać mu rękę",
	"F   Shake the colonel's hand": "F   Podaj rękę pułkownikowi",
	"... You fight like us, and you pray like my mother. Your farmer's boy is in the hollow; he's had water. We'll be gone by morning.": "... Bijecie się jak my, a modlicie jak moja matka. Wasz chłopak jest w jarze, dostał wody. Do rana nas nie będzie.",
	"You shook hands": "Podaliście sobie ręce",
	"The fields are ours": "Pola są nasze",
	"1648.  The fields are ours": "1648.  Pola są nasze",
	"St John's Night: bonfires, and wreaths on the water": "Noc Świętojańska: ogniska i wianki na wodzie",
	"You shook the colonel's hand. They fought fair and so did you, and both sides will remember it.\n": "Podałeś rękę pułkownikowi. Walczyli uczciwie i ty też, i obie strony to zapamiętają.\n",
	"The colonel didn't leave the hill. Nobody shook anybody's hand.\n": "Pułkownik nie zszedł ze wzgórza. Nikt nikomu nie podał ręki.\n",
	"Somebody on your side fired first in Brzezie. The Cossacks noticed.\n": "Ktoś z twoich strzelił w Brzeziu pierwszy. Kozacy to zauważyli.\n",
	"You brought the carters home, kept Corpus Christi in Brzezie and held the wagon fort from noon to dusk: %d Cossacks and Tatars didn't.\nIt took you %s.\n\n": "Sprowadziłeś woźniców do domu, ocaliłeś Boże Ciało w Brzeziu i utrzymałeś tabor od południa do zmierzchu. Kozaków i Tatarów, którzy polegli: %d.\nZajęło ci to %s.\n\n",
	"WHAT'S TRUE\nIn 1648 the Cossacks of Bohdan Khmelnytsky rose against the Commonwealth, with the Crimean Tatars beside them, and beat the Polish armies at Żółte Wody and Korsuń. The wagon fort, the tabor, was their trick, and the Poles learned it. From 1645 to 1666 the duchy of Racibórz was pledged to the Polish kings of the Vasa family. Brzezie's church of Sts Matthew and Matthias was built in 1904-1906. Corpus Christi processions still go to four altars hung with birch boughs, and on St John's Night wreaths with candles are still floated on the water. The Cossacks never reached Racibórz: that part is the game.\n\n": "CO JEST PRAWDĄ\nW 1648 roku Kozacy Bohdana Chmielnickiego powstali przeciw Rzeczypospolitej, z Tatarami krymskimi u boku, i rozbili wojska polskie pod Żółtymi Wodami i pod Korsuniem. Tabor, obóz z wozów, był ich sposobem i Polacy się go od nich nauczyli. W latach 1645-1666 księstwo raciborskie było w zastawie u polskich królów z rodu Wazów. Kościół św. Mateusza i Macieja w Brzeziu zbudowano w latach 1904-1906. Procesje Bożego Ciała wciąż chodzą do czterech ołtarzy przystrojonych brzozowymi gałązkami, a w Noc Świętojańską wciąż puszcza się na wodę wianki ze świecami. Kozacy nigdy nie doszli do Raciborza: to już jest gra.\n\n",
	# ---- the eastern map
	"The long bridge over the Ulga canal": "Długi most na Kanale Ulgi", "Obora": "Obora", "The canal allotments": "Działki nad kanałem",
	"The flooded gravel pits": "Zalane żwirownie", "Brzezie, Sts Matthew and Matthias": "Brzezie, kościół św. Mateusza i Macieja", "The Widok hill": "Wzgórze Widok",
	"The Ulga canal, south": "Kanał Ulgi, na południu",
	"East of town": "Na wschód od miasta", "Obora, Brzezie, the Widok hill": "Obora, Brzezie, wzgórze Widok",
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
