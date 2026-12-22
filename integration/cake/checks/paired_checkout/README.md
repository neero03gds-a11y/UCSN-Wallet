# Két küldő tárca egyidejű fizetése egy boltnak

2026. december 21-én két külön létrehozott próbahálózaton 12–12 fizetéspárt indítottunk. Mindkét tárca ugyanazt a fogadási QR-címet olvasta. A helyi tárca a bolt saját csomópontján 10 000 atomot, a távoli tárca egy másik befogadón keresztül 20 000 atomot küldött minden párban. A bolt mind a 48 tételhez ellenőrizte a véglegesítési bizonyítékot.

| Útvonal | Fizetés | Külön igazolt foglalás | Foglalás mediánja | Végleges jelzés mediánja | Végleges jelzés p95 | Friss ajánlat és aláírás kellett |
|---|---:|---:|---:|---:|---:|---:|
| Helyi küldő | 24 | 24/24 | 0,459 s | 1,003 s | 1,657 s | 2 |
| Távoli küldő | 24 | 24/24 | 1,785 s | 2,103 s | 2,343 s | 22 |

Az idő mindkét tárcánál ugyanakkor, a QR-cím szövegének feldolgozásakor indult. Tartalmazza a csomópontválasztást, a díjajánlatot, a tesztkulccsal történő aláírást, a helyi megbízásmentést és az esetleges új ajánlat engedélyezését. A végpont az az idő, amikor a bolt már ellenőrizte a beérkezett bizonyítékot. A p95 a legközelebbi felső rang alapján számított érték. A foglalási medián csak a véglegesítés előtt külön igazolt foglalásokra vonatkozik. A két első beadás közötti legnagyobb különbség 0,531 ms volt.

## Hálózat és ellenőrzés

Három önálló S05 v2 csomópont külön folyamattal és adatbázissal futott egy Linux-gépen. Mindkét küldő mindkét befogadót elérhette. A közeli kapcsolat beállított oda-vissza többletkésleltetése 4 ms, a távolié 188 ms volt, fele-fele arányban a kérés és válasz irányában. A távoli befogadó a bolttól 188 ms-os kapcsolaton volt elérhető. A harmadik szavazó a bolt oldalán volt. Ez a felállás a helyi útvonalnak kedvezhet, így a két oldal közötti időkülönbséghez a topológia és az újraaláírások eltérő száma is hozzájárulhat. A QR-cím a bolti csomópontot ajánlotta. A távoli küldő minden végleges fizetéshez a saját régiójához közeli, a bolthoz képest távoli csomópontot választotta.

Az első beadás előtt a küldők bevárták egymást, így első megbízásuk azonos végleges állapotra és következő magasságra szólt. A használt S05 fizetési módban a két külön megbízásból magasságonként egy került be. Az új kísérlet csak akkor indult, amikor a bolt és az eredeti befogadó is igazolta, hogy az előző megbízás kimaradt. A teszt a friss megbízást külön aláírta. Az éles felhasználó döntési ideje, a kamerás beolvasás és az iPhone rendszerértesítésének kézbesítése a mérésen kívül esik. A teszt az időzítést és a versenyhelyzetet vizsgálja, tartós párhuzamos terhelést vagy globális áteresztőképességet nem mér.

Mindkét futás végén a három csomópont azonos végleges állapotot, 24 egyedi bejövő tételt, **360 000 elkölthető atomot** és nulla függő jóváírást mutatott. A küldők egyenként 5 000 000 atomról indultak. Záró egyenlegük a helyi oldalon 4 879 340, a távoli oldalon 4 758 740 atom volt, foglalás nélkül. A végleges azonosítók ismételt beadása után az egyenleget és a teljes bejövő történetet is ellenőriztük.

## Újrafuttatás

A mérés a [rögzített Coin-verziót](https://github.com/neero03gds-a11y/UCSN-Coin/commit/fbb1ecef6ac47855f469be2dae627572f395dea7), annak Python-függőségeit és a tárca Flutter/Dart csomagjait használja. Az `integration/cake/keys` mappából:

```sh
dart tool/paired_checkout.dart /path/to/UCSN-Coin receipts.json 12
flutter test --dart-define=UCSN_COIN_ROOT=/path/to/UCSN-Coin test/paired_checkout_test.dart
```

[Nyers adatok, első futás](run-a.json) · [Nyers adatok, második futás](run-b.json) · [Mérőprogram](../../keys/tool/paired_checkout.dart)
