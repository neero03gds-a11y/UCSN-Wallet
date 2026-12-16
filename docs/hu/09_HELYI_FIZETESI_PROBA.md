# WS02 · Első helyi fizetési próba

2026-12-16 · [English](../en/09_LOCAL_PAYMENT_TRIAL.md) · [Döntés](01_OTLETJEGYZEK.md#w08-4) · [Sprint](05_SPRINTEK.md#ws02) · [Forráskód](../../integration/cake)

**A két teszttárca közötti utalás helyi eredménye egyezik a [Coin referenciaesetével](https://github.com/neero03gds-a11y/UCSN-Coin/blob/861e11966331caf6d7cc8c2d4c88b8dd1b0d323c/simulations/computational/system_lab/test_wallet_baseline.py).** Az első próba hitelesítő kód nélkül számolta ki az utalást. A következő változat nyilvános mintakulccsal készít HMAC-kódot. [UCSN-próbatárca](10_UCSN_PROBATARCA.md).

## Mit lát a tesztelő?

Az „UCSN • Helyi próba” képernyőn A és B között lehet váltani. Az induló összeg mindkét oldalon 0,90000000 UCSN. Az alapbeállítás 0,00100000 UCSN utalás, 0,50% jutalék és nulla külön üzemeltetési díj. Az „Előnézet” után a tesztelő jóváhagyhatja a foglalást, majd a másik tárcán is megfigyelheti a függő beérkezést. A „Jóváírás szimulálása” lépteti a helyi állapotot. Ez a gomb kizárólag tesztvezérlő. A normál utalás fogadójától nem kell jóváhagyás.

| 2. művelet, atomokban | A elkölthető | A foglalt | B elkölthető | B függő beérkezés |
|---|---:|---:|---:|---:|
| Indulás és előnézet | 90 000 000 | 0 | 90 000 000 | 0 |
| Foglalás | 89 899 500 | 100 500 | 90 000 000 | 100 000 |
| Jóváírás | 89 899 500 | 0 | 90 100 000 | 0 |
| Ismételt jóváírás, majd késői foglalási jelzés | 89 899 500 | 0 | 90 100 000 | 0 |

A Coin-próbából a nyitó és záró összegeket, a 100 000 atomos átutalást, az 500 atomos jutalékot és az egyszeri fogadói jóváírást vettük át. A köztes képernyőállapot és az ismételt jelzés helyi próba. A másik választható 0,25% csak tesztérték. Az alkalmazás itt nem dönt kedvezményről. Kilépéskor a memóriában tartott adatok törlődnek.

## Mi futott le?

- **IMPLEMENTED** · A [fizetési modell](../../integration/cake/lib/ucsn_lab/payment.dart) egész atomokkal számol. A [Cake-illesztés](../../integration/cake/lib/ucsn_lab/cake_balance.dart) a [v6.6.1](https://github.com/cake-tech/cake_wallet/tree/aca188cc41874c86157f5bfa88364626188861b5) eredeti `Money` és `Balance` típusait használja. Az összeg nyolc tizedesjegyig adható meg. A tesztképernyő nem fér hozzá a felhasználó tárcájához.
- **VERIFIED az első változaton** · Flutter 3.41.9, Dart 3.11.5, Linux x64. [8 modellteszt](../../integration/cake/test/payment_test.dart) és [5 felületi teszt](../../integration/cake/test/lab_page_test.dart) sikeres, a [GitHub gépén](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49666167904) megismételve. A Flutter statikus elemzője nem jelzett hibát. A tesztek lefedik a 64 bites előjeles határt, a 180 milliárdos referenciaértéket, a díj kerekítését, a fedezethiányt, a tárcaváltást, a többszörös jóváhagyást és az eltérő sorrendű eseményeket. A [közös fizetési próba](../../integration/cake/test/transfer_flow.dart) 360 × 740, 480 × 800 és 800 × 600 méretben ellenőrzi a visszalépést és az újbóli megnyitást is.
- **Forrásellenőrzés** · 15 forrásfájl azonosítóját összevetettük a Cake Git-fájával. A [helyi előkészítés](../../integration/cake/tool/prepare.py) SHA-256-tal ellenőrzi őket, és a teszthez 11 eredeti Dart-fájlt másol át a licenccel. A szűkített csomag az intl 0.20.2, a crypto 3.0.7 és a collection 1.19.1 csomagtári kiadását használja. A teljes Cake Git-függőségei külön ellenőrzést igényelnek.
- **[Teljes Linux-fordítás sikerült](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49638657002)** · Az eredeti Cake Wallet 6.6.1 kiadási változatából és az UCSN-menüs fejlesztői változatból is elkészült a `cake_wallet` futtatható fájl. A GitHub gépe a korábban helyben elakadt `zkool2` függőséget is letöltötte. A teljes futás 31 perc 26 másodpercig tartott. A CI csak a fordítást ellenőrizte, a teljes alkalmazás csomagjait nem őrizte meg.
- **Jelenlegi próbakód** · A Cake másolatában négy új Dart-fájl összesen 507 sor. A beállításokhoz 4 sor, az új tárcák listájához 5 sor került. A helyi tesztek és közös segédfájljaik 388 sort, a Cake saját környezetében futó próbák 342 sort tesznek ki. A fizikai sorszám az üres sorokat is tartalmazza. A fordítás, az önálló előnézet és az offline Coin-ellenőrzés segédprogramjai külön szerepelnek.
- **[Beállítások és alkalmazáson belüli próba](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49666167910)** · A kapcsoló nélküli és az engedélyezett menüt külön ellenőriztük. A natív Linux-alkalmazásban az engedélyezett menüből sikerült a próbautalás.

<a id="linux"></a>
## Linux x64 · ellenőrzések

**[Sikeres ablakpróba](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49639448669)** · 2026-12-15. A GitHub Ubuntu 24.04 gépén mind a 10 teszt sikerült. A Linux x64 csomag lefordult, és az alkalmazás ablaka megjelent a virtuális kijelzőn. A külön, helyben fordított csomagon kicsomagolás után ellenőriztük a fájlokat és a dinamikus függőségeket.

Az [önálló előnézet](../../.github/workflows/cake-preview.yml) a fizetési képernyőt egy ideiglenes Flutter-alkalmazásban futtatja. Ugyanazt a négy Dart-fájlt használja, mint a Cake menüjébe illesztett változat. Az előnézetben nincs kulcskezelés, hálózati kapcsolat vagy tartós tárolás. A kibővített tesztcsomag 8 modelltesztet, 6 felületi tesztet és 6 kérelemtesztet tartalmaz. Az ablakpróba külön azt vizsgálja, hogy a folyamat megjelenítette-e az első képkockát, és két másodperc múlva is fut-e.

A [teljes fordítás](../../.github/workflows/cake-linux.yml) külön GitHub Actions feladat. A [segédprogram](../../integration/cake/tool/linux-build.sh) a Cake v6.6.1 natív függőségeit a Cake saját csomagjából veszi át. A `linux-deps-amd64-final-c15939-f2a85d` csomagot SHA-256 azonosító rögzíti. A CI tesztértékekkel generálja a konfigurációt. Először az eredeti Cake kiadási változatát fordítja, majd siker esetén a tesztmenüvel kiegészített fejlesztői változatot. A beillesztett képernyő ellenőrzése a fordítást követi. A feladat egyik csomagot sem publikálja.

### Beállítások és visszalépés

A [javított futás](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49666167910) három külön ellenőrzést végzett a teljes Cake-forrásból. A [tesztadatok](../../integration/cake/checks/settings_flow.dart) a tárca nevét és típusát helyettesítik. A képernyőt a Cake eredeti `NewSettingsPage` és `SettingsMainPage` elemei adják.

| Ellenőrzés | Eredmény |
|---|---|
| [Kapcsoló nélkül](../../integration/cake/checks/settings_test.dart) | Az eredeti beállítások betöltődtek. Sem az UCSN-menüpont, sem a próbaképernyő nem jelent meg. |
| Fejlesztői módban, `UCSN_LAB=true` | Az „UCSN • Helyi próba” megnyitotta az utalási képernyőt. A foglalás, a B tárca függő beérkezése és az egyszeri jóváírás egyezett a fenti táblázattal. |
| [Natív Linux-alkalmazás](../../integration/cake/checks/ucsn_linux_test.dart) | A Cake saját tesztindítója meghívta a főprogramot. A teszt a futó alkalmazásban közvetlenül nyitotta meg a Beállításokat, majd a menüpontra koppintott. Az utalás után A 0,89899500, B pedig 0,90100000 UCSN-t mutatott. Visszalépés és újranyitás után mindkét tárca ismét 0,90000000 UCSN-ről indult, üres előzményekkel. |

Az [első futás](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49661210772) rövid ablakban túl korán kereste az előzményeket. A javított teszt odagörget a sorhoz. A Cake eredeti grafikai lépése két régebbi üdvözlőképet kihagyott. A [fordítószkript](../../integration/cake/tool/linux-build.sh) most mindkét kép világos és sötét változatát előállítja és ellenőrzi a fejlesztői másolatban.

**Korlátok.** A teszt közvetlenül a Beállítások oldalra lépett. Az első indítás ellenőrzését [külön próba](#onboarding) végzi. A Linux-naplóban a `backgroundSyncComplete` hívásnál `MissingPluginException` jelent meg. A [flutter_daemon](https://github.com/MrCyjaneK/flutter_daemon/blob/c5c88188214f0c2773f238e612c9d8c661ec9880/lib/flutter_daemon.dart) kezeli és naplózza a hibát. A [csomagleírás](https://github.com/MrCyjaneK/flutter_daemon/blob/c5c88188214f0c2773f238e612c9d8c661ec9880/pubspec.yaml) asztali Linuxhoz nem jelöl külön megvalósítást. A háttérszinkron működése nyitott kérdés.

<a id="onboarding"></a>
### Első indítás új Cake-tárcával

2026-12-16 · WS02 · A [teszt](../../integration/cake/checks/ucsn_onboarding_test.dart) üres Linux-profilból indítja a Cake-et. Új, fedezet nélküli tárcát hoz létre, ellenőrzi a helyreállító szavakat, majd a főképernyőről a Beállításokon át próbálja megnyitni az UCSN-menüt. A sikerhez a fenti A → B próbautalás, a menü újbóli megnyitása és a visszatérés is szükséges. A végén ugyanannak a Cake-tárcának kell aktívnak lennie, változatlan nulla egyenleggel.

| Próba | Megfigyelés |
|---|---|
| [Első](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49675885293) és [második](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49680943019) Solana-futás | Megjelent a helyreállítási tájékoztató. Az első jelölőnégyzet beállítását még nem sikerült igazolni. |
| [Solana és Nano, telepített NetworkManagerrel](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49685394149) | Mindkét esetben sikerült bejelölni mindhárom négyzetet, megjeleníteni a szavakat és megnyitni az ellenőrző oldalt. A teszt a visszakérdezett szavak számánál állt meg. |
| [Javított teszt](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49690835956) | **VERIFIED** · A Solana- és a Nano-tárca is teljesítette mind a 15 ellenőrzési pontot, köztük két külön szópozíció ellenőrzését. |

A főképernyőről megnyitottuk a Beállításokat, ellenőriztük az új tárca nevét, majd az UCSN-menüben végrehajtottuk a helyi próbautalást. A szimulált A egyenlege 0,89899500 UCSN, B egyenlege 0,90100000 UCSN, a jutalék 0,00000500 UCSN volt. A próba újranyitása visszaállította a kezdőértékeket. A főképernyőre visszatérve mindkét futásban ugyanaz a Cake-tárca maradt aktív, nulla egyenleggel. A 13 helyi teszt és a három korábbi Cake-ellenőrzés is sikerült.

A [Cake ellenőrző kódja](https://github.com/cake-tech/cake_wallet/blob/aca188cc41874c86157f5bfa88364626188861b5/lib/view_model/wallet_seed_view_model.dart#L60-L90) a beállított szószám mellett a `CI_BUILD` kapcsolót is figyeli. A fejlesztői változat alapból nulla szót kér vissza. Külön Flutter-próbában a kiadási változat két kérdésével és bekapcsolt kapcsolóval a futás közbeni kiolvasás 0, a fordításkori kiolvasás 2 kérdést adott. Kikapcsolva mindkettő 0-t adott. A [javítás](https://github.com/neero03gds-a11y/UCSN-Wallet/commit/12d2a399604a975bc29b2af406e4cd5e435ee8b6) ezért fordításkor olvassa a kapcsolót.

A [futtató](../../integration/cake/tool/linux-build.sh) a két módosítást kizárólag az ideiglenes Cake-példányon végzi. A forrásfájlokat előtte ellenőrzi, kilépéskor visszaállítja, a külön profilt törli. A [naplószűrő](../../integration/cake/tool/onboarding_log.py) csak előre megadott ellenőrzési pontokat, hibakategóriákat és forráshelyeket enged át. A Cake saját hálózati szolgáltatásai elindulhatnak. Az UCSN-próba helyi tesztadatokat használ. A tárca visszaállítása, az UCSN-kulcskezelés, az aláírás és a Coin-kapcsolat külön ellenőrzést igényel.

<a id="setup"></a>
## Megismétlés tiszta munkakönyvtárból

Python 3.10+, Git és a fenti Flutter SDK szükséges. A parancsok a Wallet tároló gyökeréből indulnak. A letöltött függőségek helyi gyorsítótárával a `flutter pub get` parancsnál az `--offline` kapcsoló is használható.

```bash
cd integration/cake
git clone --branch v6.6.1 --depth 1 https://github.com/cake-tech/cake_wallet.git .cake/source
python3 tool/prepare.py .cake/source
flutter pub get --enforce-lockfile
flutter analyze --no-pub lib test
flutter test --no-pub -j 1 -r expanded
```

A fenti parancsok után Linuxon a következő két sorral indítható az önálló előnézet. A fordításhoz Clang, CMake, Ninja, pkg-config és a GTK 3 fejlesztői csomagja szükséges. A célmappa minden futáskor új legyen. A program indításához grafikus munkamenet kell.

```bash
bash tool/preview-linux.sh "$PWD/.cake/preview"
.cake/preview/build/linux/x64/release/bundle/ucsn_cake_lab
```

A következő opcionális lépés külön forrásmásolatot készít a Cake menüjének ellenőrzéséhez. A célmappa legyen új. Az előkészítő elutasítja a forrást, ha a 15 ellenőrzött fájl bármelyike eltér.

```bash
python3 tool/prepare.py .cake/source --stage .cake/debug-cake
```

A másolatban két meglévő fájl változik, a `lib/new-ui/pages/settings_page.dart` és a `lib/src/screens/new_wallet/new_wallet_type_page.dart`. Négy új Dart-fájl kerül a `lib/ucsn_lab` könyvtárba. A teljes Cake előkészítése után a másolat gyökerében a `flutter run --debug --dart-define=UCSN_LAB=true` engedélyezi a két belépési pontot. [UCSN-próbatárca](10_UCSN_PROBATARCA.md).

## A közös teszt feltételei

A [következő próbán](07_CAKE_INTEGRACIOS_SPRINT.md#coin) a tesztazonosítókat és a helyi eseményeket a hálózattól kapott, ellenőrizhető adatok váltják fel. Ehhez a [WQ07](06_KERDESEK.md#wq07) cím- és aláírási mintái, a [WQ06](06_KERDESEK.md#wq06) verziózott műveletei, az eszközön végzett aláírás és a [WQ10](06_KERDESEK.md#wq10) szerinti újracsatlakozás szükséges. A teszttárcák közötti váltás még nem jelent valódi tárcalétrehozást vagy kulcs-helyreállítást. A megosztott jutalék, a profil és a közösségi funkciók külön fejlesztési feladatok.
