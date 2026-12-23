# UCSN-Wallet – ötlet- és követelményjegyzék

[Wallet-sprintek](05_SPRINTEK.md) · [Wallet-kérdések](06_KERDESEK.md) · [Coin ↔ Wallet](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/hu/10_WALLET_KAPCSOLAT.md) · [Coin-sprintek](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md) · [Coin-kérdések](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md) · [Változáskövetés](03_FEJLESZTESI_REND.md#sync)

**2026. december 15.** A két külön értékelésnél a [W03.5](#w03-5) és [W03.7](#w03-7), a Fogadás menünél a [W04.3](#w04-3), a tárcaalapnál a [W08.2](#w08-2) az irányadó. A [W06.1](#w06-1) kizárja a külön hálózati segélykatalógust; a cím alapú névjegy és a normál utalás elegendő. A [W03.9](#w03-9) szerint a névjegy csak az Infó lekérés gomb megnyomásakor, közvetlen címzetti kérésre jelenik meg. A [W03.10](#w03-10) kizárja a közösségi index tulajdonosi átírását, a profilváltozás gráfbeli tranzakciós üzenetét pedig vizsgálandó javaslatként rögzíti. A [W03.11](#w03-11) elfogadja a tényleges nyilvános profil gráfbeli közzétételét a közzétevő adatköltségére és az offline címzett profiljának lekérdezhetőségét. A [W03.12](#w03-12) genezishez kötött, fenntartott logikai rendszerüzenet-címet határoz meg tervezési elvként. A korábbi alternatívák előzményként olvashatók. A [W04.4](#w04-4) a díj megjelenítését és mérését határozza meg. Az [ECO-R004](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/hu/2026-12-05_kozos_jutalek.md) és a [pótdíj képlete](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q39) nyitott.

2026-12-14 · frissítve: 2026-12-15 · W-IDEAS-001 · élő tervezési jegyzék, nem protokollspecifikáció.

Jelölések: ALAP = az UCSN-Coin elfogadott elve; ÖTLET = megvizsgálandó javaslat; NYITOTT = még nincs végleges döntés; ELVETETT = nem tervezendő újra; HALASZTVA = későbbi kutatás.

<a id="w01"></a>
## W01 – Önállóság és tulajdon
- ALAP: kizárólagos tulajdonosi rendelkezés; külső fél nem költhet a tulajdonos helyett.
- ALAP: tulajdonos által kezdeményezett automatizálás megengedett; nincs általános okosszerződésre utaltság.
- ELVETETT: tárcakapacitás-plafon, minimális egyenlegkövetelmény, tartási díj és inaktivitás miatti vagyonelvonás (G01/M05).
- ÖTLET (2026-12-14): egyetlen egységes tárcatechnológia; elkülönített, visszavonható helyi beállítások és szerepkörök. Az egységes tárca elvét a W03.1 döntés megerősítette.

<a id="w02"></a>
## W02 – Tárcaazonosítás és kulcskezelés
**2026-12-22 · Követelmény az új tárcákhoz.** A személyes adatok megadása kötelező az érvényes UCSN-azonosító kiadásához. Az első regisztrációkor a felhasználó maga választja ki, melyik támogatott szolgáltató melyik fiókját kapcsolja hozzá gyorsbelépéshez.

- A név, születési dátum és lakcím hiányában az aktiválás megáll. A kitöltött űrlap önmagában még nem igazolja az adatokat.
- A regisztrációs szolgáltatásnak ugyanazt az igazolt személyt szolgáltatótól függetlenül fel kell ismernie. Egy személyhez egyszerre egy aktív gazdasági jogosultság adható ki, egyidejű kérelmek esetén is.
- Új készüléken vagy új tárcával a korábban kapcsolt szolgáltató ugyanazon fiókjával lehet visszatérni a meglévő regisztrációhoz. Egy másik fiók vagy azonos e-mail-cím önmagában nem alap új jogosultságra vagy átkötésre.
- A gyorsbelépés a regisztrációhoz ad hozzáférést. Az utalás jóváhagyása továbbra is a tárcakulccsal történik. Személyes adatok és állandó személyazonosító nem kerülhetnek a fizetési QR-ba vagy a nyilvános főkönyvbe.
- A prototípus jelenlegi helyi tárcalétrehozása még nem valósítja meg az aktiválást. Nyitott a hitelesítő kiválasztása, az elveszett gyorsbelépési fiók helyreállítása és a korábban létrehozott tárcák átvezetése.
- NYITOTT: konszenzusszinten igazolható tárcalétrehozás, tárcaazonosító és címek kapcsolata, több cím, helyreállítás, címadatvédelem, aláírási séma.
- ÖTLET: HD kulcskezelés, titkosított helyi tárolás, biztonsági mentés, helyi biometrikus vagy PIN-védelem, QR-címzés, címjegyzék; szabványok és kompatibilitás vizsgálandó.

<a id="w02-1"></a>
### W02.1 – Tárca inaktiválása és önkéntes kilépés
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ26](06_KERDESEK.md#wq26)

**Az inaktiválás önkéntes kilépés a rendszerből. A tulajdonos lemond a közösségi részvételhez kapcsolódó összes jogosultságáról, beleértve a gazdasági jogosultságokat is. A tárca kiürítése választható, pozitív egyenleggel is ki lehet lépni.**

- A tulajdonos maga kezdeményezi a kilépést. A nulla egyenleg önmagában nem jelent kilépést. A bent hagyott összeg a tulajdonos rendelkezése alatt marad.
- **A tárca alapfunkciói megmaradnak.** A tulajdonos a privát kulccsal továbbra is aláírhat utalást és felhasználhatja az egyenlegét. A tárcacím továbbra is fogadhat utalásokat. A megfelelő helyreállító adatokkal a tárca másik eszközön is visszaállítható.
- A kilépéssel megszűnik többek között a visszaosztásra és a közösségi részvételre való jogosultság, beleértve az adathitelesítési és a bizalmi szavazást. A [jogosultsági nézet](#w05-2) a megszűnés okaként az önkéntes kilépést mutassa.
- A [nyilvános profil visszavonása](#w03-24), a helyi zárolás és az [M05 szerinti gazdasági inaktivitás](#w03-14) külön esemény. Ezek egyike sem helyettesíti a tulajdonos kilépési döntését.
- A [már visszavonhatatlanul elindított fizetések](#w04-6) teljesítési kötelezettsége fennmarad. A foglalt összeget és az elkölthető egyenleget külön kell megjeleníteni.

**Közösségi részvétel.** A gazdasági jogosultságokat és a járandóságokat az UCSN-Coin gazdasági motorja határozza meg. A tárca a hálózat által igazolt eredményt jeleníti meg. A tulajdonos részvételi szándékát a tárca továbbítja. Visszalépéskor is a motor szabályai érvényesek, beleértve a korábban megszerzett, még ki nem fizetett járandóságok kezelését. A tárca nem ír elő saját várakozási időt, és nem számolja újra a jogosultságokat. Az állapotváltás hálózati visszaigazolását a [WQ26](06_KERDESEK.md#wq26) követi.

**2026-12-17 · Elfogadva.** A véglegesített önkéntes kilépés megállítja az új adathitelesítési és bizalmi szavazatok leadását és módosítását. A korábbi voksok továbbra is az adott névjegyverzió és tevékenység szabályai szerint számítanak. A szavazat külön visszavonható. A saját utalás a kilépést nem szünteti meg. Új szavazathoz hálózatilag visszaigazolt visszalépés és a szavazattípus rendes jogosultsága szükséges.

**2026-12-17 · Elfogadva.** A véglegesített önkéntes kilépést követően az ebből a tárcából indított utalás közösségi hozzájárulási jutaléka 0%. Az üzemeltetési díjat továbbra is a küldő fizeti. A címzett a teljes neki szánt összeget kapja. A címzett részvételi állapota a küldő díját nem befolyásolja. Végleges visszalépéstől az új utalásokra ismét az aktív küldőre vonatkozó szabály érvényes. A már visszavonhatatlanul elindított fizetés az eredeti jóváhagyott feltételekkel teljesül.

<a id="w03"></a>
## W03 – Tárcastátuszok
- ALAP: azonos alapvető gazdasági jogok minden szereplőnek; a státusz nem kiváltság.
- A nyilvános névjegy négy választható státuszát a [W03.16](#w03-16) rögzíti.
- ÖTLET: az adományozás megjeleníthető tevékenységként, külön gazdasági jogosultság nélkül.
- NYITOTT: a státusz beállításának, váltásának és visszavonásának részletei, hitelesítési bizonyíték, nyilvános és helyi adatok határa.
- ALAP: önkéntes állami részvétel, kötelező GDP-arányos hozzájárulás nélkül (G15).

<a id="w03-1"></a>
### W03.1 – Egységes tárca, nyilvános státusz és közösségi hitelesítés
2026-12-15 · ACCEPTED (tárcatervezési irány, nem végleges protokollszabály) · Forrás: projektgazdai döntés a tárca ötletgyűjtése során.

- Minden résztvevő ugyanazt az egységes tárcát használhatja; nem készül külön tárcatípus a magánszemélyek, vállalatok, szervezetek, államok vagy egyéb szereplők számára.
- A tulajdonos választott státusza kívülről megtekinthető, a tárcához kapcsolt nyilvános adatokkal együtt.
- A névjegyen a cég- és szervezeti dokumentumok az első kiadásban hivatkozásként érhetők el ([W03.23](#w03-23)). A kötelező forrás szabályát a [W03.18](#w03-18) rögzíti.
- A közösségi hitelesítés ténye külön, kívülről látható jelzéssel jelenik meg. A választott státusz önmagában nem azonos a közösségi hitelesítéssel. A Magánszemély státusz kivétel ([W03.17](#w03-17)).
- A státuszlistát a [W03.16](#w03-16) rögzíti. Az új tárca regisztrációját a [W02](#w02) szabályozza. A státusz önmagában nem ad gazdasági jogosultságot.
- NYITOTT: az adatmezők és a hivatkozások tárolási formátuma, közzétételi és módosítási szabályai, a közösségi hitelesítés folyamata, bizonyítéka és visszavonhatósága.
- ÖTLET: a nyilvános tárcaprofil elkülönítése a privát kulcsoktól, helyi adatoktól és a hálózati pénzügyi jogosultságoktól; a hitelesítés állapotainak megkülönböztetése (pl. önbevallott, közösségileg hitelesített).

<a id="w03-2"></a>
### W03.2 – Fogadói névjegykártya és közösségi bizalmi állapot
2026-12-15 · PROPOSED → ACCEPTED (projektgazdai jóváhagyás, 2026-12-15; tárcatervezési irány, nem végleges protokollszabály) · Forrás: projektgazdai ötlet a cím megadásakor megjelenő fogadói névjegyről és közösségi bizalomról.

- A küldő a fogadó címének beírása (vagy beillesztése) után, még a tranzakció jóváhagyása előtt az Infó lekérés gombbal kérhesse be a címhez tartozó nyilvános tárcaprofilt, névjegykártya formájában (W03.9).
- A névjegy mutassa a fogadó választott státuszát, közzétett azonosító adatait, nyilvános dokumentumaira és forrásaira mutató hivatkozásait, valamint a közösségi hitelesítés állapotát.
- A küldő megnyithassa a linkelt forrásokat és a közzétett információkat saját maga ellenőrizhesse; a forrás megjelenítése nem jelent önmagában hitelesítést.
- A hitelesítési jelzés mutathassa, hány különböző közösségi résztvevő hitelesítette a profilt; látható legyen az is, ha a közösség megvonta a bizalmát. A közösségi bizalmi állapot nem a tulajdonos saját kijelentése.
- ÖTLET: a névjegyen különbözzön az aktív hitelesítés, a még nem hitelesített állapot, a megvont közösségi bizalom és a nem elérhető/frissíthető állapot; a bizalom megvonása önmagában nem korlátozza a tulajdonosi rendelkezést. A profil nélküli cím továbbra is használható.
- NYITOTT: cím–profil feloldás és bizonyítható összerendelés, adatok aktualitása, a hitelesítők jogosultsága és egyedisége, az aktív és visszavont hitelesítések számlálása, a közösségi bizalom megszerzésének és megvonásának feltételei, valamint a hiteles állapot hálózati lekérdezése. A bizalmi jelzés nem fizetési garancia.

<a id="w03-3"></a>
### W03.3 – Közösségi hitelesítés szavazati többlettel
> Pontosítva a W03.5 döntésben: a közzétett adatok hitelesítése és a megbízhatóság értékelése különválik. A történeti szöveg megmarad.

2026-12-15 · ACCEPTED (tárcatervezési irány, nem végleges protokollszabály) · Forrás: projektgazdai jóváhagyás a W03.2 elképzeléshez és a szavazati többlet elvéhez.

- Az adathitelesítésnél az érvényes szavazatok többsége számít. A bizalmi index külön százalékos értékelés ([W03.7](#w03-7), [W03.26](#w03-26)).
- ÖTLET (a többségi elv legegyszerűbb értelmezése): a támogató és az ellenző érvényes szavazatok összevetése. Támogatói többlet a hitelesítés felé, ellenzői többlet a bizalom megvonása felé mutat. Szavazatok hiányában nincs igazolt többség; egyenlő állásnál nincs szavazati többlet.
- ÖTLET: a W03.2 névjegy mutassa a támogató és az ellenző szavazatok számát, a kialakult közösségi állapotot és opcionálisan a támogató szavazatok arányát.
- A [W03.26](#w03-26) pontosítja az eredeti többségi elvet. Már egyetlen érvényes szavazat is számít. Az időbeli érvényesség és a korábban még nem hitelesített profil ellenzői többségének megjelenítése nyitott.
- A hitelesítési állapot tájékoztatás; a W03.1–W03.2 szerinti egységes tárca és tulajdonosi rendelkezés elve változatlan.

<a id="w03-4"></a>
### W03.4 – Közösségi bizalmi index
> Részben SUPERSEDED a W03.5 döntés szerint: a hitelesítési jelzés kiváltása elvetve; az önálló bizalmi index és a nyitott képletjavaslat megmarad. A történeti szöveg megmarad.

2026-12-15 · PROPOSED (alternatív tárcatervezési irány) · Forrás: projektgazdai felvetés, hogy a közösségi hitelesítési besorolás helyett elegendő lehet egy bizalmi index.

- A W03.2 fogadói névjegyen a közösség véleményét egy folyamatosan változó, számszerű bizalmi index fejezhetné ki az igen/nem jellegű hitelesítési és bizalommegvonási címkék helyett. A tulajdonos választott státusza és nyilvános forrásai változatlanul megjelennek.
- ÖTLET (egyszerű, súlyozatlan mutató): ha P az érvényes támogató és N az érvényes ellenző szavazatok száma, akkor I = 100 × P / (P + N), amennyiben P + N > 0. Az 50-es érték egyenlő támogatást és ellenzést jelez; szavazatok nélkül nincs értékelés, nem nulla a bizalmi index.
- ÖTLET: az index mellett megjeleníthető a szavazatok összesített száma, részletezésben pedig P és N. A megjelenítés különböztesse meg a szavazatok hiányát a lekérdezhetetlen vagy elavult állapottól. A mutató a szavazók véleménye, nem önálló személyazonossági igazolás vagy fizetési garancia.
- NYITOTT: az index végleges képlete, skálája, szavazatok súlya és időbeli kezelése, valamint hogy a W03.1–W03.3 hitelesítési jelzése teljesen megszűnjön-e vagy külön bizonyítékként megmaradjon. A W03.3 többségi elv és a W03.4 index viszonyáról még nincs végleges döntés.
- A bizalmi index tájékoztatási célú; nem ad külön gazdasági jogosultságot és nem korlátozza a tulajdonosi rendelkezést.

<a id="w03-5"></a>
### W03.5 – Adathitelesítés és bizalmi index különválasztása
2026-12-15 · ACCEPTED (tárcatervezési irány, nem végleges protokollszabály) · Forrás: projektgazdai pontosítás a két fogalom eltérő jelentéséről.

- **Közösségi adathitelesítés:** a közzétett profiladatok ellenőrzését és az ellenőrizhető forrásokkal való egyezését igazolja. A hitelesítési jelzés az adatokra vonatkozik, nem a szervezet megbízhatóságára.
- **Közösségi bizalmi index:** a szervezet megbízhatóságának közösségi megítélését mutatja. Nem az adatok egyezésének bizonyítéka és nem fizetési garancia.
- A W03.2 fogadói névjegyen a két információ egymástól elkülönítve jelenik meg, a választott státusz és a megnyitható nyilvános források mellett. Hitelesített adatokhoz egyaránt tartozhat magas vagy alacsony bizalmi index, illetve még nem értékelt állapot.
- A W03.3 szavazati többlet elve az adathitelesítési döntésre vonatkozó elfogadott tervezési irányként marad meg; az index számítása ettől elkülönül. Az összesítést a [W03.7](#w03-7) és a [W03.26](#w03-26) részletezi.
- ÖTLET: az adathitelesítők számát és a bizalmi értékelések számát külön jelenítse meg a névjegy; a közzétett adatok módosítása esetén az érintett adatok korábbi hitelesítésének érvényességét újra lehessen vizsgálni.
- NYITOTT: az ellenőrizhető források és egyezés kritériumai, a hitelesítés hatóköre és aktualitása, a tárcacímhez való bizonyítható összerendelés, a hitelesítési és bizalmi szavazatok jogosultsági/felülvizsgálati feltételei, illetve a bizalmi index képlete és skálája.
- Az egységes tárca és a tulajdonosi rendelkezés elve érvényes. Az új tárcák regisztrációját a [W02](#w02) szabályozza. A W03.4 hitelesítési jelzés kiváltására vonatkozó alternatívája e döntéssel SUPERSEDED; a számszerű bizalmi index ötlete megmarad.

<a id="w03-6"></a>
### W03.6 – Fogadói névjegy egyszerű megjelenítése
2026-12-15 · ACCEPTED (felületi tervezési irány, nem kész alkalmazásfelület) · Forrás: projektgazdai jóváhagyás a W03.5 szemléltető névjegyre.

- A névjegy felül a közzétett nevet és a választott státuszt mutatja, ha rendelkezésre állnak. Az adathitelesítési jelzés és a szavazatszám csak a hitelesíthető névjegyeken jelenik meg ([W03.17](#w03-17)).
- Ettől elkülönítve jelenik meg a közösségi bizalmi index számszerűen és egyszerű vizuális sávval, valamint a bizalmi értékelések száma.
- A nyilvános források és dokumentumok a névjegy hivatkozásairól nyithatók meg.
- A mintában szereplő név és számok (Minta Kft., 24 hitelesítő, 91,4/100, 140 értékelés) illusztrációk; nem valós adatok, követelmények vagy végleges indexskála. Az adatszerkezet, megjelenési részletek, indexképlet és állapotok kezelésének szabályai nyitottak.

<a id="w03-7"></a>
### W03.7 – Egyszerű, százalékos szavazati arányok
2026-12-15 · ACCEPTED (tárcatervezési számítási elv, nem végleges protokollszabály) · Forrás: projektgazdai döntés az egyszerű, százalékos szavazatösszesítésről.

- Az adathitelesítési és bizalmi szavazatokat két külön értékelési folyamatban, egyszerű darabszám alapján, külön-külön összesítjük; nincs külön szavazati súlyozás a százalékos mutatóban.
- Minden válaszlehetőség aránya: 100 × az adott válaszra leadott érvényes szavazatok száma / az adott értékelés összes érvényes szavazatának száma. Nulla szavazat esetén nincs értékelés, nem 0%.
- Az adathitelesítésnél az adatok egyezését megerősítő és elutasító szavazatok aránya és száma jelenik meg; a W03.3 többségi elv alapján állapítható meg a hitelesítési állapot a [W03.26](#w03-26) szerint.
- A bizalmi index a megbízhatóságot támogató szavazatok százalékos aránya. A W03.4 egyszerű képlete e tekintetben elfogadott. A névjegy mutatja az összes szavazat számát is; részletezésben látható, hányan melyik válaszra szavaztak.
- Példa (illusztráció): adathitelesítésnél 24/25 = 96% egyezést megerősítő; bizalmi értékelésnél 128/140 = 91,43% megbízhatónak ítélő. A két százalék nem vonható össze.
- NYITOTT: a W03.13 szerinti jogosultság igazolása, az érvényesség időtartama, a visszavonás hálózati igazolása, az adathitelesítés pontos állapotváltása és a hálózati megvalósítás. Az egyszerű százalékos összesítéshez nem tervezünk összetett pontozást.

<a id="w03-8"></a>
### W03.8 – Vélemény gomb a fogadói névjegyen
2026-12-15 · ACCEPTED (felületi tervezési irány, nem kész alkalmazásfunkció) · Forrás: projektgazdai döntés a feladó névjegyről indítható hitelesítéséről és szavazásáról.

- A Vállalkozó/vállalat, Segélyszervezet és Állam státuszú címzett névjegyén a „Vélemény” gomb alatt a feladó külön szavazhat az adatok egyezéséről és a címzett megbízhatóságáról. Magánszemély névjegyén nincs „Vélemény” gomb ([W03.17](#w03-17)).
- A W03.5–W03.7 elvek szerint az adathitelesítés és a bizalmi értékelés külön döntés és külön szavazat; egyik sem jelenti automatikusan a másikat.
- ÖTLET (egyszerű felületi minta): adathitelesítésnél „Az adatok egyeznek” / „Az adatok nem egyeznek”; bizalmi értékelésnél „Megbízható” / „Nem megbízható”. A feladó megnyithatja az ellenőrzéshez szükséges közzétett forrásokat. Egy értékelés önállóan is leadható; a másik nem kötelező.
- ÖTLET: egyértelmű jóváhagyás után jelenjen meg a feladó leadott véleménye és – a hálózati elfogadást követően – a frissített összesítés. Az utalás és a véleményezés két külön művelet.
- NYITOTT: a W03.13 szerinti feltételek ellenőrzése, időbeli érvényesség, a visszavonás hálózati igazolása, hitelesítési bizonyíték, aláírás és a hálózati rögzítés módja. A gomb helye nem dönt a jogosultsági szabályokról.

<a id="w03-9"></a>
### W03.9 – Közvetlen, kérésre történő névjegylekérés
> Offline elérhetőség pontosítva W03.11 szerint: közzétett profil a gráfból is visszaolvasható.
2026-12-15 · ACCEPTED (tervezési irány, nem kész protokoll) · Forrás: projektgazdai döntés.

- Érvényes cím beírásakor vagy beillesztésekor jelenjen meg az „Infó lekérés” gomb; a cím megadása önmagában nem indít adatlekérést. Ez pontosítja W03.2, W03.6 és W06.1 megjelenítési folyamatát.
- A gomb megnyomásakor a küldő tárca a meglévő UCSN-üzenetküldési infrastruktúrát felhasználva közvetlenül a címzett tárcájától kérje be az önként közzétett névjegyadatokat. A közvetlen logikai címzés hálózati továbbítással is működhet; nem jelent szükségszerűen közvetlen eszköz–eszköz kapcsolatot.
- Javasolt, hogy az elérhető címzett tárcája automatikusan válaszoljon a nyilvános profiljával. A válasz és a cím összerendelését igazolni kell; az adathitelesítési és bizalmi összesítésekhez külön, hálózatilag ellenőrizhető bizonyíték szükséges, nem elegendő a címzett állítása.
- A lekérdezés nem fizetés és nem hoz létre önálló, böngészhető profilkatalógust. Ha nincs válasz, a felület jelezze az elérhetetlenséget; a normál M01-utalás lehetőségét ez önmagában nem korlátozza.
- NYITOTT: a címzett offline állapota és későbbi válasza, az üzenetformátum, címhez kötött aláírás/verzió, ellenőrizhető szavazati állapot, esetleges tárolás vagy gyorsítótár, lejárat, erőforrás- és díjterhelés. A korábban felvetett nyilvános profilreplikáció nem elfogadott alapkövetelmény. Tesztelendő a tényleges üzenetforgalom és a pénzügyi folyamatokra gyakorolt hatás (Q61–62, Q66).

<a id="w03-10"></a>
### W03.10 – Közösségi index tulajdonosi módosításának kizárása; profilváltozás mint tranzakciós üzenet
> A gráfbeli közzététel tervezési irányát a W03.11 döntés elfogadta; a csak hash-t tároló alternatíva önmagában nem felel meg az offline elérhetőségnek.
2026-12-15 · ACCEPTED (index tulajdonosi szerkesztésének kizárása); PROPOSED (gráfbeli profilváltozás-rögzítés) · Forrás: projektgazdai döntés és felvetés.

- A saját nyilvános profil tulajdonosa nem írhatja át a közösségi bizalmi indexét vagy a közösségi adathitelesítési összesítését. Ezek a hálózat által érvényesnek elfogadott külön szavazatokból, a W03.7 szerinti számlálással képzett állapotok; a címzett tárca válaszában közölt önálló érték nem bizonyíték. A jogosultságot a [W03.13](#w03-13) pontosítja.
- PROPOSED: a tulajdonos profilváltoztatása egy külön típusú, aláírt tranzakciószerű adathordozó üzenetként kerülhet a hitelesített gráf/állapotnyilvántartás sorába; nem szükségszerűen pénzátutalás. A kiválasztott státusz és a nyilvános adatok változtatása nem jogosít fel közösségi szavazatok módosítására.
- Vizsgálandó a teljes minimális profilváltozás-adatcsomag és a kisebb, címhez/tárcaazonosítóhoz kötött verzió + profilhash + aláírás megoldása. Az új üzenet az előző elfogadott változatra hivatkozhat, a W03.9 közvetlen névjegylekérdezésnél a visszakapott profil egyezése és aktualitása ellenőrizhető. A profilhash önmagában nem szolgáltatja a névjegyet offline címzettnél.
- Nyitott: a két vizsgált blokkarchitektúrában való leképezés (R2-P9 / DAG2), az adatmezők, az állapotfrissítés sorrendje, a frissítés és a [visszavonás](#w03-24) hálózati megvalósítása, a megváltozott adatokhoz kötött hitelesítések érvényessége a bizalmi index külön kezelésével, üzenetméret, tárolási/kommunikációs terhelés és díj (Q52, Q62, Q66). A javaslat nem jelent külön böngészhető katalógust és nem dönt a végleges gráfarchitektúráról.

<a id="w03-11"></a>
### W03.11 – Nyilvános profil közzététele a gráfban, közzétevő által fizetett adatköltség
2026-12-15 · ACCEPTED (tervezési követelmény, nem kész protokoll) · Forrás: projektgazdai döntés.

- A szervezet a nyilvánosságra szánt profilját a saját tárcájából, tranzakciószerű adathordozó üzenetként beküldi a gráf hitelesített állapotnyilvántartásába. A közzététel és a későbbi profiladat-frissítés adatköltségét a közzétevő viseli. A nyilvános profil önkéntes, a közös tárca és a normál utalás változatlan.
- A gráfban a névjegy visszaolvasható nyilvános tartalmát kell tárolni. A profilhoz szükséges a tárcacímhez vagy tárcaazonosítóhoz rendelés, a tulajdonosi aláírás és a legfrissebb elfogadott változat ellenőrizhetősége. A profilhash önmagában kevés. Az első kiadásban a dokumentumokra a [W03.23](#w03-23) szerinti külső hivatkozások mutatnak.
- Az Infó lekérés gomb továbbra is kézi indítású (W03.9). Az aktuális, közzétett profilt a hitelesített gráfállapotot kiszolgáló hálózati csomópontoktól is le lehessen kérni a címzett tárcájának offline állapotában. A közvetlen címzetti válasz lehetősége megmarad; a gráfból való lekérdezés és a közvetlen út használatának sorrendje nyitott. Ha nincs közzétett vagy elérhető adat, egyértelmű állapotjelzést kell adni. Ez pontosítja W03.9 és W06.1 offline esetét.
- A két közösségi értékelési összesítés független a tulajdonosi profiladattól (W03.10); mindkettőt a hálózat elfogadott szavazataiból kell ellenőrizhetően megjeleníteni. Nincs külön böngészhető segélykatalógus (W06.1).
- A profilüzenet adatköltségét a teszthálózaton kell mérni: tényleges kódolt méret, átvitel, ellenőrzés, tartós tárolás, frissítés és offline lekérdezés. 2026-12-15-én még nyitott volt a díjképlet és elszámolás, a bányászi költséghez illesztés, a lekérdezés költségének kezelése, adattárolás és visszaállítás, cím/verzió bizonyíték, adattartalom és felső mérethatár, a [visszavonás](#w03-24) igazolása és a korábbi változatok lekérésének módja, R2-P9/DAG2 leképezés (Q39, Q62, Q66). A W03.10 csak hash-t tároló alternatívája nem elegendő az elfogadott offline funkcióhoz; a hash továbbra is használható bizonyítékként. A publikálás díjának pontosítása nem módosítja az M01 vagy a 33/67 megosztás szabályait.

**2026-12-17 · Elfogadva.** Első közzétételkor és minden profilfrissítéskor a tulajdonos fizeti az aláírt üzenet kódolt mérete és az aktuális hálózati adategységár alapján számított díjat. Aláírás előtt látja és jóváhagyja a pontos összeget. Megváltozott ajánlat új jóváhagyást igényel. A szavazás, a szavazat és a névjegy visszavonása, valamint a névjegy és az előzmény olvasása díjmentes. A díj az üzemeltetési elszámolásba kerül. Az éles egységár számszerű kalibrálása mérési feladat.

<a id="w03-12"></a>
### W03.12 – Genezishez kötött, fenntartott rendszerüzenet-cím
2026-12-15 · ACCEPTED (tervezési elv, protokollszintű megvalósítás és teszt nyitott) · Forrás: projektgazdai jóváhagyás.

- A hálózat geneziséhez kötött állandó logikai rendszercím legyen a protokoll által kezelt rendszerüzenetek közös címzettje. A hálózatra csatlakozáskor minden egységnek (node, tárca, bányász és más protokollrésztvevő) ismernie és a saját hálózatához kötnie kell ezt a címet. ÖTLET: a csatlakozáskor ellenőrzött genezis/hálózatazonosító alapján determinisztikus származtatás vagy a hiteles hálózati konfigurációból ellenőrzött rögzített cím; nem elég egy tetszőleges szomszéd önálló állítása. Nem pénzügyi tárcacím, nem elkölthető egyenleg, nem tartozik hozzá tulajdonos vagy privát kulcs; pénzutalás céljaként nem fogadható el.
- A W03.11 szerinti profilközzététel és frissítés, a [profil visszavonása](#w03-24), a közösségi adathitelesítési és bizalmi szavazatok, valamint később külön meghatározott rendszerüzenet-típusok használhatják. Az üzenet tartalmazza a logikai célcímet, típusát, forrását, érintett tárcaazonosítóját, azonosító/verzió vagy sorrendi adatát, aláírt tartalmát és az alkalmazandó díj adatait. A közösségi értékelések jogosultsága és függetlensége változatlan (W03.7, W03.10).
- A rendszercím nem fizikai hálózati végpont. A meglévő címzett- és üzenettípus-alapú továbbítás, hitelesített elfogadás és állapotkezelés vizsgálandó újrahasznosításával a jogosult hálózati csomópontok decentralizáltan dolgozzák fel az üzenetet, az érintett tárcához kötött gráfállapotot frissítik. Maga a genezis nem változik. Nincs központi fogadó tárca, új koordinátor vagy a rendszercímre utalandó díj; a W03.11 adatköltség a protokoll díjelszámolásán keresztül kerül kezelésre.
- A rendszercím nem helyettesíti a normál fizetési címeket, a W03.9 célzott névjegylekérést, a W04 fizetési kérelmek címzését és a pénzügyi állapotgépet.
- NYITOTT: a genezisbe írt fenntartott cím vagy hálózatazonosítóból/genezishashből determinisztikusan képzett, elkülönített rendszercím választása (önhivatkozó hash nélkül); címformátum, variáns- és teszt/éles elkülönítés, üzenettípusok és verziók, hálózati útválasztás, elfogadó node-ok, hitelesítés, sorrend, egyszeri feldolgozás, tárolási és díjszabályok. Tesztelendő a helyes rendszerüzenet, rossz hálózat, ismeretlen típus, hibás aláírás, ismétlés és rendszercímre indított pénzutalás elutasítása, valamint a normál pénzügyi folyamatok változatlan működése (Q20, Q21, Q61, Q62, Q66; S05/S10). A [genezis-rendszercím](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/GENESIS_SYSTEM_ADDRESS.md) mindhárom laborváltozatban működik. Az éles paraméterek nyitottak.

<a id="w03-13"></a>
### W03.13 – Ki szavazhat a névjegyen?
2026-12-15 · ACCEPTED · Projektgazdai döntés a [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q52) jogosultsági részéről.

- **Adathitelesítés.** Bármely aktív tárca tulajdonosa szavazhat egy másik tárca nyilvános adatainak egyezéséről. Ehhez nem szükséges korábbi utalás a két tárca között. A célprofilra a [W03.17](#w03-17) kivétele érvényes.
- **Bizalmi index.** A szavazó és az értékelt tárca között legalább egy utalásnak már teljesülnie kellett. A puszta fizetési kérelem, a foglalás és a függő utalás önmagában nem elegendő. Magánszemélyről teljesült utalás után sem lehet szavazni ([W03.17](#w03-17)).
- **Módosítás.** Minden szavazó tárcának ugyanarra az értékelt tárcára típusonként egy érvényes szavazata lehet. Az újonnan elfogadott válasz az adott típus előző válaszát váltja fel. Több utalás sem növeli a szavazati súlyt. A [két százalékos összesítés](#w03-7) független marad.
- **Megvalósítás.** A [laborban](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/GENESIS_SYSTEM_ADDRESS.md) a szavazatok tárolása már típus, értékelt tárca és szavazó szerint történik. A sorrendszám alapján a legutóbbi elfogadott válasz marad érvényben. Az aktivitás és a teljesült utalás ellenőrzése még fejlesztési feladat.
- Az aktivitás szabályát a [W03.14](#w03-14) rögzíti. A névjegy frissítésére a [W03.15](#w03-15) vonatkozik. A szavazat visszavonását, a részvételt és a döntetlent a [W03.26](#w03-26) szabályozza.

<a id="w03-14"></a>
### W03.14 – Az aktivitás hatása a szavazásra
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ01](06_KERDESEK.md#wq01)

- **Adathitelesítés.** A [W03.13](#w03-13) szerinti aktivitást az M05 alapján állapítjuk meg. Folyamatos 30 napos tulajdonosi gazdasági inaktivitás után az új adathitelesítési szavazat leadása és a korábbi módosítása szünetel. Az automatikus közösségi jóváírás önmagában nem számít tulajdonosi aktivitásnak.
- **Korábbi szavazatok.** Az inaktivitás önmagában nem érvényteleníti a már elfogadott szavazatokat. Az összesítésekben továbbra is szerepelnek. Az adathitelesítési szavazat mindig arra a névjegyverzióra érvényes, amelynek adatait a szavazó ellenőrizte ([W03.15](#w03-15)).
- **Újraaktiválás.** Amint a hálózat ismét tulajdonosi gazdasági aktivitást igazol, az adathitelesítési jogosultság automatikusan helyreáll. Az M03 szerinti időarányos gazdasági kizárás egyik szavazási jogosultságot sem korlátozza. Ez az automatikus helyreállás az M05 szerinti inaktivitásra vonatkozik. [Önkéntes kilépés](#w02-1) után a tárca a részvétel hálózaton igazolt állapotát veszi alapul.
- **Bizalmi szavazat.** Továbbra is legalább egy korábban teljesült utalás szükséges az értékelt és a szavazó tárca között. Az adathitelesítés 30 napos feltétele erre nem vonatkozik.
- **Megvalósítás.** A [jogosultsági nézet](#w05-2) külön mutassa a szavazási lehetőségeket és a visszaosztási jogosultságot. Az aktivitást igazoló hálózati események, az időhatár ellenőrzése és a teljesült utalás bizonyítása [WQ15](06_KERDESEK.md#wq15) feladata. A tárca az ismeretlen állapotot külön jelzi.

<a id="w03-15"></a>
### W03.15 – Mi történik a névjegy frissítésekor?
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ02](06_KERDESEK.md#wq02)

- **Adathitelesítés.** Amikor a tulajdonos közzéteszi a módosított névjegyet, a korábbi hitelesítés nem terjed ki az új változatra. Az új adathitelesítés csak a hitelesíthető névjegyekre vonatkozik ([W03.17](#w03-17)). Csak az új változatra leadott szavazatok számítanak. Az első szavazatig a tárca „Nincs értékelés” jelzést mutat a [W03.7](#w03-7) szerint. A helyi piszkozat mentése nem érinti a közzétett névjegyet.
- **Bizalmi index.** Ha ugyanaz a tevékenység folytatódik, a névjegy frissítése nem változtatja meg a bizalmi szavazatok számát vagy arányát. Teljesen új tevékenységre a [W03.25](#w03-25) vonatkozik.
- **Előzmények.** A korábbi nyilvános névjegy maradjon visszakereshető a gráfból. A tárca egyértelműen jelezze, ha a felhasználó egy korábbi változatot néz.

A verzió és a szavazat kapcsolatának igazolása, valamint az előzmények lekérése a [WQ14](06_KERDESEK.md#wq14) része. A [WQ16](06_KERDESEK.md#wq16) tartalmazza a tervezett próbákat.

<a id="w03-16"></a>
### W03.16 – A nyilvános névjegy státuszai
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

A [Saját Profil](#w05-1) menüben az első kiadás négy lehetőséget kínál a nyilvános névjegyhez.

- Magánszemély
- Vállalkozó/vállalat
- Segélyszervezet
- Állam

A „Vállalkozó/vállalat” egy közös választási lehetőség. A „Bányász” és a „Hitelesítő” kimarad a státuszlistából. A névjegy adatainak ellenőrzéséhez nincs szükség külön hitelesítői státuszra. A közösségi szavazás feltételeit továbbra is a [W03.13](#w03-13) és a [W03.14](#w03-14) határozza meg.

**Egy tárcának egyszerre egy nyilvános státusza lehet.** A [Saját Profil](#w05-1) menüben a négy lehetőség közül egyszerre csak egy jelölhető ki. Másik státusz választása a piszkozatban lecseréli az előző kijelölést. A nyilvános névjegyen az új státusz a módosítás közzétételekor váltja fel a régit.

A [W03.15](#w03-15) szerint az új névjegy ismételt adathitelesítést igényel, kivéve a Magánszemély státuszt ([W03.17](#w03-17)). A korábbi bizalmi szavazatok megmaradnak, de magánszemélyhez nem tartozik bizalmi index. A korábbi státusz a régi névjegyen visszakereshető.

A forrásokat a [W03.18](#w03-18), a vállalkozások és segélyszervezetek azonosítóit a [W03.19](#w03-19), az állami névjegy követelményeit a [W03.20](#w03-20) rögzíti. A láthatóságot és a szerkesztést a [W05.1](#w05-1) rögzíti. A további mezők köre még nyitott ([WQ03](06_KERDESEK.md#wq03)).

<a id="w03-17"></a>
### W03.17 – Magánszemély névjegye és anonimitása
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

- **A nyilvános profil önkéntes.** Magánszemély név, becenév, bemutatkozás, weboldal és nyilvános névjegy nélkül is küldhet és fogadhat utalást. Ha nincs közzétett névjegy, a tárca a megadott címet mutatja. Helyben tárolt személyes adatot nem tesz közzé automatikusan.
- **Nincs közösségi adathitelesítés.** A Magánszemély státuszú névjegyen akkor sincs adathitelesítési jelzés, szavazatszám vagy ilyen szavazási lehetőség, ha a tulajdonos önként megad adatokat. A tárca nem jelöli „hitelesítésre váróként” a magánszemélyt.
- **Nincs személyes bizalmi index.** A bizalmi index a vállalkozások, segélyszervezetek és államok megbízhatóságát mutatja. Magánszemélyről nem lehet bizalmi szavazatot leadni vagy módosítani. Sem a fogadói névjegyen, sem a Saját Profilban nincs személyes pontszám, százalék, szavazatszám vagy „Nincs értékelés” felirat. A névjegyen a „Vélemény” gomb is elmarad.
- **Magánszemély mint szavazó.** A magánszemély szavazhat a másik három státuszú címzettről a [W03.13](#w03-13) és a [W03.14](#w03-14) feltételeivel. Például egy segélyszervezet támogatása után értékelheti annak megbízhatóságát, ha az utalás már teljesült.
- **Státuszváltás.** Magánszemélyre váltáskor az új névjegyen egyik értékelés sem jelenik meg. A [W03.15](#w03-15) szerint a korábbi szervezeti szavazatok megmaradnak, de nem válnak a magánszemély értékelésévé. A másik három státusz valamelyikére váltáskor az új névjegy adathitelesítése újraindul.
- **Az anonimitás határa.** A tulajdonosnak nem kell felfednie a személyazonosságát. A tárcacím és az utalások ettől még összekapcsolhatók lehetnek. A korábban közzétett névjegy a gráfból visszakereshető marad, ezért a státuszváltás nem teszi utólag névtelenné a korábbi adatokat.

**A nyilvános névjegy mezői** · A [forráskövetelmény](#w03-18), az [azonosítók feltételei](#w03-19) és az [állami névjegy adatai](#w03-20) elfogadottak. A többi státusz utolsó oszlopában javaslatok szerepelnek ([WQ03](06_KERDESEK.md#wq03)).

| Státusz | Azonosítók, ha rendelkezésre állnak | További adatok |
|---|---|---|
| Magánszemély | Egyik sem | Név vagy becenév, bemutatkozás, weboldal. Mind elhagyható. |
| Vállalkozó/vállalat | Adószám, nyilvántartási szám | Cégnév, székhely, weboldal, céginformáció |
| Segélyszervezet | Adószám, nyilvántartási szám | Szervezet neve, székhely, tevékenység, saját weboldal (elhagyható, lásd [W03.22](#w03-22)) |
| Állam | Intézményi azonosító, ha létezik | Kötelező az ország hivatalos neve, az eljáró állami intézmény neve, a hivatalos weboldal és az ott közzétett UCSN-tárcacím ([W03.20](#w03-20)). |

<a id="w03-18"></a>
### W03.18 – A szervezeti névjegy ellenőrizhető forrásai
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

A **Vállalkozó/vállalat**, a **Segélyszervezet** és az **Állam** státuszú névjegy közzétételéhez legalább egy ellenőrizhető nyilvános forrást kell megadni. A [Magánszemély](#w03-17) továbbra is használhatja a tárcát nyilvános profil és forrás nélkül.

- **Hivatalos céginformációs oldal.** A hivatkozás az érintett vállalkozás nyilvános adatlapjára mutasson, hogy a küldő összevethesse a névjegy adataival.
- **Saját weboldal.** A szervezet olyan nyilvános oldalt adhat meg, ahol a névjegyen szereplő adatok ellenőrizhetők.

A [Saját Profil](#w05-1) menüben mindkét hivatkozás megadható. A küldő az [Infó lekérés](#w03-9) után külön-külön megnyithatja a forrásokat. A link megadása önmagában nem igazolja az adatok egyezését. Erről a közösség szavaz. A forráslink közzétett módosítására is a [W03.15](#w03-15) vonatkozik.

Állam státusznál a [W03.20](#w03-20) szerinti hivatalos oldal szükséges. A vállalkozások és segélyszervezetek saját felületeire a [W03.21](#w03-21) ajánlása vonatkozik. Segélyszervezetnél a hivatalos nyilvántartási adatlap önálló forrásként elfogadható ([W03.22](#w03-22)).

<a id="w03-19"></a>
### W03.19 – Adószám és nyilvántartási szám
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

A [Saját Profil](#w05-1) menüben az **adószám** és a **nyilvántartási szám** külön szerkeszthető. A névjegy közzétételekor mindkét mezőre külön érvényes a feltétel. **Ha a vállalkozás vagy a segélyszervezet rendelkezik az adott azonosítóval, köteles megadni.** Magánszemélytől egyik számot sem kérjük.

| A szervezet azonosítói | A közzétételhez megadandó azonosítók |
|---|---|
| Mindkettővel rendelkezik | Adószám és nyilvántartási szám |
| Csak adószáma van | Adószám |
| Csak nyilvántartási száma van | Nyilvántartási szám |
| Egyikkel sem rendelkezik | Egyik sem. A [nyilvános forrás](#w03-18) továbbra is kötelező. |

A címzett névjegyén mindkét közzétett azonosító saját felirattal jelenjen meg. A küldő így külön ellenőrizheti őket a [nyilvános forrásokban](#w03-18). A két szám megadása önmagában nem helyettesíti a forrást és nem jelent közösségi hitelesítést. Azonos tevékenység mellett bármelyik érték módosításának közzétételekor a [W03.15](#w03-15) szerint új adathitelesítés szükséges, a bizalmi index megmarad.

Az Állam státuszra az intézményi azonosító szabálya vonatkozik ([W03.20](#w03-20)).

<a id="w03-20"></a>
### W03.20 – Az Állam státuszú névjegy kötelező adatai
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

| Adat | Közzétételi feltétel |
|---|---|
| Ország | Az ország hivatalos neve kötelező. |
| Eljáró állami intézmény | Az intézmény nevét az ország nevétől külön kell megadni. |
| Hivatalos weboldal | Kötelező a kormányzati vagy intézményi oldalra mutató hivatkozás. |
| UCSN-tárcacím | A hivatkozott hivatalos oldalon szerepelnie kell a névjegyhez tartozó teljes UCSN-tárcacímnek. |
| Intézményi azonosító | Ha az eljáró intézmény rendelkezik ilyen azonosítóval, kötelező feltüntetni. |

A küldő a névjegyről megnyithatja a hivatalos oldalt, és összevetheti az ott közölt címet a tárcájában megadott címmel. Ha a cím hiányzik vagy eltér, a feltétel nem teljesül. Ha az oldal nem érhető el, az egyezés nem ellenőrizhető. Az egyezés önmagában nem ad hitelesített jelzést. A közösségi adathitelesítés és a bizalmi index továbbra is külön értékelés.

Az állami névjegyhez a hivatalos oldal a [W03.18](#w03-18) szerinti kötelező forrás. A közzétett adatok módosítására a [W03.15](#w03-15) vonatkozik.

<a id="w03-21"></a>
### W03.21 – A tárcacím feltüntetése a szervezet saját felületein
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

**A vállalkozásoknak és a segélyszervezeteknek erősen ajánlott feltüntetniük az UCSN-tárcacímüket a saját weboldalukon és más saját nyilvános felületeiken.** Ilyen felület lehet például a szervezet hivatalos közösségi oldala vagy adománygyűjtő oldala. A küldő így összevetheti a kapott címet a szervezet által közzétett címmel.

- Az ajánlás akkor is érvényes, ha a szervezet a saját weboldalát adja meg ellenőrzési forrásként. A tárcacím hiánya ezen az oldalon önmagában nem akadályozza a névjegy közzétételét vagy a közösségi adathitelesítést.
- Továbbra is kell legalább egy [ellenőrizhető nyilvános forrás](#w03-18). A tárcacím feltüntetése önmagában nem ad hitelesített jelzést.
- [Állam státusznál](#w03-20) a névjegyhez tartozó UCSN-tárcacím közzététele a hivatalos kormányzati vagy intézményi oldalon kötelező.

<a id="w03-22"></a>
### W03.22 – Segélyszervezet hivatalos nyilvántartási adatlapja
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

**A segélyszervezet hivatalos, nyilvánosan ellenőrizhető nyilvántartási adatlapja önmagában is elegendő forrás. Saját weboldal nem szükséges.** A [Saját Profil](#w05-1) menüben a szervezet megadhatja a saját nyilvántartási adatlapjára mutató hivatkozást egyetlen forrásként. Ezzel teljesíti a [W03.18](#w03-18) forráskövetelményét. A meglévő azonosítókat a [W03.19](#w03-19) szerint továbbra is meg kell adnia.

A küldő a névjegyről megnyithatja az adatlapot, és összevetheti a nyilvántartásban szereplő adatokat a névjegyen közöltekkel. A hivatkozás megadása önmagában nem ad hitelesített jelzést. Az adatok egyezéséről a közösség szavaz. Ha a nyilvántartás nem tartalmazza a tárcacímet, az adatlapból önmagában nem állapítható meg, hogy a cím a szervezethez tartozik-e. A cím közzétételére továbbra is a [W03.21](#w03-21) ajánlása vonatkozik.

<a id="w03-23"></a>
### W03.23 – Dokumentumok a névjegyen az első kiadásban
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

**Az első kiadásban a névjegyhez csak hivatkozással kapcsolható dokumentum. A fájl a külső tárhelyen marad.**

- A tulajdonos a [Saját Profil](#w05-1) menüben adja meg a nyilvános dokumentumra mutató hivatkozást. Az első kiadásban nincs fájlfeltöltés vagy közvetlen fájlcsatolás.
- A [gráfban tárolt névjegy](#w03-11) a nyilvános profilmezők mellett a dokumentum URL-jét tárolja. A fájl tartalma nem kerül a profilüzenetbe, így nem növeli annak méretét.
- A küldő a névjegyről nyithatja meg a dokumentumot. A névjegy akkor is lekérhető, ha a címzett tárcája offline van. A dokumentum megnyitása a külső forrás elérhetőségétől függ.
- A közzétett hivatkozás cseréjére a [W03.15](#w03-15) szerinti profilfrissítési szabály vonatkozik. A korábbi névjegy a korábbi hivatkozást őrzi meg. Ha a külső fájl ugyanazon a címen változik, a gráfban tárolt hivatkozásból önmagában nem állapítható meg a fájl korábbi tartalma.

<a id="w03-24"></a>
### W03.24 – A nyilvános profil visszavonása
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

- **Visszavonás.** A tulajdonos a [Saját Profil](#w05-1) menüben bármikor visszavonhatja a nyilvános profilját. A tárca a tulajdonos által aláírt új [rendszerüzenetet](#w03-12) küld a gráfba. Az üzenet az érintett tárcához és a visszavont névjegyhez tartozik.
- **Cím lekérése.** Amikor a legfrissebb igazolt állapot a visszavonás, az [Infó lekérés](#w03-9) eredménye **„Nyilvános profil visszavonva”**. A küldőnek a tárca nem mutathat korábban mentett névjegyet aktuálisként. Ha soha nem volt közzétett profil, vagy az állapot éppen nem ellenőrizhető, a tárca nem jelezhet visszavonást.
- **Előzmények.** A korábbi névjegyverziók [előzményként](#w03-15) továbbra is visszakereshetők a gráfból. A korábbi bizalmi értékelések megmaradnak. A profil visszavonása nem jelent közösségi bizalommegvonást.
- **Pénzügyi működés.** A visszavonás a nyilvános profilra vonatkozik. A tárcacím használható marad, az egyenleg, a küldés, a beérkező utalások jóváírása és a folyamatban lévő fizetések teljesítése változatlanul működik.

A visszavonás igazolása és az üzenetek sorrendjének ellenőrzése a [WQ14](06_KERDESEK.md#wq14) része. A teljesen új tevékenységre a [W03.25](#w03-25) vonatkozik. A tárca inaktiválása külön döntés ([W02.1](#w02-1)).

<a id="w03-25"></a>
### W03.25 – Teljesen új tevékenység ugyanazon a tárcacímen
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ03](06_KERDESEK.md#wq03)

A tulajdonos a [Saját Profil](#w05-1) menüben maga állítja be a tevékenységét. Ő jelzi, hogy a meglévő névjegyet frissíti vagy új tevékenységet kezd. Új tevékenységnél ismét megadja a [választott státuszhoz előírt adatokat](#w03-16) és a [nyilvános forrásokat](#w03-18). A közösség külön szavaz az adatok egyezéséről és a szervezet megbízhatóságáról.

**Teljesen új tevékenységnél az adathitelesítés és a bizalmi index is újraindul. A korábbi értékelések csak az előzményekben maradnak meg.** Ez akkor is érvényes, ha a tulajdonos a [visszavonás](#w03-24) után ugyanazon a címen teszi közzé az új tevékenység névjegyét.

| Változás | Adathitelesítés | Bizalmi index |
|---|---|---|
| A korábbi tevékenység folytatódik, a névjegy frissül | Új ellenőrzés szükséges | A korábbi értékelések tovább számítanak. |
| A profil teljesen új tevékenységet mutat be | Új ellenőrzés szükséges | Csak az új tevékenységre leadott szavazatok számítanak. |

Az új tevékenység mindkét összesítése nulla szavazattal indul. Az első érvényes szavazatig az adott sorban „Nincs értékelés” jelenik meg a [W03.7](#w03-7) szerint. Az új profil nem örökli sem a régi hitelesítési jelzést, sem a korábbi pozitív vagy negatív szavazatokat. A [magánszemélyekre vonatkozó kivétel](#w03-17) változatlan. Az értékelések újraindítása nem érinti az egyenleget vagy az utalási előzményeket.

**A tevékenységváltáshoz nem kell utalás.** A váltás időpontját a tárca nem az utalási előzményekből állapítja meg. A [bizalmi szavazás korábbi feltétele](#w03-13) változatlan. Ha a két tárca között már teljesült utalás, a szavazó újabb utalás nélkül is leadhat új véleményt. A régi szavazata az előzményekben marad.

<a id="w03-26"></a>
### W03.26 – Szavazat visszavonása, részvétel és döntetlen
2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ25](06_KERDESEK.md#wq25)

- A szavazó a [Vélemény](#w03-8) alatt bármikor visszavonhatja a saját adathitelesítési vagy bizalmi szavazatát. A visszavont válasz kikerül az adott összesítésből. A másik szavazás eredménye változatlan marad. A visszavonás nem számít ellenszavazatnak.
- Nincs minimális részvételi küszöb. A [két értékelés](#w03-7) mindegyikénél az első érvényes szavazattól számítjuk az arányt. A névjegy mindig mutatja az adott értékelés érvényes szavazatainak számát, a nullát is. A [magánszemélyek névjegyére](#w03-17) továbbra sem kerül értékelés.
- A két összesítés egymástól független. Az egyik döntetlenje nem változtatja meg a másik eredményét.

| Érvényes szavazatok az adott értékelésben | Adathitelesítés | Bizalmi index |
|---|---|---|
| 0, az utolsó szavazat visszavonása után is | Nincs értékelés | Nincs értékelés |
| 1 támogató, 0 ellenző | Támogatói többség (1/1) | 100% (1/1) |
| 1 támogató, 1 ellenző | Nincs hitelesítési többség (1/2) | 50% (1/2) |

A döntetlenhez mindkét oldalon azonos, nullánál nagyobb szavazatszám szükséges. A tárca nulla szavazatnál nem ír ki százalékot.

<a id="w04"></a>
## W04 – Tranzakciók és gazdasági megjelenítés
- ÖTLET: egyenleg, rendelkezésre álló és foglalt fedezet, függő tranzakciók, előzmények, fizetési kérelem, küldés/fogadás, QR, jutalékválasztás és előzetes teljes terhelés kijelzése.
- ALAP: M01 szerint a címzett a szánt összeget kapja, a küldő viseli a jutalékot és az esetleges külön üzemeltetési díjat; az M06/M10 egységes/dinamikus díj modellirány még vizsgálandó.
- ALAP: G14 szerint általános díjválasztás; normál 0,50%, kedvezményes 0,25%, önkéntesen emelt mint kiinduló értékek; a végleges kulcs és fenntartási díj nyitott. Aktív küldőnél a G14 díjválasztás irányadó. Véglegesített önkéntes kilépéskor a [W02.1](#w02-1) szerinti 0%-os közösségi jutalék alkalmazandó.
- ALAP: M02 gördülő referencia legfeljebb 365 nap; elsődlegesen beérkező gazdasági forgalom, hiányában kimenő, a közösségi jóváírások kizárva. M03 forgalomarányos, összeadódó kizárás.
- ALAP: M05 30 napos tulajdonosi inaktivitás után jogosultságszünet; automatikus közösségi jóváírás nem tulajdonosi aktivitás. Új aktivitás esetén helyreállhat, ha nincs fennmaradó kizárás.
- ÖTLET: a tárca jelenítse meg a referenciaforgalmat, jogosultságot, kizárási időt, megszerzett és kifizetett közösségi járandóságokat; ezek hiteles forrása a hálózat, nem a helyi alkalmazás.

<a id="w04-1"></a>
### W04.1 – Fizetési kérelem megosztott jutalékkal
2026-12-15 · PROPOSED (tárcafunkció ötlete, protokollintegráció nem jóváhagyott) · Forrás: projektgazdai felvetés a Fogadás menüben létrehozható fizetési kérelemről; [ECO-R004 – Közösen vállalt közösségi jutalék](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/hu/2026-12-05_kozos_jutalek.md).

- SUPERSEDED (W04.3 – csak a normál kérelem párhuzamos lehetősége): a Fogadás menüben a normál fizetési kérelem mellett legyen lehetőség olyan kérelem előkészítésére, amely önkéntesen megosztott közösségi jutalékot ajánl a fizető félnek.
- ÖTLET: a fogadó megadja a kért összeget és a vállalt jutalékarányt (pl. 50/50); a kérelem címzettje, vagyis a leendő küldő a feltételeket, a saját teljes terhelését és a fogadó nettó jóváírását előre látja. Mindkét fél saját hozzájárulását külön jóváhagyja; a küldő elutasíthatja a kérelmet.
- Az ECO-R004 szemléltető bruttó modellje szerint T=1000 UCSN, r=0,5%, a két fél egyenlő arányú hozzájárulásával a teljes jutalék 5 UCSN, a küldő jutalékrésze 2,5 UCSN, a fogadóé 2,5 UCSN. A küldő teljes terhelése 1002,5 UCSN + U (ha van külön üzemeltetési díj), a fogadó nettó jóváírása 997,5 UCSN. A teljes közösségi jutalék nem csökken.
- NYITOTT: a kérelem nettó vagy bruttó összegének jelentése, jutalékkulcs és arány kezelése, külön üzemeltetési díj viselése, kerekítés, lejárat, visszavonás, referenciaforgalom és jogosultsági következmények, mindkét fél jóváhagyásának protokollszintű atomi elszámolása.
- Az elfogadott M01 alapértelmezés (küldő fizeti a teljes jutalékot, a fogadó a szánt összeget kapja) nem változik. A megosztott jutalék csak az ECO-R004 külön jóváhagyását és szükséges hálózati támogatását követően válhat működő tárcafunkcióvá.

<a id="w04-2"></a>
### W04.2 – Címzett fizetési kérelem és jóváhagyás
2026-12-15 · ACCEPTED (tárca munkafolyamatának tervezési iránya; az ECO-R004 protokollintegráció továbbra sem jóváhagyott) · Forrás: projektgazdai pontosítás a megosztott jutalékú fizetési kérelem elküldéséről és teljesítéséről.

1. A leendő pénzfogadó a Fogadás menüben létrehozza a megosztott jutalékú fizetési kérelmet, megadja a tényleges fizető tárcacímét, a kért összeget és a jutalékmegosztás feltételeit.
2. A fogadó jóváhagyja saját hozzájárulását és a kérelmet elküldi a fizető címére. A kérelem elküldése önmagában még nem pénzmozgás és nem rendelkezés a fizető vagyona felett.
3. A tényleges küldő a saját tárcájában fogadja a kérelmet, áttekinti a fogadó névjegyét, az összeget, a jutalékmegosztást és a teljes terhelést (W03, W04.1), majd jóváhagyhatja vagy elutasíthatja.
4. A fizető jóváhagyása után a saját tárcájából indul a fizetési tranzakció. A hálózat mindkét fél hozzájárulását ellenőrizve, a jóváhagyott feltételek szerint számolja el a fizetést és a jutalékot; sikeres teljesítés az igazolt hálózati állapot alapján jelezhető.
- NYITOTT: a kérelem címre történő továbbításának módja, értesítése, azonosítója és hitelesítése, lejárata, visszavonása, egyszeri teljesíthetősége, valamint a W04.1 szerinti elszámolási és protokollfeltételek. Nem feltételezünk meglévő hálózati támogatást.

<a id="w04-3"></a>
### W04.3 – A Fogadás menü kizárólag megosztott jutalékú fizetési kérelem
2026-12-15 · ACCEPTED (tárca munkafolyamatának tervezési iránya; az ECO-R004 protokollintegráció továbbra sem jóváhagyott) · Forrás: projektgazdai pontosítás, hogy nincs külön normál fogadási művelet vagy normál fizetési kérelem.

- Normál átutalás esetén a küldő a címre utal; a fogadónak nem kell kérelmet létrehoznia vagy az utalást jóváhagynia. A beérkező tranzakció és jóváírás a hálózati szabályok szerint jelenik meg.
- A tárca „Fogadás” művelete kizárólag a W04.1–W04.2 szerinti, a tényleges fizető címére küldött megosztott jutalékú fizetési kérelem indítására szolgál.
- Nincs külön normál fizetési kérelem opció ebben a menüben. A W04.1 első pontjának korábbi, párhuzamos normál kérelemre vonatkozó elképzelése SUPERSEDED.
- Az M01 normál küldési és elszámolási szabálya változatlan. A megosztott jutalék tényleges alkalmazása továbbra is az ECO-R004 integrációs jóváhagyásától és hálózati támogatásától függ.

<a id="w04-4"></a>
### W04.4 – Feltételes tranzakciós üzemeltetési díj
2026-12-15 · ACCEPTED (mérési és megjelenítési követelmény, nem végleges díjalgoritmus) · Forrás: projektgazdai döntés és [UCSN-Coin M10/G12 teszthálózati költségmérés](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/decisions/hu/2026-12-05_GAZDASAGI_KONSZENZUSOK.md#m10-testnet-miner-cost).

- Fizikai teszthálózaton mérendő a tranzakciók és adatcsomagok tényleges hálózati/erőforrás-költsége. Amennyiben a két keret kifutása után a 33%-os bányászati jutalékhányad elégtelen, a fedezethiányra külön, teljes egészében a bányászati fenntartásra jutó üzemeltetési díjat kell vizsgálni. A 67%-os közösségi hányad nem csökken; elegendő fedezet esetén ilyen külön díj nem szükséges.
- A tárca az esetleges külön üzemeltetési díjat a közösségi jutaléktól elkülönítve, a teljes terhelésbe beleértve mutassa meg még a tranzakció jóváhagyása előtt. A számítás hiteles forrása a hálózat. A megosztott jutalékú fizetési kérelem esetleges külön díjviselése W04.1 szerint nyitott.
- A mérési eredmény, díjképlet és paraméterek még nem állnak rendelkezésre; a tárca nem határoz meg önálló díjat.

<a id="w04-5"></a>
### W04.5 – Azonnali foglalás és párhuzamos elszámolás

2026-12-15 · ACCEPTED (projektgazdai döntés az indítás sorrendjéről) · [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s01) · [Q01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q01) · [Külön kísérlet](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/experiments/hold_notice/PARALLEL.md)

A fizető jóváhagyása és az ellenőrzés után az első pénzügyi lépés a teljes terhelés azonnali lefoglalása. Normál M01 utalásnál ez az összeg, a jutalék és az esetleges U együtt. Az igazolt foglaláskor párhuzamosan indítjuk a hiteles tranzakciós adatok küldését és az elszámolást. A fizetés nem vár kézbesítésre vagy tárolási nyugtára. A fizetési kérelem önmagában nem foglal. Sikertelen foglalásról nem küldhető sikeres jelzés. Újraküldéskor az azonosító változatlan.

A tárca az ellenőrzött jelzést függő tételként mutatja. Az azonosítót, a címzettet, az összeget és a foglalási bizonyítékot együtt ellenőrzi. A nyugta hiánya önmagában nem oldhatja fel a foglalást és nem okozhat újabb terhelést. A későn érkező értesítés nem állíthatja vissza függőre a már jóváírt fizetést. A teljesítésről és az elkölthetőségről a [W04.6](#w04-6) rendelkezik.

<a id="w04-6"></a>
### W04.6 – Visszavonhatatlan teljesítési kötelezettség

2026-12-15 · ACCEPTED (projektgazdai döntés, protokollkövetelmény) · [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s01) · [Q01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q01) · [Q02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q02) · [Újraindítási kísérlet](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/experiments/hold_notice/COMMITMENT.md)

A hitelesített, tartós foglalás és az értesítés, illetve az elszámolás elindítása után a hálózat visszavonhatatlanul köteles az eredeti címzettnek az eredeti összeget pontosan egyszer jóváírni. Az indítás a két feladat ütemezése, a kézbesítés és a nyugta nem feltétel. A küldő vagy a fogadó kilépése, az üzenet elvesztése, az időtúllépés és az újraindítás nem törölheti a kötelezettséget. A foglalás csak az azonos fizetés igazolt terhelésével fogyhat el. Megszakításkor a hálózat a megőrzött bizonyítékokból, azonos azonosítóval folytatja az elszámolást, új tulajdonosi jóváhagyás nélkül.

Az egyszerű kérelem, az indítási szándék és a kézbesítési nyugta önmagában nem alapoz meg garanciát. A fogadó az összeghez, címzetthez és tranzakcióhoz kötött kötelezettség ellenőrzése után láthatja a „Garantált, jóváírásra vár” állapotot. Az összeg csak igazolt végleges jóváírás után költhető. Ha a bizonyíték nem ellenőrizhető, a tárca függő állapotot mutat. A késői értesítés nem írhatja felül a jóváírást.

A kötelezettség a kiesés alatt is fennmarad. A teljesítéshez elérhető bizonyíték, kommunikáció és döntésképes hálózat szükséges. Nincs garantált időhatár. Az újraindítási kísérlet a tárca éles garanciajelzését még nem igazolja. A W04.6 pontosítja a W04.5 nyitott kérdését.

<a id="w05"></a>
## W05 – Közösségi elszámolás
- ALAP: egyenlő és időarányos részesedés, a közösségi hányad kifizetése díjmentes.
- NYITOTT: G09 egyéni 30 napos kifizetési esedékessége a korábbi alapváltozat; nem tekintendő végleges technológiai előírásnak.
- ÖTLET: M06 december 9-i folyamatos követelésalapú elszámolás, részfizetés, tárcalétrehozási sorrend, lezárt listájú időablakos kiosztás; PROPOSED, nincs formálisan véglegesítve. A megszerzett és elkölthető összegek elkülönítendők; pontos időablak és kerekítés nyitott.
- ALAP: az M06 hálózati 30 napos gazdasági ciklus és a 210 000 blokkos kibocsátási kiinduló ciklus nem azonos a tárcakifizetéssel vagy M05 aktivitási ablakkal.

<a id="w05-1"></a>

### W05.1 – Saját Profil: személyes beállítások és közösségi gazdasági áttekintés
2026-12-15 · ACCEPTED (felületi tervezési irány, nem kész alkalmazásfunkció) · Forrás: projektgazdai jóváhagyás, hogy a saját tárcával és tulajdonossal kapcsolatos információk és profilbeállítások egyetlen Profil menüben legyenek elérhetők.

- A saját Profil menü a tulajdonos saját tárcaprofiljának beállítására és a rá vonatkozó információk áttekintésére szolgál. Az egységes tárca minden résztvevő számára ugyanazt a menüt biztosítja. A tulajdonos itt vonhatja vissza a nyilvános profilját ([W03.24](#w03-24)). A tulajdonos itt állítja be a [tevékenységét](#w03-25) is.
- Nyilvános profil: választott státusz, közzétett név és adatok, forrás- és dokumentumhivatkozások szerkesztése ([W03.23](#w03-23)), adathitelesítési állapot és szavazatszám, közösségi bizalmi index és értékelési szám (W03). Magánszemély esetén mindkét értékelés kimarad. Az önkéntes közzététel szabályait a [W03.17](#w03-17) tartalmazza. A szervezeti névjegyhez legalább egy ellenőrizhető nyilvános forrás szükséges ([W03.18](#w03-18)). A vállalkozásoknak és a segélyszervezeteknek külön mezőben kell megadniuk a meglévő adószámukat és nyilvántartási számukat ([W03.19](#w03-19)). Állam státusznál a [W03.20](#w03-20) szerinti adatokat kell megadni.
- Közösségi gazdasági áttekintés: visszaosztási jogosultság és annak állapota, referenciaforgalom, megszerzett, kifizetett és még kifizetendő közösségi járandóság, utolsó tulajdonosi aktivitás, esetleges jogosultságszünet/kizárás (W04–W05). A megszerzett és ténylegesen elkölthető összeg elkülönítendő; a hálózat döntési és elszámolási szabályai irányadók.

**A névjegy szerkesztése és közzététele** · ACCEPTED · 2026-12-15 · [WQ03](06_KERDESEK.md#wq03)

1. **Nyilvános adatok.** A tulajdonos szerkeszti a saját adatait. Közzétételkor minden itt kitöltött mező megjelenik a névjegyen. Nincsenek mezőnkénti láthatósági kapcsolók. A saját névjegyén a tulajdonos a [közösségi értékeléseket](#w03-10) csak megtekintheti.
2. **Saját gazdasági adatok.** Az egyenleg, a forgalom, a járandóságok és a jogosultságok külön nézetben maradnak. Ezeket a tárca sem a nyilvános profilüzenetbe, sem a címzett névjegyére nem teszi bele. Ez a szabály a névjegy tartalmára vonatkozik. A hálózati tranzakciók láthatóságát nem változtatja meg.
3. **Előnézet.** A tulajdonos ugyanabban a formában látja a közzéteendő névjegyet, ahogy azt a küldő az Infó lekérés után látni fogja. Az előnézet és a piszkozat mentése nem módosítja az aktuális nyilvános névjegyet. Az első közzététel, a módosítás és a teljesen új tevékenység előnézete aláírás előtt megjeleníti ezt a figyelmeztetést. „A névjegy adatai nyilvánosan és tartósan felkerülnek az UCSN blokkláncára. A névjegyet később visszavonhatod, de a korábban közzétett változatok továbbra is visszakereshetők.”
4. **Közzététel.** A tárca az első közzététel és minden frissítés előtt megmutatja a [közzétevőt terhelő adatköltséget](#w03-11). Csak a tulajdonos jóváhagyása után küldi be a profilüzenetet a gráfba. Megszakításkor a korábbi állapot marad érvényben.

- NYITOTT: a végleges mezőlista, a hálózati állapotok elnevezése és API-leképezése. A megjelenítés nem vezet be új gazdasági jogosultságot vagy kifizetési időpontot.

<a id="w05-2"></a>
### W05.2 – A feltételes jogosultságok áttekintése a tárcában
2026-12-15 · ACCEPTED · Projektgazdai döntés

- A fejlesztés végén összesíteni kell minden feltételhez kötött jogosultságot. Az összesítés a tárcán belül legyen elérhető és közérthető. A feltételeket a fejlesztés során folyamatosan gyűjtjük.
- A gazdasági jogosultságokat és a járandóságokat az UCSN-Coin gazdasági motorja határozza meg. A tárca a hálózat által igazolt eredményt jeleníti meg.
- **Felületi javaslat.** A Profil → Jogosultságok nézetben minden tételnél jelenjen meg a művelet neve, feltétele, aktuális állapota, a hiányzó feltétel és a következő lehetséges lépés. Ha az állapot még nem ellenőrizhető, ezt külön jelöljük. Az időpont csak ismert hálózati adat alapján jelenjen meg.
- Az első lista a [sprinttervben](05_SPRINTEK.md#eligibility) található. A WS07 feladata a nézet, a WS09 az egyezést ellenőrzi, a WS10 a kiadás előtti teljes körű összevetést végzi. Az összesítés a hatályos szabályokat mutatja, és önmagában nem keletkeztet jogosultságot.

<a id="w05-3"></a>
### W05.3 – A jogosultsági szabályok és a genezis
2026-12-15 · PROPOSED · Projektgazdai felvetés, [WQ24](06_KERDESEK.md#wq24)

A genezis rögzíthetné a hálózati jogosultságok induló szabályait vagy a pontos szabályleírás verzióját és lenyomatát. A második megoldásnál a leírást a tárcának külön el kell érnie, hogy ellenőrizni és magyarázni tudja. A [labor kódja](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/simulations/computational/system_lab/system_address.py) a kezdeti gazdasági konfigurációt már beleszámítja a genezis lenyomatába. A [vizsgált konfiguráció](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/simulations/computational/system_lab/system_address_scenario.json) még nem tartalmaz teljes jogosultsági szabályjegyzéket.

Az aktuális állapotot az adott időpontban hatályos szabály és az igazolt tárcaadatok együtt határozzák meg. Például a bizalmi szavazáshoz szükséges korábbi utalást a hálózati előzmény igazolja. A genezis változatlan marad. A későbbi szabályváltozások érvényesítéséről és a verziók ellenőrzéséről még dönteni kell. A W05.2 nézet szövege a tárcában fordítható és frissíthető.

<a id="w05-4"></a>
### W05.4 – Nyilatkozat és belépés a közösségi visszaosztásba
2026-12-23 · Pontosítva 2026-12-24 · Sprintkövetelmény · [WS07](05_SPRINTEK.md#ws07) · [Coin ECO-R005](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/research/hu/2026-12-23_onkentes_jutalekfelajanlas.md)

Minden tárca semleges állapotból indul. A saját Profilban a **Visszaosztás** nézetből lehessen elolvasni, aláírni és közzétenni a részvételi nyilatkozatot. A közzététel a belépés feltétele. A pénzügyi műveletekhez és az egyenleg eléréséhez nincs szükség nyilatkozatra.

**Nyilvános névvállalás.** A tulajdonos választhat, hogy a nyilatkozatot a tárcaazonosítójával vagy a tárcaazonosítója mellett a nevével együtt teszi közzé. Az alapbeállítás név nélküli. A „Nevemet is közzéteszem” lehetőség külön jóváhagyást igényel. A Wallet ne vegyen át automatikusan nevet a profilból. A név önkéntes megadása nem igazol személyazonosságot, és nem változtat a jogosultságon vagy az összegen.

A Wallet az aláírás előtt mutassa meg a nyilvános szöveget, a verziót, a tárcaazonosítót és a választás szerinti nevet. Jelezze, hogy a név és a tárca összekapcsolhatóvá válik, és a főkönyvi előzmény később is olvasható maradhat. Visszalépéskor ne történjen közzététel. Az aláírás terjedjen ki a névhasználati választásra és a megjelenített névre is. A nyilvános nyilatkozat ne tartalmazzon egyenleget, fizetési előzményeket vagy felajánlási beállításokat.

A Wallet csak igazolt közzététel után mutasson aktív részvételt. Csalás gyanúja miatt a közösség felülvizsgálhatja a részvételt. A kizárást a Wallet csak igazolt közösségi szavazási döntés alapján jelezze. A segélyszervezeteknek és a hálózatot fenntartó bányászoknak szóló felajánlás külön választható, egy évre szól. A lejárata önmagában nem szünteti meg a részvételt.

<a id="w05-5"></a>
### W05.5 – Közösségi vétó és kizárás a visszaosztásból

2026-12-24 · Sprintkövetelmény · [WS06](05_SPRINTEK.md#ws06) · [WS07](05_SPRINTEK.md#ws07) · [Coin S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-records)

A szokásfigyelő algoritmus jelzéséből lehessen megnyitni az érintett nyilatkozatot és az ügyet. Az előnézetben látszódjon a vizsgált időszak, a jelzés oka és az ellenőrizhető főkönyvi hivatkozás. A jelzés önmagában nem bizonyít csalást és nem számít szavazatnak. Az ügy megnyitásakor a kezdeményező ellenőrizze a célzott tárcát és írja alá a kérelmet. Az első érvényes, a gyanút megerősítő negatív szavazat főkönyvi rögzítésével a visszaosztási jogosultság ideiglenesen felfüggesztődik, az addigi pozitív voksok számától függetlenül. A [W05.7](#w05-7) szerinti óvási lehetőség ekkor jelenjen meg.

A szavazólap két egyértelmű választ adjon. **Negatív (−) – kizárás a visszaosztásból. Pozitív (+) – részvétel fenntartása.** A jogosult szavazó a kiválasztott álláspontot az ügyazonosítóval és az érintett tárcával együtt hagyja jóvá. A névjegy értékeléseitől elkülönítve mutassuk mindkét oldal érvényes szavazatszámát és százalékát, az összes érvényes voksot, az érintett válaszát és az ügy állapotát.

A szabályosan lezárt szavazásban a **negatív többlet** dönt. Ha több a negatív, mint a pozitív voks, a közösségi vétó kizárást eredményez. Pozitív többség vagy döntetlen mellett nincs kizárás. Nulla érvényes voksnál „Nincs érvényes szavazat” jelenjen meg százalékok nélkül. A szavazás lezárása előtt az arányok tájékoztató jellegűek.

Az elutasított indítvány lezárja az ügyet. Az elfogadott, végleges vétó a hatálybalépéstől csak a visszaosztást érinti. A saját egyenleg, küldés, fogadás és helyreállítás elérhető marad. Ugyanazon tárca helyreállítása vagy újra aláírt nyilatkozata nem írhatja felül az érvényes kizárást.

<a id="w05-6"></a>
### W05.6 – Egyéves felajánlás segélyszervezeteknek és bányászoknak

2026-12-24 · Sprintkövetelmény · [WS07](05_SPRINTEK.md#ws07) · [WS08](05_SPRINTEK.md#ws08) · [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-settlement)

A résztvevő a teljes járandóságát megtarthatja, vagy egyéves felajánlást tehet. A választható arány **25%, 50%, 75% vagy 100%**. Az alap a ténylegesen neki járó közösségi visszaosztás. A választott százalék az összes kedvezményezettre együtt vonatkozik.

- **Hitelesített segélyszervezet** – a cím és az ellenőrzött névjegy alapján, a [W06.1](#w06-1) szerinti címellenőrzéssel.
- **A hálózatot fenntartó bányászok** – a rendszer által igazolt bányászati kedvezményezett megjelölésével. A bányászok kiválasztása és a köztük történő felosztás szabálya nyitott. A támogatás külön tétel az alapjutalomtól és az üzemeltetési díjtól.

Az előnézetben látszódjon a kedvezményezett típusa és azonosítója, a teljes arány, az esetleges megosztás, a saját rész, a kezdet és a lejárat. A felajánló a nyilatkozattól függetlenül, külön jóváhagyással adhat meg nyilvános nevet. Alapból név nélkül szerepel. A Wallet sem a profilból, sem a nyilatkozatból nem emel át nevet. A név a tárcához kapcsolható és a főkönyvben megmaradhat. A tulajdonos az előnézet tartalmát írja alá. A rendelkezés lejárta önmagában nem szünteti meg a részvételt.

<a id="w05-7"></a>
### W05.7 – Belső üzenetek, nyilvános óvás és visszamenőleges jóváírás

2026-12-24 · Sprintkövetelmény · [WS06](05_SPRINTEK.md#ws06) · [WS07](05_SPRINTEK.md#ws07) · [WS08](05_SPRINTEK.md#ws08)

1. **Értesítés.** A Wallet belső üzenetében az érintett az ügyet, az okot, a hatály kezdetét és az elérhető műveleteket lássa. A „Megnyitás” az igazolt ügyhöz vezessen. A felfüggesztés kizárólag a közösségi visszaosztást érinti. A tárca egyenlege, fizetései és helyreállítása elérhetők maradnak.
2. **Nyilvános óvás.** Az érintett az ügyből indíthassa az „Óvás benyújtása” műveletet. Írhasson indoklást és csatolhasson főkönyvi hivatkozásokat. Az előnézet figyelmeztessen a tartós nyilvánosságra. Külön jóváhagyás után a tárca aláírja és az ügyhöz kapcsolva közzéteszi a szöveget a főkönyvön. A privát értesítést és a személyes pénzügyi kimutatást ne másolja át. Megszakításkor ne küldjön semmit.
3. **Újraértékelés.** Érdemi óvás esetén a korábbi szavazó lássa az óvást és saját korábbi voksát. Megtarthatja a voksát vagy új aláírással módosíthatja. Az eredeti szavazat az előzményben marad, az összesítésben csak az utolsó érvényes változat szerepel. Az óvás benyújtása és az elfogadása két külön esemény.
4. **Jóváírás.** Elfogadott óváskor az ügyhöz tartozó felfüggesztés megszűnik. A Wallet az eredeti időszakokra bontva mutassa a visszamenőleg járó jutalékot és a jóváírás nyugtáját. A még függő összeget ne mutassa elkölthetőként.

<a id="w06"></a>
## W06 – Segélyezés és hitelesítés
- ALAP: önkéntes adományozás, nincs automatikus külön jutalom vagy kiváltság; egységes gazdasági feltételek.
- ELVETETT (W06.1): külön hálózati segélykérői és szervezeti katalógus, kereshető kampányadatbázis, elkülönített támogatástörténet és beszámoló-adathalmaz. A W03 szerinti egységes nyilvános profil megmarad.
- NYITOTT: a W03 szerinti nyilvános profil személyes adatainak köre, tárolási helye, tulajdonosi hozzájárulás és szerepköri bizonyítékok.

<a id="w06-1"></a>
### W06.1 – Adományozás közvetlen tárcacímre, külső webes tájékoztatással
2026-12-15 · ACCEPTED (tervezési követelmény) · Forrás: projektgazdai döntés.

- A segélyszervezeteknek erősen ajánlott megadniuk UCSN-tárcacímüket az utalási információk között a weboldalukon és más saját nyilvános felületeiken ([W03.21](#w03-21)). Bárki utalhat erre a címre az egységes gazdasági feltételek szerint (M01). A szervezet a saját felületein közölheti az adomány célját, leírását és a beszámolókat. Saját weboldal nélkül a hivatalos nyilvántartási adatlap is elegendő a névjegy forrásaként ([W03.22](#w03-22)).
- A küldő a címzett tárcacímét beírja vagy beilleszti a saját UCSN-Wallet alkalmazásába. Az Infó lekérés gomb megnyomásakor a tárca a W03.9 szerint közvetlenül a címzettől kéri be és válasz esetén jeleníti meg a W03 névjegykártyát, beleértve a választott nyilvános státuszt és adatokat, kapcsolt forrásokat, az adatok közösségi hitelesítését és a külön bizalmi indexet, ha rendelkezésre állnak. A címzett adatai így a meglévő cím alapú funkcióval ellenőrizhetők; nincs szükség önálló segélyezési menüre vagy hálózati böngészhető katalógusra. A W03.11 alapján a gráfban közzétett profil a címzett offline állapotában is lekérdezhető.
- A támogatás normál UCSN-utalás, nem külön tranzakciótípus; a címzettnek nem kell fogadási műveletet kezdeményeznie (W04.3). Nincs automatikus külön jutalom vagy kiváltság, új konszenzus-adatmező vagy segélyezési adatbázis. A szokásos tranzakciós előzmények megmaradnak.
- Külső szolgáltatások önállóan tájékoztathatnak vagy listázhatnak nyilvános tárcacímeket; esetleges későbbi API-kapcsolat a W09.1 / POST-R001 szerint opcionális, az alapműködéshez nem szükséges.

<a id="w07"></a>
## W07 – Beállítások és automatizálás
- ÖTLET: alapértelmezett jutalékválasztás, címjegyzék, értesítések, időzített vagy ismétlődő tulajdonosi utalások, jóváhagyási és visszavonási lehetőség.
- NYITOTT: offline alkalmazás esetén időzítés, aláírás és végrehajtási feltételek; nincs külső rendelkezési jog.

<a id="w08"></a>
## W08 – Felület, platformok és modulok
- ÖTLET: mobil (iOS, Android) és asztali (macOS, Windows, Linux) célplatformok; végleges platformlista és sorrend nyitott.
- ÖTLET: meglévő nyílt forrású tárcafelület és kulcskezelés adaptációja; saját UCSN-adapter és közös SDK/API.
- ÖTLET: fejlesztői/diagnosztikai tárca külön szerepben; hálózati állapot és bizonyíték ellenőrzése.

<a id="w08-1"></a>
### W08.1 – Meglévő tárcából kiinduló tervezés
2026-12-15 · ACCEPTED (tervezési irány, nem végleges technológiai választás) · Forrás: projektgazdai döntés, hogy a tárca tervezése egy meglévő tárcából induljon ki.

- Nem tervezzük újra szükségtelenül az általános tárcafunkciókat és azok munkafolyamatait. Meglévő nyílt forrású tárca szolgáljon kiindulási alapul; felmérjük, mely elemek tarthatók meg vagy adaptálhatók, és melyek igényelnek UCSN-specifikus fejlesztést.
- ÖTLET: a korábban első helyre sorolt Cake Wallet legyen az első tervezési és kompatibilitási vizsgálati referencia (lásd [technológiai jelöltek](02_TECHNOLOGIAI_JELOLTEK.md)). Ez nem végleges kiválasztás.
- A meglévő funkciókhoz illesszük a W03 szerinti egységes tárcaprofilt, fogadói névjegyet, adathitelesítést és bizalmi indexet, valamint az UCSN gazdasági és segélyezési funkcióit.
- A kód tényleges újrahasználatát a licenc, biztonság, karbantarthatóság és hálózati kompatibilitás vizsgálata előzi meg. A dokumentációs szakaszban továbbra sincs fork vagy implementáció; a fejlesztés megkezdése külön egyeztetendő.

<a id="w08-2"></a>
### W08.2 – Cake Wallet elsődleges alap és Apple-kiadás
2026-12-15 · ACCEPTED (kiválasztási és munkaszervezési irány, nem igazolt kompatibilitás vagy kész kiadás) · Forrás: projektgazdai jóváhagyás a [W-R001 vizsgálat](04_TOEBBPLATFORMOS_TARCAALAP_VIZSGALAT.md) eredményére és jelzett Apple-kiadási lehetőségére.

- A Cake Wallet az UCSN-Wallet elsődleges kiindulási alapja a kompatibilitási és licencvizsgálat feltételével; Stack Wallet tartalékjelölt, Coin Wallet harmadik alternatíva.
- Cél a közös kódbázis és az iOS, Android, macOS, Windows, Linux lefedettség. A végleges upstream verziót, a ténylegesen átvehető kódot és a kiadási sorrendet a W-R001 mérési kapu után határozzuk meg.
- A projektgazda jelezte, hogy az Apple-platformokra történő kiadást maga is meg tudja valósítani. Ez későbbi munkaszervezési lehetőség, nem megtörtént kiadás, aláírás vagy jóváhagyás.
- A dokumentációs szakasz egyelőre nem változik: nincs fork vagy alkalmazásimplementáció; a fejlesztés indítása és a tényleges platformkiadás külön egyeztetendő.

<a id="w08-3"></a>
### W08.3 – A Cake Wallet alapváltozata és az első közös próba

2026-12-15 · ACCEPTED · Projektgazdai döntés · [WQ04](06_KERDESEK.md#wq04) · [Cake Wallet integrációs sprint](07_CAKE_INTEGRACIOS_SPRINT.md)

- Az első tesztkiadás [tíz funkcióját](07_CAKE_INTEGRACIOS_SPRINT.md#scope) egy közös Cake Wallet alapba integráljuk. Az időzített és ismétlődő utalások, valamint a külső szolgáltatói API-k későbbre maradnak.
- Először az integrációs sprintet dokumentáljuk. Amint az alapváltozat elkészül, [bekötjük az UCSN-Coin tesztkörnyezetébe](07_CAKE_INTEGRACIOS_SPRINT.md#coin). A közös próba megelőzi a külső tesztkiadást.
- A W08.2 szerinti verzió- és kompatibilitásvizsgálat nyitott. A részletes műszaki terv javaslat. A dokumentálás nem indít forkot, fejlesztést vagy tesztfutást.

<a id="w08-4"></a>
### W08.4 – A párhuzamos fejlesztés indítása

2026-12-15 · ACCEPTED · [Első helyi fizetési próba](09_HELYI_FIZETESI_PROBA.md)

A projektgazda engedélyezte a Wallet fejlesztését a Coin hálózattal párhuzamosan. A helyi próba elkülönített tesztadatokat használ. A Coin kódját és sprintjeit a Wallet fejlesztése nem módosítja. Ez felváltja a W08.1–W08.3 korábbi, kizárólag dokumentációra vonatkozó szakaszát. A külső kiadásról külön döntünk.

<a id="w08-5"></a>
### W08.5 – Magyar és angol felület a kiadásban

2026-12-17 · Elfogadott kiadási követelmény. Az UCSN saját képernyői és a Cake-ben megjelenő UCSN-menüpontok magyarul és angolul is elérhetők. A feliratok, állapotok, megerősítések és hibaüzenetek a Cake-ben kiválasztott nyelvet követik.

A kiadás előtt mindkét nyelven végig kell járni a létrehozást, feloldást, tárcaváltást, zárolást, mentést és visszaállítást, beleértve a hibás jelmondat visszajelzését. Nyelvváltáskor a tárcaazonosítók és a mentés tartalma változatlan marad. A jelenlegi WS03 próbaképernyő saját feliratai magyarok.

<a id="w09"></a>
## W09 – Későbbi integrációk
- HALASZTVA: külön logikai kommunikációs csatorna, láncon kívüli titkosított üzenetek, külön kommunikációs kulcsok.
- HALASZTVA: szolgáltatófüggetlen UCSN API/SDK, Revolut és más pénzügyi szolgáltatók, Open Banking és fiat/kripto átváltás (POST-R001). Nincs igazolt partnerkapcsolat vagy támogatás.

### W09.1 – Külső szolgáltatói API-k és interoperabilitás
2026-12-15 · ACCEPTED (architekturális bővíthetőségi követelmény) · Forrás: projektgazdai döntés a más szolgáltatók felé biztosítandó API-kapcsolatról; [POST-R001, 2.3](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/hu/2026-12-14_mukodokepes_verzio_utani_integraciok.md#provider-api-extensibility).

- Az UCSN-Wallet kialakítása tegye lehetővé külső szolgáltatók API-alapú, szolgáltatófüggetlen csatlakoztatását. A beépülő integráció opcionális; a tárca alapvető pénzügyi működése nem függhet külső szolgáltatótól.
- ÖTLET: közös, verziózott API/SDK és elkülönített szolgáltatói adapterek; kétirányú interoperabilitás (külső szolgáltatás elérése a tárcából, illetve külön jóváhagyott UCSN-funkciók elérése külső alkalmazásból). Példák: fizetési, banki, átváltási, kereskedői és könyvelési kapcsolatok; nincs igazolt partneri támogatás.
- A hozzáférés felhasználó által engedélyezett, célhoz kötött és visszavonható legyen; privát kulcs nem kerül ki a tárcából, a külső szolgáltató nem kap önálló rendelkezési vagy konszenzusjogot. Tranzakcióhoz tulajdonosi jóváhagyás vagy korábban kifejezetten engedélyezett, korlátozott tulajdonosi automatizálás szükséges.
- NYITOTT: API-szerződés, hitelesítés, jogosultságok, adatvédelem, naplózás, szolgáltatói adapterek, szabályozási feltételek és partneri API-k. A bővíthetőség tervezési elv; a konkrét szolgáltatói integrációk fejlesztése a POST-R001 szerint a működőképes alapverzió utánra halasztott.

## Irányadó források
- [UCSN-Coin aktuális forrástérkép](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/hu/09_AKTUALIS_FORRASOK.md)
- [Gazdasági konszenzusok](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/decisions/hu/2026-12-05_GAZDASAGI_KONSZENZUSOK.md)
- [M01–M10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/hu/2026-12-07_matematikai_gazdasagi_koncepcio.md)
- [POST-R001](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/research/hu/2026-12-14_mukodokepes_verzio_utani_integraciok.md)
