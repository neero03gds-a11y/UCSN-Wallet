# WS03 · Közös Cake-felület és otthoni tesztcsomagok

[English](../en/12_CAKE_TRIAL_PACKAGES.md) · [WS03 tárcakezelés](11_TARTOS_PROBATARCAK.md) · [Csomagoló](../../integration/cake/tool/build_trial.py)

## Elfogadott felületi irány

A macOS-, iOS- és Windows-verzió a Cake Wallet megjelenését, beállított témáját, tipográfiáját és navigációját követi. Az UCSN a saját adatait és műveleteit adja hozzá. Az UCSN érmét az eredeti [réz–cián ikon](../images/UCSN-Coin_rez-cian.png) azonosítja. A gombok, hátterek és állapotjelzések színeit a Cake témája adja.

| Hely a Cake-ben | UCSN-adat vagy művelet | Viselkedés |
| --- | --- | --- |
| Beállítások, a megnyitott tárca szakasza | UCSN • Tartós próbatárcák | A Cake saját beállítássora nyitja. A visszalépés ugyanoda vezet. |
| Üres tárcatár | Létrehozás vagy titkosított mentés visszaállítása | A megfelelő művelet gombját és jelmondatmezőit mutatja. Sikert csak ellenőrzött mentés után jelez. |
| Feloldott tárcatár | Aktív tárca, helyi azonosító, váltás, próbaaláírás | Mindig a kiválasztott tárca adatai látszanak. A próbaazonosító helyi használata egyértelmű. |
| Mentés és zárolás | Az összes próbatárca mentése az aktív választással | Bezárás után a jelmondat újbóli megadása szükséges. |
| Későbbi Coin-integráció | Egyenleg, előzmények, küldés, fogadás, saját profil | A megfelelő meglévő Cake-nézethez illesztjük a WS04–WS07 munkájában. A hiányzó hálózati adat nem jelenhet meg tényleges egyenlegként. |

A beállítássor és a fő művelet már Cake-komponenst használ. A további mezők, értesítések és a keskeny, illetve széles elrendezések vizuális ellenőrzése a csomagpróbához tartozik.

A WS03 belső próbaképernyőjének feliratai jelenleg magyarok. A kiadás feltétele, hogy az UCSN a Cake-ben kiválasztott magyar vagy angol nyelven jelenítse meg a saját felületét, a hibaüzenetekkel együtt. A kiadási próba mindkét nyelven végigjárja a mentést és a visszaállítást. [W08.5 – Kétnyelvű kiadás](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/main/docs/hu/01_OTLETJEGYZEK.md#w08-5)

## Belső csomagok Codi próbájához

| Cél | Kimenet és használat |
| --- | --- |
| Windows x64 | ZIP a teljes Release könyvtárral. A gépen a teljes archívumot ki kell bontani, majd a manifestben megnevezett EXE-t elindítani. A Visual C++ futtatókörnyezet legyen telepítve. |
| macOS, Apple silicon | ZIP a Release `.app` csomaggal. Kicsomagolás után külön macOS-tesztfelhasználó alatt indul. Megosztható, notarizált kiadás külön feladat. |
| iOS, Apple silicon Macen | ZIP a szimulátorhoz fordított `.app` csomaggal. A kicsomagolt alkalmazás új iPhone-szimulátorra telepíthető: `xcrun simctl install <UDID> Runner.app`. Fizikai iPhone-hoz külön, eszközre fordított és aláírt build kell. |

Mindhárom csomag ugyanazon Wallet-commitból, a rögzített Cake 6.6.1 és Flutter 3.41.9 használatával készül. A normál Cake belépési pontot indítják. Az `UCSN_WS03_TRIAL` fordítási kapcsoló teszi elérhetővé a próbatárca menüpontját. A csomagoló a ZIP mellé kiírja a platformot, a két forrásrevíziót és a SHA-256 ellenőrzőösszeget.

### Elkészítés

Külön, eldobható Cake-checkouton dolgozz. Az alap a `aca188cc41874c86157f5bfa88364626188861b5` commit. A Wallet repó gyökeréből a `python integration/cake/checks/full_ui/run.py stage --source <cake>` illeszti be a WS03-at. Készítsd elő a Cake célplatformhoz tartozó natív függőségeit és generált forrásait. Windows és iOS esetén a [teljes felületi próba](../../.github/workflows/ws03-cake-ui.yml) mutatja a bevált sorrendet. A `prepare_ios_runner.sh` kizárólag eldobható GitHub-gépre készült, más Xcode-telepítéseket töröl. Az otthoni Macen a Cake saját macOS/iOS előkészítését használd.

```text
python integration/cake/tool/build_trial.py windows-x64 --source <cake> --out <uj-kimenet>
python3 integration/cake/tool/build_trial.py macos-arm64 --source <cake> --out <uj-kimenet>
python3 integration/cake/tool/build_trial.py ios-simulator-arm64 --source <cake> --out <uj-kimenet>
```

A megfelelő sort a célhoz tartozó gépen futtasd. A csomagok a Cake alkalmazásazonosítóját öröklik. Csak elkülönített tesztfelhasználóban, illetve új szimulátoron indítsd őket, ahol nincs használatban másik Cake-tárca.

### Elfogadási próba az ünnepek között

1. Windows tiszta profilban hozz létre két próbatárcát. Rögzítsd mindkét helyi címet, ellenőrizd a próbaaláírásokat, majd a második tárcát kiválasztva készíts mentést.
2. Az iPhone-szimulátoron üres profilba állítsd vissza. Hasonlítsd össze mindkét címet, mindkét tárcával végezz próbaaláírást. Válts az elsőre, zárold, nyisd újra, és készíts új mentést.
3. Másik Windows-tesztprofilban állítsd vissza az iOS-mentést. Mindkét cím, mindkét próbaaláírás és az első tárca aktív állapota az ellenőrzés része.
4. A natív macOS-alkalmazásban külön is állítsd vissza az egyik mentést. Teljes kilépés és újraindítás után ellenőrizd a két címet, az aktív választást és a próbaaláírást. Világos és sötét Cake-témában, keskeny és széles ablakban is járd be a képernyőt.

Codi SSH-n át másolhatja a titkosított próbamentést és gyűjtheti a naplókat. Windows alatt a látható Cake-felületet a bejelentkezett tesztfelhasználó asztalán indítsd. A jegyzőkönyvbe a csomagazonosító, az utolsó elért képernyő és az ellenőrzések eredménye kerül. Jelmondat, kulcs és mentéstartalom nem szükséges hozzá.

### Letöltések és elvégzett próbák

| Platform | Tesztcsomag | Külön gépen elvégzett ellenőrzés |
| --- | --- | --- |
| Windows x64 | [ZIP](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/main/T%C3%A1rca%20protot%C3%ADpus/Windows) | [A kibontott program megnyitotta a Cake ablakát.](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49921499033/job/153861050290) |
| iPhone 16 Pro · iOS 18.5 | [ZIP](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/main/T%C3%A1rca%20protot%C3%ADpus/IOS) | [Üres szimulátorra telepítve elindult.](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49927902831/job/153930635407) |
| macOS 15 · Apple silicon | [ZIP](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/main/T%C3%A1rca%20protot%C3%ADpus/macOS) | [A kibontott Cake Wallet.app aláírása érvényes volt, és az alkalmazás ablaka megnyílt egy külön Macen.](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49937856513/job/153975829058) |

A platformmappákban a ZIP mellett megtalálható a hozzá tartozó ellenőrzőösszeg a `manifest.json` fájlban. A teljes Cake-felületen végzendő ünnepi Windows → iPhone-szimulátor → Windows mentési próba még hátravan.
