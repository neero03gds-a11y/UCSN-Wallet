# A kétgépes teszthálózat és a mérés megismétlése

2026. december 22. · Elkülönített S05 labor, szintetikus adatokkal. A [kétblokkos jegyzőkönyv](../2026-12-22-lan.json) az asztali munkamenethez tartozik. A [mérési jegyzőkönyv](../2026-12-22-timing.json) külön hálózatokat összegez. A méréseket külön kell értelmezni, az egyenlegek nem adhatók össze.

## December 22-i frissítés a titkosított próbához

A [javítások mérése](../2026-12-22-halozat.md#javitasok) és a [frissített funkciólista](../../../../../docs/hu/FUNKCIOK.md) tartalmazza a jelenlegi működést. A lentebb leírt első futás a történeti összehasonlítást szolgálja. Új indításkor az alábbi változtatások érvényesek.

1. Mindkét gépen a [secure_link.py](secure_link.py) ugyanabban a könyvtárban legyen, mint a [nodes.py](nodes.py), illetve az időmérésnél a [bench.py](bench.py). A Coin rögzített Python-függőségei szükségesek. A Mac saját helyi címéhez 60 napos teszttanúsítvány készül. Az átjáró titkos kulcsa helyben marad, az ellenőrzött csatornán átadott profil csak a nyilvános tanúsítványt tartalmazza. Hiányos, lejárt vagy más címhez tartozó helyi azonosságnál új, ellenőrzött beállítás szükséges.
2. A Mac által létrehozott `profile.json` kerül át a Windowsra az előre hitelesített SSH-kapcsolaton. A Windows csomópontjainak helyi közvetítője ellenőrzi a Mac tanúsítványát és TLS 1.3 kapcsolaton továbbít. A tárca konfigurációjába mindkét gépen a saját `wallet-profile.json` tartalma kerül a `profile` mezőbe. A visszacsatolási címek gépenként különböznek. Ezeket a profilokat tilos a nyilvános jegyzőkönyvhöz csatolni.
3. A [páros alkalmazást](../../desktop_pair/main.dart) a `--pair-test` argumentummal indítva helyi tesztjelmondat kell a létrehozáshoz és a folytatáshoz. A páros munkamenet külön tárat használ. Azonos, aláírt kérés ismételt cseréjét az átjáró elfogadja. Eltérő kérés nem cserélheti le ugyanazt a szerepet a futó próbában. A korábbi programok a régi végpontot tárolják, új kapcsolathoz friss kliens és profil kell.
4. A közvetlen névjegy külön TLS-azonosságot igényel. A fogadó saját gépén a `python3 -B secure_link.py "$APP_SUPPORT/s05-card-tls" "$LOCAL_IP"` parancs hozhatja létre a helyi tanúsítványt. Az APP_SUPPORT az adott alkalmazás saját adattára. A megosztott címhez csak a nyilvános tanúsítvány tartozik. A kiszolgálás tényleges lehetőségét az operációs rendszer engedélyei is befolyásolják.
5. Új időméréskor Macen a `keyring==25.7.0` csomag is kell. A `UCSN_WALLET_SHA` a fordításhoz használt teljes Wallet-azonosító. Az időmérő saját, helyi `.ucsn-s05-measure` könyvtárban tartja meg a futásokat. Windows alatt a DPAPI az adott felhasználóhoz kötve védi a feloldóadatot. A régi, ideiglenes mérőkönyvtárakra vonatkozó automatikus takarítást megszüntettük.
6. Az [átváltást ellenőrző eszköz](../../../keys/tool/check_fallback.dart) a december 22-i kétblokkos állapotra készült. A kulcskönyvtárból a `dart tool/check_fallback.dart "$S05"` paranccsal fut. Csak olvas, a valódi átjáró leállítása nélkül. A külön hálózatokon futtatott átutalások jegyzőkönyve a [mérési JSON](../2026-12-22-recovery-tls.json).

## Az első mérés eredeti elrendezése

### Felépítés

```text
Mac                                             Windows
S05 teszttárca                                  S05 teszttárca
       │                                               │
       ▼                                               │
LAN átjáró ◄──────────── helyi TCP ────────────────────┘
       ▲   ◄──────────── get, settle ───────────── V1 és V2
       │                                          külön adatbázisok
       ▼
V0 befogadó, blokképítő és szavazó ◄── olvasó
```

- V0, V1 és V2 a jelentésben használt gépszerepek. A protokoll a nyilvános tagkulcsok rendezett listáján indexel. Az asztali hálózaton a 2-es protokollindex felel meg V0-nak. Az olvasó ellenőrzi és tárolja az adatokat.
- A Windows mindkét szavazója kimenő kapcsolaton követi V0-t. Az átjáró a Mac helyi interfészén működik. A csomópontok saját kiszolgálói csak helyben érhetők el. A mérésben a Mac fogadó tárcája közvetlenül a helyi V0-t kérdezi. Az asztali próbában mindkét tárca az átjáróhoz fordult.
- A két gép ugyanazon az otthoni alhálózaton van. A forgalom az adott LAN-címek között zajlott. Az alapértelmezett átjáró azonos, külön IP-útválasztási ugrást nem igazoltunk. Az SSH a telepítés, az indítás, a tesztkonfiguráció és az eredménygyűjtés csatornája. A fizetés, a QR-tartalom, a nyugtalekérés és a csomóponti szinkron külön TCP-kapcsolatokon ment.
- A gateway ellenőrzi a forráscímet, a hálózatazonosítót és a megengedett műveleteket. Az S05 kliens ellenőrzi a tag aláírását és a kéréssel való egyezést. A labor TCP-kapcsolata titkosítatlan. Az IP-szűrés nem ad titkosságot. A tesztcélú kérelemcsere egyszer használatos, nyilvános tesztadatokkal működött. Az éles alkalmazáshoz hitelesített, titkosított szállítás is szükséges.
- Három szavazóból két külön aláírás szükséges. A foglalás, terhelés és jóváírás külön igazolásláncot alkot. A bizonyítékot adó tagok halmaza csomópontonként eltérhet. A végleges nyugta és a jóváírás azonosságát külön ellenőriztük.
- A két gép csak két független meghibásodási tartományt jelent. Egyik gép kiesését sem szabad automatikusan átvészeltnek tekinteni. A két Windows-szavazó együtt többséget alkot. A Mac a közös belépési pont. A teszt hálózati szakadását az iOS-próba másik, ideiglenes hálózatán idéztük elő.
- Az azonosítókat a kezdeti állapot, a tagság és a díjszabályok kötik össze. A munka profilja `q15-active48-v2-lab-v1`, az elszámolás `network-v2`. A két asztali blokk `aux` módban, a prototípus által készített szintetikus szülőbizonyítékkal épült. Az első fizetés és a visszautalás külön blokkot kapott. Egyetlen blokképítő volt, nem zajlott külső láncon végzett vagy párhuzamos bányászverseny.

## Megismételhető környezet

| Összetevő | Verzió |
|---|---|
| Wallet alapkód | `61d72c78b531cf9403beba63f1f02aa647309ffd` |
| [UCSN-Coin prototype](https://github.com/neero03gds-a11y/UCSN-Coin/commit/841bc6f863d05e21760c95f4684ae94d307d0dbb) | `841bc6f863d05e21760c95f4684ae94d307d0dbb` |
| [Mac asztali alkalmazás](https://github.com/neero03gds-a11y/UCSN-Wallet/commit/62b08ab5b503c86734e751162902ba06a3f05e81) | `62b08ab5b503c86734e751162902ba06a3f05e81` |
| [Windows asztali alkalmazás](https://github.com/neero03gds-a11y/UCSN-Wallet/commit/482334098fce66db0a37f494e069d9b64ded3fc9) | `482334098fce66db0a37f494e069d9b64ded3fc9` |
| Flutter és Dart | 3.41.9 és 3.11.5 |
| Python | Mac 3.14.6, Windows 3.12.10 |
| Coin-függőségek | networkx 3.4.2, cryptography 50.0.0 |

A két asztali commit között a Flutter indítófájljának kiválasztása változott a Windows-csomagoláshoz. A Wallet moduljai azonosak. A Mac-csomag az első futás sikeres macOS feladatából, a Windows-csomag a javított futásból származott. A csomaghash-ek és a futásazonosítók a [LAN-jegyzőkönyvben](../2026-12-22-lan.json) vannak. A tesztprogramok az alkalmazás mellett futnak. A pénzügyi kódot a méréshez nem módosítottuk.

### Az asztali munkamenet indítása

1. Mindkét gépen külön friss munkakönyvtárba kerüljön a rögzített Coin teljes forrása és a [nodes.py](nodes.py). A függőségeket virtuális Python-környezetben telepítsd a `simulations/computational/system_lab/requirements.txt` alapján. A futtatáshoz maradjanak bekapcsolva az állításellenőrzések.
2. Az `ucsn.py node key --dir` paranccsal hozz létre külön kulcsot a Macen `mac-v0` és `mac-reader`, Windows alatt `win-v1` és `win-v2` könyvtárban. Csak a kiírt nyilvános tagazonosítók kellenek. A kulcsadatbázis helyben marad.
3. Az asztali csomagok előállítását az adott commit `.github/workflows/s05-desktop-pair.yml` fájlja tartalmazza. A `--pair-test` argumentummal a két kliens új, egyszeri azonosítót készít. A saját alkalmazástámogatási könyvtáruk `s05-pair/ready.json` fájljában az `owner` nyilvános mezőt használjuk.
4. A `nodes.py init` után a két helyi IPv4-cím következik Mac, Windows sorrendben, majd V0, V1, V2, Mac owner, Windows owner. Azonos `lan.json` és `network.json` kell mindkét gépen. Induljon a `nodes.py mac`, majd a generált `profile.json` átadása után a `nodes.py windows`. A `nodes.py status` mindkét gépen két tagot és nulla magasságot kell mutasson.
5. Mindkét s05-pair mappába egyidejűleg kerüljön a saját nyilvános azonosítóról elnevezett JSON. A `profile` kulcs értéke a teljes belépési profil, a `partner` kulcsé a másik tárca nyilvános azonosítója. A program automatikusan végrehajtja a két rögzített tesztutalást. A `result.json` ellenőrzésekor egyezzen a saját kimenő és a másik bejövő azonosító.
6. A `nodes.py audit` ellenőrzi a két blokkot és a szavazatokat, lekéri az előzményeket és összeveti a nyugtákat. A [verify_pair.py](verify_pair.py) a konkrét, archivált munkamenet összevetését írja le. Az abban szereplő csomagazonosítók, hálózat és aláírók arra a futásra érvényesek. Új kulcsokkal más hálózat és más bizonyítékok jönnek létre.
7. Leállításhoz először a Windows, utána a Mac tesztkönyvtárában hozz létre üres `STOP` fájlt. A felügyelő csak a saját két gyermekfolyamatát állítja le. Az ablakok bezárása külön művelet. A munkameneti tárcák bezárásával megszűnik a tesztkulcsokhoz való hozzáférés.

### Időmérő hálózat

A [money.dart](money.dart) ugyanazt a Wallet-kódot tölti be mindkét gépen. A [bench.py](bench.py) minden futásra új kezdeti állapotot, csomópontokat és kulcsokat készít. A Windows a fizető, a Mac a fogadó. A két asztali ablak egyenlege ettől nem változik. A mérést a telefonos jóváhagyástól külön kezeljük.

- A Wallet `integration/cake/keys` könyvtárában futtasd a `flutter pub get --enforce-lockfile` parancsot. A kulcskönyvtárra mutató KEYS változóval a fordítás a mérőprogram könyvtárában `dart compile kernel -p "$KEYS/.dart_tool/package_config.json" money.dart -o money.dill`. A két gépen azonos kernel és azonos verziójú Dart VM szükséges. A kernel helyi forrásútvonalat tartalmazhat, ezért a nyilvános jegyzőkönyvben a lenyomata szerepel.
- Mindkét gépen a munkakönyvtárban legyen a `bench.py` és a `money.dill`. A Windows oldalon azonos könyvtárban érhető el a `dartvm.exe`, a Coin-könyvtár alapértelmezése `../S05`. A Macen a COIN változó mutat a Coin mappára, a DARTVM a Dart futtatóra. A Mac helyi `lan.json` fájljában a `mac` és `windows` értékek a két gép helyi címei.
- Az SSH változó az előre hitelesített SSH-kapcsolat parancsa, a TARGET a Windows mérőkönyvtárába lépő és ott a Coin virtuális környezetének Pythonjával a `-B bench.py win` programot futtató parancs. Ezeket a változókat és a hálózati címeket ne tárold Gitben. A Macen a Coin virtuális környezetében a `python -Bu bench.py mac` indítja a próbát.
- A teljes sikeres futás 16 blokkot vár, négy üzenettel és tizenkét fizetéssel. A közös jutalékot és a kedvezményes fizetést külön engedélyezi a kezdeti szabályzat. A fogadó nyitóegyenlege 100 000 atom. Minden megismételt beadás az eltárolt aláírást használja. A négy tag azonos állapota és mindkét irány tételes előzménye feltétel.
- A [summary.py](summary.py) újraszámolja a mellékelt mintákat és a díjakkal korrigált egyenlegeket. Üres kimeneti könyvtárból futtasd. A `sample-1.json` az iOS-szimulátorok mellett sikerült kör. Az ezt követő minták a szimulátorok leállása után készültek. A nyers időadatok mikroszekundumban, az összesítések ezredmásodpercben értendők.
- A [community_times.py](community_times.py) a KEYS, a Coin és a kimeneti JSON elérési útját kéri ebben a sorrendben. A helyi WS06 teszt ideiglenes másolatába időmérést tesz. A páros bolti próba parancsa a kulcskönyvtárból `dart tool/paired_checkout.dart "$COIN" paired.json 6`. A páros próba azonos kezdőidőt használ mindkét fizetőnél. Az időbe az útvonal kiválasztása, az aláírás és szükség esetén az új ajánlat is beleszámít.

A segédprogramok a futtatott tesztvezérlők rendezett változatai, újrafuttatást védő ellenőrzésekkel. A teljes aláírt csomagokat a csomópontokon ellenőriztük. A rövid nyilvános JSON az eredményeket rögzíti, önmagában nem tartalmaz minden aláírást az offline konszenzusellenőrzéshez.
