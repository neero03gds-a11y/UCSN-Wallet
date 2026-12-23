# UCSN-Wallet · Önálló sprintterv

[English](../en/05_SPRINTS.md) · [Wallet-kérdések](06_KERDESEK.md) · [Követelmények](01_OTLETJEGYZEK.md) · [Fejlesztési rend](03_FEJLESZTESI_REND.md) · [Jogosultságok](#eligibility)

2026-12-15 · A projektgazda által elfogadott WS01–WS10 munkaterv. A részfeladatok és lezárási próbák tervezési javaslatok. A helyi fejlesztés a hálózattal párhuzamosan megkezdődött.

**Aktív a [WS01](#ws01), a [WS02](#ws02), a [WS03](#ws03) és a [WS06](#ws06).** A követelmények és a függőségek első összerendelése elkészült. A [WQ01](06_KERDESEK.md#wq01) és a [WQ02](06_KERDESEK.md#wq02) lezárult. A négy nyilvános státusz közül egyszerre egy választható ([W03.16](01_OTLETJEGYZEK.md#w03-16)). Magánszemélynél a nyilvános profil önkéntes, adathitelesítés és bizalmi index nincs ([W03.17](01_OTLETJEGYZEK.md#w03-17)). A három szervezeti státusznál legalább egy ellenőrizhető nyilvános forrás kötelező ([W03.18](01_OTLETJEGYZEK.md#w03-18)). A vállalkozásoknál és segélyszervezeteknél az adószám és a nyilvántartási szám megadása az adott azonosító meglététől függ ([W03.19](01_OTLETJEGYZEK.md#w03-19)). Az állami névjegy adatai és a tárcacím hivatalos közzététele elfogadva ([W03.20](01_OTLETJEGYZEK.md#w03-20)). A vállalkozásoknak és segélyszervezeteknek erősen ajánlott a tárcacímet saját felületeiken feltüntetni ([W03.21](01_OTLETJEGYZEK.md#w03-21)). A segélyszervezeteknek elegendő a hivatalos nyilvántartási adatlapjukra hivatkozniuk ([W03.22](01_OTLETJEGYZEK.md#w03-22)). Az első kiadás a dokumentumokat kizárólag hivatkozással kapcsolja a névjegyhez ([W03.23](01_OTLETJEGYZEK.md#w03-23)). A nyilvános profil visszavonásáról döntés született ([W03.24](01_OTLETJEGYZEK.md#w03-24)). A tulajdonos maga jelzi a tevékenységváltást, ekkor mindkét értékelés újraindul ([W03.25](01_OTLETJEGYZEK.md#w03-25)). Az önkéntes kilépés után a tárca pénzügyi alapfunkciói megmaradnak ([W02.1](01_OTLETJEGYZEK.md#w02-1)). A gazdasági motor döntéseinek megjelenítését a [WQ26](06_KERDESEK.md#wq26) követi. A [WQ25](06_KERDESEK.md#wq25) lezárult. A részvételt, a visszavonást és a döntetlent a [W03.26](01_OTLETJEGYZEK.md#w03-26) szabályozza. A jogosultsági nézet a Coin módosítása nélkül tervezhető.

**[Cake Wallet integrációs sprint](07_CAKE_INTEGRACIOS_SPRINT.md)** · A [W-R002](08_CAKE_KOMPATIBILITAS.md) forrásvizsgálata elkészült. [UCSN-próbatárca](10_UCSN_PROBATARCA.md) · 20 sikeres teszt. A Wallet és a Coin pénzügyi kódja 18 helyi esetben egyezett. A működő csomóponttal közös próba nyitott.

| Sprint | Feladat | Állapot | Coin-függőség |
|---|---|---|---|
| [WS01](#ws01) | Követelmények és nyitott kérdések | Folyamatban | [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s01) · [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s05) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s10) |
| [WS02](#ws02) | Cake Wallet integrációs sprint és kompatibilitás | Fejlesztés folyamatban, helyi próba sikeres | [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s05) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s10) |
| [WS03](#ws03) | Tárcák és kulcsok kezelése | Tartós helyi próbatárcák ellenőrizve | [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s05) |
| [WS04](#ws04) | UCSN-kapcsolat és közös API | Tervezett | [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s01) · [S02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s02) · [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s05) |
| [WS05](#ws05) | Küldés, fogadás és fizetési kérelmek | Részben integrálva · lásd az alábbi funkciólistát | [S01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s01) · [S02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s02) · [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s05) · [S07](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s07) · [S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s08) |
| [WS06](#ws06) | Nyilvános profil és közösségi értékelés | Aktív | [S02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s02) · [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s05) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s10) |
| [WS07](#ws07) | Gazdasági adatok és jogosultságok | Saját gazdasági kimutatás integrálva a fejlesztői ágon | [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s05) · [S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s08) |
| [WS08](#ws08) | Fogadói értesítés és ütemezés | Az **Egyenleg és előzmények** nézetben a kapcsolati profil megadása és az első frissítés után a tárca automatikusan figyeli az igazolt foglalást és a végleges jóváírást. A jelzés összecsukott nézetben is látható. Szakadáskor az utolsó ismert állapotot jelöli, visszatéréskor frissíti az egyenleget és az előzményeket. Bezárt iOS-tárcához elkészült az [APNs-regisztráció és a saját közvetítő](../../integration/cake/push/README.md). A fizikai készülékes kézbesítés, az ütemezés és a visszavonás nyitott. [Fogadói szakadáspróba](../../integration/cake/keys/test/ws08_notice_test.dart) |
| [WS09](#ws09) | Biztonsági és platformpróbák | Tervezett | [S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s05) · [S06](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s06) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s10) |
| [WS10](#ws10) | Teszthálózati kiadás | Tervezett | [S06](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s06) · [S10](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#s10) |

<a id="wallet-tasks"></a>
## Nyitott tárcaoldali programozási feladatok

A Cake fejlesztői ág funkcióinak állása 2026. december 21-én.

| Sprint | Funkció | Mi van kész, és mit kell még megírni a Cake-ben? |
| --- | --- | --- |
| [WS05](#ws05) | Címzett QR-kódjának beolvasása | A saját cím QR-kódja megjeleníthető. A küldési képernyőn még be kell kötni a beolvasást, a cím ellenőrzését és a címzettmező kitöltését. |
| [WS08](#ws08) | Értesítések és ütemezés | Nyitott az UCSN-események értesítése, a tulajdonos által engedélyezett ütemezés és a visszavonás kezelése. Offline visszatéréskor és ismételt értesítéskor is egyszer teljesülhet a jóváhagyott művelet. |
| [WS05](#ws05) | 0,25%-os utalás | A Cake a gazdasági profilt támogató v2 hálózattól kéri a 25 bázispontos ajánlatot. A teljes terhelést és az átmeneti kizárást megjeleníti, majd aláírás előtt ellenőrzi a friss ajánlatot. [Próba a küldőfelülettől a végleges nyugtáig](../../integration/cake/keys/test/ws05_discount_test.dart) |
| [WS05](#ws05) | Rögzített 50/50-es fizetési kérelem | A fogadó aláírja és JSON-ként átadja a kérelmet. A fizető a saját profiljával ellenőrzi és jóváhagyja. A két tárca előzményeiben láthatók a jutalékrészek és a nettó jóváírás. [Két tárca hálózati próbája](../../integration/cake/keys/test/ws05_shared_test.dart) |
| [WS07](#ws07) | Saját gazdasági elszámolás | A Cake az egyenleggel azonos végleges blokkon ellenőrzi és megjeleníti a bejövő és kimenő referenciaforgalmat, a referenciaalapot, a jogosultságot, a hátralévő kizárást és a megszerzett, kifizetett, függő járandóságot. [Három utalás, két tárca](../../integration/cake/keys/test/ws07_economy_test.dart) |
| [WS06](#ws06) · [WS07](#ws07) · [WS08](#ws08) | ECO-R005 · 2026-12-24 | Nyitott fejlesztés. Nyilatkozat, értesítés, felfüggesztés, nyilvános óvás, közösségi vétó, kizárás, visszamenőleges jóváírás, egyéves felajánlás, névválasztás és [hálózati visszakeresés](#ws04). |

## Ellenőrzött kiindulópont

- Az [alapvizsgálat](04_TOEBBPLATFORMOS_TARCAALAP_VIZSGALAT.md) elkészült. A Cake Wallet az első jelölt. A licenc, a kompatibilitás és a platformonkénti működés igazolása a WS02 és WS09 feladata.
- A [Coin sprintnaplója](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/SPRINTS.md#sprint-status) szerint a vizsgált változatban az S02 aktív, az S01 nyitott. A [rendszercím](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/GENESIS_SYSTEM_ADDRESS.md), az [olvasó felzárkózása](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/READ_REPLICA_CATCHUP.md) és a [párhuzamos feldolgozás](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/PAYMENT_OVERLAP.md) laboreredményei a WS04–WS06 bemenetei. Az alkalmazáson belüli működést külön kell igazolni.
- A [W03.13](01_OTLETJEGYZEK.md#w03-13) rögzíti a szavazási feltételeket. A [Coin Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/docs/prototype/QUESTIONS.md#q52) még nyitottként tartja nyilván a jogosultságot. A [labor kódja](https://github.com/neero03gds-a11y/UCSN-Coin/blob/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7/simulations/computational/system_lab/system_address.py) tárcapáronként és típusonként kezeli a válaszokat. Az aktivitás és a teljesült utalás igazolását a [WQ15](06_KERDESEK.md#wq15) követi.

<a id="ws01"></a>
## WS01 · Követelmények és nyitott kérdések

[W01](01_OTLETJEGYZEK.md#w01) · [W03.13](01_OTLETJEGYZEK.md#w03-13) · [W03.14](01_OTLETJEGYZEK.md#w03-14) · [W03.15](01_OTLETJEGYZEK.md#w03-15) · [W03.16](01_OTLETJEGYZEK.md#w03-16) · [W03.17](01_OTLETJEGYZEK.md#w03-17) · [W03.18](01_OTLETJEGYZEK.md#w03-18) · [W03.19](01_OTLETJEGYZEK.md#w03-19) · [W03.20](01_OTLETJEGYZEK.md#w03-20) · [W03.21](01_OTLETJEGYZEK.md#w03-21) · [W03.22](01_OTLETJEGYZEK.md#w03-22) · [W03.23](01_OTLETJEGYZEK.md#w03-23) · [W03.24](01_OTLETJEGYZEK.md#w03-24) · [W03.25](01_OTLETJEGYZEK.md#w03-25) · [W03.26](01_OTLETJEGYZEK.md#w03-26) · [W04.6](01_OTLETJEGYZEK.md#w04-6) · [W05.1](01_OTLETJEGYZEK.md#w05-1) · [W08.2](01_OTLETJEGYZEK.md#w08-2) · [WQ01](06_KERDESEK.md#wq01) · [WQ02](06_KERDESEK.md#wq02) · [WQ03](06_KERDESEK.md#wq03) · [WQ04](06_KERDESEK.md#wq04) · [WQ18](06_KERDESEK.md#wq18) · [WQ25](06_KERDESEK.md#wq25) · [W02.1](01_OTLETJEGYZEK.md#w02-1) · [WQ26](06_KERDESEK.md#wq26)

Különítsük el az elfogadott elveket, a javaslatokat és a prototípus eredményeit. A [W08.3](01_OTLETJEGYZEK.md#w08-3) rögzíti az első tesztkiadás tíz funkcióját és a halasztott elemeket.

**Lezárás** — Minden tervezett funkcióhoz tartozik követelmény, felelős sprint és ellenőrzési feltétel. A projektgazda elfogadta az első kiadás határait. A nyitott függőségek a megfelelő sprinthez kerültek.

<a id="ws02"></a>
## WS02 · Cake Wallet integrációs sprint és kompatibilitás

[W-R002 · Részletes kompatibilitási vizsgálat](08_CAKE_KOMPATIBILITAS.md) · Az [S03](https://github.com/neero03gds-a11y/UCSN-Coin/blob/b6e68cb66ef62dbb63b06c3322ae79bf60ee1105/docs/prototype/SPRINTS.md) laborpróbái elkészültek. Az S01 fizetési értesítés és az alábbi közös próbák nyitottak.

[Cake Wallet integrációs sprint](07_CAKE_INTEGRACIOS_SPRINT.md) · [A tíz funkció](07_CAKE_INTEGRACIOS_SPRINT.md#scope) · [Közös próba a Coinnal](07_CAKE_INTEGRACIOS_SPRINT.md#coin)

[W08.1](01_OTLETJEGYZEK.md#w08-1) · [W08.2](01_OTLETJEGYZEK.md#w08-2) · [WQ05](06_KERDESEK.md#wq05) · [WQ06](06_KERDESEK.md#wq06)

A W-R001 felmérésből induljunk ki. Rögzítsük a vizsgált verziót, a licencfeltételeket, a függőségeket és a szükséges saját kódot. Először a címkezelést, aláírást és állapotlekérést vizsgáljuk. Akadálynál ugyanezekkel a szempontokkal mérjük a Stack Walletet, majd a Coin Walletet.

**Lezárás** — A vizsgálati jelentés megnevezi az újrahasználható részeket és a platformonkénti akadályokat. A végleges választást dokumentált kompatibilitási próba és külön döntés támasztja alá.

<a id="ws03"></a>
## WS03 · Tárcák és kulcsok kezelése

2026-12-16 · Két saját próbatárca mentése és helyreállítása Windows x64 → iPhone 16 Pro szimulátor → Windows x64 útvonalon sikerült. [Mérési eredmény](11_TARTOS_PROBATARCAK.md#windows-és-ios-közötti-helyreállítás).

2026-12-16 · [Tartós helyi próbatárcák ellenőrizve](11_TARTOS_PROBATARCAK.md) · Titkosított tárcatár, tárcaváltás, újranyitás, helyi próbaaláírás és mentésből visszaállítás második Linux-profilba ellenőrizve.

2026-12-16 · [UCSN-próbatárca](10_UCSN_PROBATARCA.md) · Két tárca helyi váltása és a hozzájuk tartozó tesztkulcsok kiválasztása ellenőrizve. A végleges címformátum és az eszközök közötti helyreállítás nincs lezárva.

[W01](01_OTLETJEGYZEK.md#w01) · [W02](01_OTLETJEGYZEK.md#w02) · [WQ07](06_KERDESEK.md#wq07) · [WQ08](06_KERDESEK.md#wq08) · [W02.1](01_OTLETJEGYZEK.md#w02-1) · [WQ26](06_KERDESEK.md#wq26)

Tervezzük meg a létrehozást, importálást, mentést, helyreállítást és a saját tárcák közötti váltást. Egyeztessük az azonosító, a címek és a kulcsok kapcsolatát a Coin specifikációjával.

**Lezárás** — Tesztkulcsokkal igazolt a visszaállítás új eszközön. Tárcaváltás után a kiválasztott tárca címei és adatai látszanak, és a megfelelő kulcs ír alá. Hibás mentésre egyértelmű hibajelzés érkezik.

**Önkéntes kilépés** — Próbáljuk ki nulla és pozitív egyenleggel. A tulajdonos döntése nélkül az üres tárca ne lépjen ki, a pozitív egyenleg pedig ne akadályozza a kilépést. Kilépés után tesztkulcsokkal ellenőrizzük a bent hagyott egyenleg elérhetőségét, egy beérkező utalás jóváírását, a küldést, a folyamatban lévő fizetés egyszeri teljesítését és a helyreállítást másik eszközön. A [WS07](#ws07) ellenőrizze a részvételi jogosultságok megszűnését és annak okát.

<a id="ws04"></a>
## WS04 · UCSN-kapcsolat és közös API

**ECO-R005 · 2026-12-24** – A [Coin S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-records) azonosítóival kérjük le a tárca aktuális részvételét és időrendi előzményeit, továbbá az egyedi nyilatkozatot, ügyet, felfüggesztést, óvást, szavazatváltozatot, döntést, visszamenőleges jóváírást, felajánlást és elszámolási nyugtát. Újratelepítéskor a hálózatról építsük vissza a nézetet. Sikertelen lekérdezésnél az utolsó igazolt állapot és időpont látszódjon, első lekérdezéskor az ismeretlen állapotot külön jelöljük.

[Közös próba a Coinnal](07_CAKE_INTEGRACIOS_SPRINT.md#coin) · Amint az alapváltozat elkészül, két teszttárcával ellenőrizzük a hálózati állapotot, az aláírt küldést, az egyszeri jóváírást és az újracsatlakozást.

[W02](01_OTLETJEGYZEK.md#w02) · [W03.12](01_OTLETJEGYZEK.md#w03-12) · [W04.6](01_OTLETJEGYZEK.md#w04-6) · [W05.3](01_OTLETJEGYZEK.md#w05-3) · [W09](01_OTLETJEGYZEK.md#w09) · [WQ09](06_KERDESEK.md#wq09) · [WQ10](06_KERDESEK.md#wq10) · [WQ24](06_KERDESEK.md#wq24)

Írjuk le a hálózat azonosítását, a rendszercím ellenőrzését, az állapotlekérést, a díjelőnézetet és az újracsatlakozást. Külön jelöljük a szimulált válaszokat és a működő node által adott válaszokat.

**Lezárás** — A kliens felismeri a hibás hálózatot, a rendszercímet kizárja a fizetési célok közül, és újracsatlakozáskor egyezteti a függő műveleteket. Az API verziója és a teszteredmény visszakereshető.

<a id="ws05"></a>
## WS05 · Küldés, fogadás és fizetési kérelmek

[W04.2](01_OTLETJEGYZEK.md#w04-2) · [W04.3](01_OTLETJEGYZEK.md#w04-3) · [W04.4](01_OTLETJEGYZEK.md#w04-4) · [W04.5](01_OTLETJEGYZEK.md#w04-5) · [W04.6](01_OTLETJEGYZEK.md#w04-6) · [WQ11](06_KERDESEK.md#wq11) · [WQ12](06_KERDESEK.md#wq12) · [WQ13](06_KERDESEK.md#wq13)

Cím vagy QR megadása után mutassuk az összeget, a jutalékot, az esetleges U díjat, a teljes terhelést és a nettó jóváírást. Az M01-utalás fogadói művelet nélkül érkezik. A Fogadás menü kizárólag megosztott jutalékú kérelmet indíthat, ha azt a hálózat támogatja.

**Lezárás** — A kérelem önmagában nem foglal fedezetet. Igazolt foglalás és indítás után egy fizetés egyszer teljesül. Újracsatlakozáskor a végleges jóváírás elsőbbséget élvez a késői értesítéssel szemben. Az ECO-R004 támogatását vagy hiányát külön dokumentáljuk.

<a id="ws06"></a>
## WS06 · Nyilvános profil és közösségi értékelés

**Közösségi vétó · [W05.5](01_OTLETJEGYZEK.md#w05-5) · 2026-12-24** – Az algoritmus jelzéséből nyíljon meg az indoklás és az ellenőrizhető eseménysor. Külön művelet legyen az indokolt kezdeményezés, az érintett válasza, a szavazat és a döntés megtekintése. Az aláírás előtt mutassuk meg a célzott nyilatkozatot és az ügyazonosítót. A névjegy bizalmi és adathitelesítési szavazatai nem számítanak bele. Próbáljuk ki az elutasított és az elfogadott indítványt, az ismételt beadást és a jogosulatlan szavazatot. A lezárt ügy döntése a nyugtáról újra megnyitható legyen.

**Szavazási próba (negatív / pozitív)** – Mutassuk a két arányt és a darabszámokat. 51/49 esetén a végleges döntés kizárás, 49/51 és 50/50 esetén nincs kizárás. A 0/0 eredmény értékelés nélkül marad. Ugyanazt a jelzést másodszor megnyitva ugyanahhoz az ügyhöz jussunk. A jelzés és az ideiglenes negatív többség nem aktiválhat vétót.

<a id="eco-r005-pairs"></a>
**Magáncímek közötti forgalom · [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-pairs)** – Az ügyben a vizsgált időszak és a két cím mellett külön sorban jelenjen meg, hogy A hányszor és összesen mennyit utalt B-nek, illetve B A-nak. A darabszámból a megfelelő végleges tételek nyíljanak meg. Az ismeretlen besorolás és a hiányos előzmény különüljön el a nulla teljesítéstől. A saját névjegyzékben szereplő név maradjon helyben. Próbáljuk ki az azonos összegű, eltérő ütemű példákat, az ismételt nyugtát és a függőből véglegessé váló fizetést. Az ügy megnyitása ne tegyen közzé teljes kapcsolati listát.

<a id="eco-r005-evidence"></a>
**Főkönyvi bizonyíték · [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-evidence)** – Aláírás előtt mutassuk meg a kifogást, az érintett tárcát, az időszakot, a szabály változatát és a nyugtából ellenőrizhető tranzakciókat. A nézet külön jelezze az adatok pótlását, az elutasítás okát vagy az igazolt mintát. Az „Igazolt minta” mellett szerepeljen, hogy a csalás kérdéséről a közösség dönt. Az érintett az óvásból ugyanazt az eseménysort láthassa. Újraküldéskor és elfogadott óvás után is az eredeti ügy nyíljon meg. Próbáljuk ki a valódi, de más tárcához tartozó hivatkozást és két vásárló szabályos bolti fizetését.

**Nyilvános óvás · [W05.7](01_OTLETJEGYZEK.md#w05-7)** – A felfüggesztett tárca az ügyazonosítóhoz kapcsolt üzenetben tehessen óvást. Az aláírt főkönyvi üzenet nyugtából visszakereshető legyen. Érdemi óvás után próbáljuk ki a saját szavazat megtartását és módosítását. A 3 negatív és 2 pozitív voksból egy negatív módosítása után 2 negatív és 3 pozitív legyen, összesen továbbra is 5.

2026-12-17 · A fejlesztői tárcából aláírt profilüzenetet és kétféle szavazatot lehet küldeni az S05 teszthálózatra. A [funkciólista és próbaútmutató](13_KOZOSSEGI_PROFIL.md) tartalmazza a jogosultságokat, az előzményeket és a kiadásig nyitott feladatokat.

[W03](01_OTLETJEGYZEK.md#w03) · [W03.7](01_OTLETJEGYZEK.md#w03-7) · [W03.8](01_OTLETJEGYZEK.md#w03-8) · [W03.9](01_OTLETJEGYZEK.md#w03-9) · [W03.10](01_OTLETJEGYZEK.md#w03-10) · [W03.11](01_OTLETJEGYZEK.md#w03-11) · [W03.12](01_OTLETJEGYZEK.md#w03-12) · [W03.13](01_OTLETJEGYZEK.md#w03-13) · [W03.14](01_OTLETJEGYZEK.md#w03-14) · [W03.15](01_OTLETJEGYZEK.md#w03-15) · [W03.16](01_OTLETJEGYZEK.md#w03-16) · [W03.17](01_OTLETJEGYZEK.md#w03-17) · [W03.18](01_OTLETJEGYZEK.md#w03-18) · [W03.19](01_OTLETJEGYZEK.md#w03-19) · [W03.20](01_OTLETJEGYZEK.md#w03-20) · [W03.21](01_OTLETJEGYZEK.md#w03-21) · [W03.22](01_OTLETJEGYZEK.md#w03-22) · [W03.23](01_OTLETJEGYZEK.md#w03-23) · [W03.24](01_OTLETJEGYZEK.md#w03-24) · [W03.25](01_OTLETJEGYZEK.md#w03-25) · [W03.26](01_OTLETJEGYZEK.md#w03-26) · [W05.1](01_OTLETJEGYZEK.md#w05-1) · [W06.1](01_OTLETJEGYZEK.md#w06-1) · [WQ14](06_KERDESEK.md#wq14) · [WQ15](06_KERDESEK.md#wq15) · [WQ16](06_KERDESEK.md#wq16) · [WQ25](06_KERDESEK.md#wq25)

A Profil menüből szerkeszthető névjegy közzétételi költségét a közzétevő viseli. A cím megadására az Infó lekérés gomb jelenik meg. A Vélemény alatt külön kezeljük az adategyezést és a bizalmat. Az adományozás normál utalás a szervezet által közzétett címre.

**Névjegy előnézete és jóváhagyása** — Első közzétételnél és frissítéskor is ellenőrizzük, hogy minden kitöltött nyilvános mező látható, mezőnkénti kapcsoló nincs, és a tulajdonos a saját közösségi értékeléseit nem szerkesztheti. A piszkozat mentése, az előnézet és a jóváhagyás megszakítása ne küldjön profilüzenetet. Jóváhagyás előtt jelenjen meg az adatköltség. A hálózati elfogadás után egy másik tárcából kérjük le a névjegyet, és vessük össze az előnézettel.

**Lezárás** — Próbáljuk ki a lekérést offline címzettel, hiányzó és frissített profillal. Ellenőrizzük mindkét jogosultságot, a darabszámokat, százalékokat, a nulla szavazatot és a korábbi válasz cseréjét. A tulajdonos nem írhatja át a közösségi eredményt. A korábbi névjegy legyen azonosítható és visszakereshető. Azonos tevékenységnél a hitelesíthető névjegy frissítésekor csak az adathitelesítést kell újrakezdeni. Ellenőrizzük, hogy a Profil pontosan a négy elfogadott státuszt kínálja, és az adathitelesítéshez nem kér külön státuszt.

**Magánszemély és státuszváltás** — Nyilvános profil nélkül is működjön a küldés és a beérkező utalás jóváírása. Váltsunk korábban értékelt vállalkozásról Magánszemélyre. A szerkesztőben egyszerre egy státusz legyen kijelölve. A nyilvános névjegy csak közzétételkor változzon. Ezután a névjegyen és a Saját Profilban se jelenjen meg adathitelesítés, bizalmi index vagy szavazatszám. A „Vélemény” gomb teljesült utalás és újraszinkronizálás után is maradjon rejtve. A korábbi szervezeti szavazatok maradjanak meg. Visszaváltáskor az adathitelesítés induljon újra.

**Magánszemély mint szavazó** — Egy magánszemély teljesült utalás után értékelhesse a támogatott segélyszervezet megbízhatóságát. Ugyanez az utalás ne tegye értékelhetővé a magánszemélyt.

**Források ellenőrzése** — Forrás nélkül egyik szervezeti státuszú névjegyet se lehessen közzétenni. Magánszemélynél ne legyen ilyen feltétel. Próbáljuk ki a hivatalos cégadatlapot és a saját weboldalt külön-külön, majd együtt. A küldő mindkét linket meg tudja nyitni, és a hivatkozásoktól a névjegy még nem kap hitelesített jelzést. Egy link cseréjének közzététele után az adathitelesítés induljon újra, a bizalmi index maradjon meg.

**Dokumentumhivatkozások** — A szerkesztőben lehessen hivatkozást megadni, fájlt csatolni ne. Ellenőrizzük, hogy a közzétett profilüzenetben a névjegy és a hivatkozás szerepel, a fájl tartalma kimarad. A címzett tárcájának kikapcsolása után kérjük le a névjegyet, és nyissuk meg róla a dokumentumot. A külső forrás kiesésekor a névjegy maradjon olvasható. A link cseréjének közzététele után a korábbi névjegyen a régi, az aktuálison az új hivatkozás szerepeljen.

**Profil visszavonása** — Tegyünk közzé egy névjegyet, majd kérjük le a küldő tárcájával. Ellenőrizzük, hogy a tulajdonos visszavonáskor új, aláírt rendszerüzenetet küld a gráfba. Az elfogadott visszavonás után az Infó lekérés eredménye „Nyilvános profil visszavonva” legyen offline címzettnél, újraszinkronizáláskor és egy régi válasz késői beérkezésekor is. A korábbi névjegy csak előzményként jelenjen meg. Soha nem publikált profil és sikertelen lekérés esetén ne jelenjen meg a visszavonási üzenet.

Ellenőrizzük a korábbi bizalmi értékelések megőrzését. Próbáljuk ki a küldést, a beérkező utalás jóváírását és egy korábban indított fizetés teljesítését ugyanazzal a tárcacímmel.

**Teljes tevékenységváltás** — Ugyanazon a címen próbáljuk ki a tulajdonos két választását. Először frissítse a meglévő névjegyét, majd állítson be új tevékenységet, és ismét adja meg a státusz szerinti adatokat és forrásokat. Az előbbinél a bizalmi index maradjon meg. Az utóbbinál mindkét összesítés induljon „Nincs értékelés” állapotból. Visszavonás utáni közzétételnél és újraszinkronizáláskor se kerüljenek át régi szavazatok az új tevékenységhez. A korábbi névjegy és értékelései maradjanak visszakereshetők. Ellenőrizzük, hogy az adathitelesítési szavazat önmagában nem módosítja a bizalmi indexet és fordítva.

**Szavazás és visszavonás** — Mindkét értékelést próbáljuk ki külön. Az első támogató szavazatnál 1/1 jelenjen meg. Egy ellenző szavazattal az adathitelesítésnél nincs többség, a bizalmi értékelésnél 50% az eredmény. Az ellenző szavazat visszavonása után 1/1, az utolsó voks visszavonása után 0 és „Nincs értékelés” jelenjen meg százalék nélkül. Az egyik szavazás változtatása ne érintse a másikat. Újraszinkronizáláskor a visszavont szavazat ne kerüljön vissza.

**Utalástól független váltás** — Ellenőrizzük, hogy az új tevékenység utalás nélkül is közzétehető. Ha a két tárca között kizárólag a váltás előtt teljesült utalás, az egyébként jogosult fél újra szavazhasson. Csak az új szavazata számítson. Ha a két tárca között még soha nem teljesült utalás, a [W03.13](01_OTLETJEGYZEK.md#w03-13) szerinti bizalmi szavazás maradjon elérhetetlen.

**Segélyszervezet saját weboldal nélkül** — Adjuk meg az előírt azonosítókat és egyetlen forrásként a szervezet hivatalos, nyilvános nyilvántartási adatlapját. A névjegy legyen közzétehető. A küldő nyithassa meg az adatlapot, és a jogosult résztvevők szavazhassanak az adatok egyezéséről. A link önmagában ne adjon hitelesített jelzést. Az egyetlen forrás eltávolítása után az új változat közzétételéhez ismét kérjen forrást a tárca.

**Ajánlott címközlés** — Vállalkozásnál és segélyszervezetnél is próbáljuk ki, ha a saját weboldal az egyetlen ellenőrizhető forrás, és az adatok ellenőrizhetők, de a cím nincs feltüntetve. A névjegy közzététele és az adathitelesítési szavazás maradjon elérhető. Ismételjük meg a próbát a weboldalon vagy más saját nyilvános felületen feltüntetett címmel. Ettől a névjegy nem kap automatikusan hitelesített jelzést.

**Állami névjegy** — Ellenőrizzük külön az ország hivatalos nevét, az eljáró állami intézmény nevét és a hivatalos hivatkozást. Ha van intézményi azonosító, kérjük be. Ha nincs, az üres mező ne akadályozza a közzétételt. A névjegyről nyissuk meg a hivatalos oldalt. Próbáljuk ki az egyező, az eltérő és a hiányzó UCSN-címet, valamint az elérhetetlen oldalt. Csak az egyező cím teljesíti a címfeltételt. Az egyezés önmagában nem ad közösségi hitelesítést.

**Szervezeti azonosítók** — Vállalkozás és segélyszervezet névjegyén is adjunk meg eltérő adószámot és nyilvántartási számot. Ellenőrizzük a feliratokat és az értékeket a szerkesztőben és a címzett lekért névjegyén. Módosítsuk külön-külön az azonosítókat. A másik mező értéke maradjon változatlan. Közzétételkor az adathitelesítés induljon újra, a bizalmi index maradjon meg. Magánszemélytől a tárca egyik számot se kérje.

**Közzétételi feltételek** — Vállalkozásnál és segélyszervezetnél is próbáljuk ki a [négy esetet](01_OTLETJEGYZEK.md#w03-19). Ha a szervezet rendelkezik egy azonosítóval, de kihagyja, a tárca jelezze a hiányzó mezőt, és ne engedje közzétenni a névjegyet. Ha az adott azonosító nem létezik, az üres mező ne akadályozza a közzétételt. Ellenőrizhető nyilvános forrás mind a négy esetben szükséges. A hiány okának ellenőrzése még nyitott ([WQ14](06_KERDESEK.md#wq14)).

<a id="ws07"></a>
## WS07 · Gazdasági adatok és jogosultságok

[W04](01_OTLETJEGYZEK.md#w04) · [W05](01_OTLETJEGYZEK.md#w05) · [W05.1](01_OTLETJEGYZEK.md#w05-1) · [WQ17](06_KERDESEK.md#wq17) · [WQ18](06_KERDESEK.md#wq18) · [W02.1](01_OTLETJEGYZEK.md#w02-1) · [WQ26](06_KERDESEK.md#wq26)

**Visszaosztás · 2026-12-24** – [W05.4](01_OTLETJEGYZEK.md#w05-4) nyilatkozat, [W05.5](01_OTLETJEGYZEK.md#w05-5) közösségi vétó és kizárás, [W05.6](01_OTLETJEGYZEK.md#w05-6) felajánlás. A Profil → Visszaosztás nézetben az [ECO-R005 nyilatkozatát](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/research/hu/2026-12-23_onkentes_jutalekfelajanlas.md#eco-r005-declaration) lehessen átnézni, aláírni és közzétenni. Mutassuk külön a semleges, résztvevő, felfüggesztett és kizárt állapotot, a folyamatban lévő ügyet, az M03/M05 gazdasági korlátozást és a felajánlás érvényességét.

A részvételhez nem kötelező felajánlást tenni. Az egyéves rendelkezés választható arányai **25%, 50%, 75%, 100%**. Kedvezményezett lehet hitelesített segélyszervezet vagy a hálózatot fenntartó bányászok. A nyilatkozat és a felajánlás névmezője egymástól független, mindkettő külön jóváhagyást igényel. A megerősítés után a [Coin S05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-records) nyugtájából lehessen megnyitni az előzményeket.

**Elfogadási próbák**

- Semleges tárca nyilatkozat nélkül is fizethet. Megszakított jóváhagyáskor nincs közzététel vagy aktiválás.
- Ellenőrizzük az aláírást név nélkül és külön jóváhagyott névvel. A közzétett tartalom egyezzen az előnézettel. A név kikapcsolása után a korábban beírt név se kerüljön a nyilvános üzenetbe.
- Szakadáskor a jóváhagyott kérelem függő marad a közzététel igazolásáig. Újrapróbálás vagy helyreállítás után egyetlen részvétel látszódjon.
- A gyanú önmagában ne okozzon kizárást. Igazolt kizárás után a saját pénz használható maradjon. Az egyéves felajánlás lejártát külön teszteljük a részvételtől.
- Az első igazolt negatív szavazatnál már „Felfüggesztve” jelenjen meg, akkor is, ha a pozitív voksok vannak többségben. A saját nézetben látszódjon a felfüggesztés kezdete és az egyes ciklusokban visszatartott összeg. Elfogadott óvás után ellenőrizzük a jogosultság helyreállítását és az egyszeri visszamenőleges elszámolást a [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-appeal) próbájával.

<a id="wallet-coin-icon"></a>
**Az UCSN érmeikonja** · Elfogadva 2026-12-16. A Wallet felületének kialakításakor mindenhol, ahol az UCSN-Coin ikonja megjelenik, a [hivatalos réz–cián érmetervet](../images/UCSN-Coin_rez-cian.png) használjuk. Az ikonméretekhez ezt a képet arányosan kicsinyítsük, hogy a teljes kör alakú perem és a balról jobbra futó réz–cián átmenet látható maradjon.

A főképernyő és a saját Profil a hálózat által igazolt adatokból mutassa az elérhető és foglalt összeget, a függő tételeket, a referenciaforgalmat, a jogosultságot és a járandóságokat.

**Kilépés és visszalépés** — Hasonlítsuk össze a Profilban megjelenő részvételi állapotot, jogosultságokat és járandóságokat a hálózat által igazolt adatokkal a váltás előtt és után. Egy helyi kapcsoló átállítása önmagában nem igazol jogosultságot. Ha az új állapot még nem ellenőrizhető, a tárca ezt jelezze.

**Lezárás** — Az elérhető összeg egyezik az igazolt állapottal. A megszerzett, kifizetett és még esedékes összeg, a szünetelés oka és az utolsó frissítés elkülönül. Ellenőrizzük, hogy az egyenleg, a forgalom, a járandóságok és a jogosultságok csak a saját nézetben szerepelnek. A nyilvános profilüzenetből, az előnézetből és a lekért névjegyből mindegyik hiányzik.

A [jogosultsági lista](#eligibility) ellenőrzése a lezárás része.

<a id="ws08"></a>
## WS08 · Automatizálás és értesítések

<a id="eco-r005-inbox"></a>
**Belső üzenetek · [W05.7](01_OTLETJEGYZEK.md#w05-7)** – A Wallet értesítse az érintettet az ügy megnyitásáról, a felfüggesztésről, az óvás közzétételéről, a döntésről és a jóváírásról. Az ügy szavazói kapjanak értesítést az óvásról és a szavazat újraértékelésének lehetőségéről. A címzettnek szóló titkosított üzeneteket különítsük el a nyilvános főkönyvi óvástól. Legyen olvasatlan jelzés és ügyenkénti előzmény. Offline visszatéréskor a kimaradt események sorrendben, ismétlés nélkül jelenjenek meg. Az olvasás nem változtat a döntésen.

**Egyéves felajánlás · [W05.6](01_OTLETJEGYZEK.md#w05-6) · 2026-12-24** – A Wallet a [Coin S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-settlement) nyugtáiból mutassa a kedvezményezetteknek jutó és a tárcánál maradó részt, a kezdőnapot és a lejáratot. Ellenőrizzük mindkét kedvezményezetti típust mind a négy aránnyal, névvel és név nélkül. Kipróbálandó a vegyes megosztás, a nulla járandóság, a lejárat két oldala és az offline elszámolás. Újracsatlakozáskor csak a hiányzó nyugtákat olvassuk vissza. A Wallet ne indítson újabb utalást.

[W01](01_OTLETJEGYZEK.md#w01) · [W04.6](01_OTLETJEGYZEK.md#w04-6) · [W07](01_OTLETJEGYZEK.md#w07) · [W09](01_OTLETJEGYZEK.md#w09) · [WQ19](06_KERDESEK.md#wq19) · [WQ20](06_KERDESEK.md#wq20)

Határozzuk meg az értesítési eseményeket, a tulajdonos által engedélyezett ütemezést, a visszavonás határát és az offline viselkedést. Külső szolgáltatói kapcsolatok a POST-R001 későbbi kutatásához tartoznak.

**Lezárás** — Késő és ismétlődő értesítés, offline visszatérés és megváltozott díj mellett sincs kétszeres vagy engedély nélküli teljesítés. Az elhalasztott funkciók külön listán szerepelnek.

<a id="ws09"></a>
## WS09 · Biztonsági és platformpróbák

[W01](01_OTLETJEGYZEK.md#w01) · [W02](01_OTLETJEGYZEK.md#w02) · [W08.2](01_OTLETJEGYZEK.md#w08-2) · [WQ21](06_KERDESEK.md#wq21) · [WQ22](06_KERDESEK.md#wq22)

Külön mérési sor készüljön iOS, Android, macOS, Windows és Linux rendszerhez. Rögzítsük a buildet, telepítést, helyi zárolást, mentést, helyreállítást, frissítést és hálózatvesztést.

**Lezárás** — Minden kiadásra jelölt platformon megismételhető a próba tiszta telepítésből. A kihagyott, sikertelen és sikeres esetekhez verzió, eredmény és indok tartozik. A kiadást akadályozó hibák rendezettek.

A [jogosultsági lista](#eligibility) ellenőrzése a lezárás része.

<a id="ws10"></a>
## WS10 · Teszthálózati kiadás

[W02](01_OTLETJEGYZEK.md#w02) · [W04](01_OTLETJEGYZEK.md#w04) · [W05](01_OTLETJEGYZEK.md#w05) · [W08.2](01_OTLETJEGYZEK.md#w08-2) · [WQ23](06_KERDESEK.md#wq23)

Állítsuk össze a támogatott platformok telepítőit, a teszthálózati beállításokat, a kiadási jegyzetet, az ismert korlátokat, a hibajelentés és a visszaállítás menetét.

**Lezárás** — Külső tesztelő önállóan telepít, szinkronizál, tesztösszeget fogad, utal, ment és helyreállít. A kiadás feltétele a rendelkezésre álló teszthálózat, az ellenőrzött csomag és a külön kiadási döntés.

A [jogosultsági lista](#eligibility) ellenőrzése a lezárás része.

<a id="eligibility"></a>
## Feltételes jogosultságok · első lista

A [W05.2](01_OTLETJEGYZEK.md#w05-2) szerinti összesítés a tárcában lesz elérhető. Ez a lista a fejlesztéssel bővül. Az induló szabályok genezishez kötése [javaslat](01_OTLETJEGYZEK.md#w05-3).

| Művelet | Mit kell megmutatni a felhasználónak? | Még tisztázandó |
|---|---|---|
| Önkéntes kilépés | Megszűnik a közösségi részvétel, a szavazás és a visszaosztás jogosultsága. Az egyenleg, a küldés, a beérkező utalás és a helyreállítás elérhető marad. | [W02.1](01_OTLETJEGYZEK.md#w02-1) · [WQ26](06_KERDESEK.md#wq26) |
| Adathitelesítés | 30 nap folyamatos gazdasági inaktivitás után a szavazás és a módosítás szünetel. Új aktivitáskor automatikusan helyreáll. M03 alatt is elérhető aktív tárcával, korábbi közös utalás nélkül. A célprofil nem lehet Magánszemély. | [W03.17](01_OTLETJEGYZEK.md#w03-17) · [W03.14](01_OTLETJEGYZEK.md#w03-14) · Hálózati igazolás ([WQ15](06_KERDESEK.md#wq15)) |
| Bizalmi szavazat | Magánszemély is szavazhat vállalkozásról, segélyszervezetről vagy államról, ha a két tárca között legalább egy utalás teljesült. Magánszemélyről nem lehet szavazni. A tevékenységváltás előtti utalás is számít. | [W03.25](01_OTLETJEGYZEK.md#w03-25) · [W03.17](01_OTLETJEGYZEK.md#w03-17) · A teljesítés hálózati igazolása |
| Szavazat módosítása és visszavonása | Tárcapáronként és típusonként az utolsó elfogadott válasz számít a visszavonásáig. A saját szavazat bármikor visszavonható. Az inaktivitás önmagában nem törli a korábbi szavazatot. Az adathitelesítésnél csak az aktuális névjegyverzió szavazatai számítanak. A bizalmi szavazatok csak azonos tevékenységnél vihetők tovább. | [W03.15](01_OTLETJEGYZEK.md#w03-15) · [W03.25](01_OTLETJEGYZEK.md#w03-25) · [W03.26](01_OTLETJEGYZEK.md#w03-26) · [WQ25](06_KERDESEK.md#wq25) |
| Közösségi visszaosztás | M05 szerint 30 nap folyamatos gazdasági inaktivitás után szünetel. Meg kell jeleníteni az esetleges M03 kizárást is. | Határidő és állapot az API-ból |
| ECO-R005 · [W05.4](01_OTLETJEGYZEK.md#w05-4)–[W05.7](01_OTLETJEGYZEK.md#w05-7) | Az igazolt nyilatkozat, az ideiglenes felfüggesztés, az óvás, a közösségi döntés és az egyéves rendelkezés külön állapot. A név és a támogatás önkéntes. | Szavazási feltételek, hatály és évforduló az [S08](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/SPRINTS.md#eco-r005-settlement) szerint. |
| Profil közzététele és frissítése | A közzétevő előnézetben ellenőrzi a névjegyet, majd jóváhagyja az adatköltséget. | [W05.1](01_OTLETJEGYZEK.md#w05-1) · Díjelőnézet és elérhető fedezet |
| Megosztott jutalékú kérelem | A hálózati támogatás és a fizető jóváhagyása külön feltétel. | ECO-R004 és az elérhetetlenség jelzése |

**Kiadás előtti ellenőrzés.** A WS07-ben rendeljünk minden feltételhez adatforrást és közérthető magyarázatot. A WS09-ben vizsgáljuk a teljesült, hiányzó és nem ellenőrizhető feltételeket, ahol értelmezhető. A WS10-ben vessük össze a listát az összes képernyővel és az aktuális szabályokkal. A hiányokat javítsuk, majd kapcsoljuk a jegyzőkönyvet a WQ22 és WQ23 tételhez.

## Haladási napló

Változáskor frissítsük mindkét nyelven a sprint állapotát, az érintett WQ-t és a következő lépést. A lezáráshoz rögzítsük a dátumot, verziót, eredményt, korlátokat és a bizonyíték linkjét. A Coinban észlelt eltérést helyben jegyezzük fel.

| Dátum | Sprint | Eredmény | Következő lépés |
|---|---|---|---|
| 2026-12-15 | WS01 | Önálló munkaterv, 24 kérdés és első jogosultsági lista elkészült. | WQ01, WQ02 és WQ03 tisztázása, majd WQ04 szerinti kiadási határok. |
| 2026-12-15 | WS01 | [WQ01](06_KERDESEK.md#wq01) · [W03.14](01_OTLETJEGYZEK.md#w03-14) · Az aktivitási szabály elfogadva. Hálózati igazolás és próba még szükséges. | [WQ02](06_KERDESEK.md#wq02) · A névjegyfrissítés hatása a hitelesítésre. |
| 2026-12-15 | WS01 | [WQ02](06_KERDESEK.md#wq02) · [W03.15](01_OTLETJEGYZEK.md#w03-15) · Új névjegyverzióhoz új adathitelesítés kell. A bizalmi index és a korábbi névjegy megmarad. | [WQ03](06_KERDESEK.md#wq03) · Státuszok és mezők. További szavazási szabályok → [WQ25](06_KERDESEK.md#wq25). |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.16](01_OTLETJEGYZEK.md#w03-16) · A négy nyilvános státusz elfogadva. | Nyitott a többes választás, a mezők és a közzététel szabályozása. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.16](01_OTLETJEGYZEK.md#w03-16) · Egy tárcának egyszerre egy nyilvános státusza lehet. | Következnek a státuszonkénti nyilvános adatmezők. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.17](01_OTLETJEGYZEK.md#w03-17) · A magánszemély anonim maradhat. A névjegyére nem vonatkozik a közösségi adathitelesítés. | A mezőlista és a többi státusz közzétételi feltételei nyitottak. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.17](01_OTLETJEGYZEK.md#w03-17) · Magánszemélynek nincs bizalmi indexe, és róla nem lehet bizalmi szavazatot leadni. | A magánszemély szavazási joga változatlan. Az ellenőrzés a [WS06](#ws06) része. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.18](01_OTLETJEGYZEK.md#w03-18) · A három szervezeti státusznál legalább egy ellenőrizhető nyilvános forrás kötelező. | A forrásokat a [WS06](#ws06) ellenőrzi. Nyitott a tárcacím feltüntetése a saját weboldalon. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.19](01_OTLETJEGYZEK.md#w03-19) · Az adószámot és a nyilvántartási számot két külön mezőben kérjük. | A közzététel feltételei és az állami intézmények azonosítói még nyitottak. Próba a [WS06](#ws06) részeként. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.19](01_OTLETJEGYZEK.md#w03-19) · A vállalkozásnak és a segélyszervezetnek az adószámát és a nyilvántartási számát is meg kell adnia, ha mindkettővel rendelkezik. Ha csak az egyik létezik, csak az kötelező. | A [WS06](#ws06) mind a négy esetet lefedi. Következnek az állami intézmények azonosítói. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.20](01_OTLETJEGYZEK.md#w03-20) · Az állami névjegy öt adatkövetelménye elfogadva. Az intézményi azonosító akkor kötelező, ha létezik. | Címegyezés ellenőrzése a [WS06](#ws06) során. A másik két szervezeti státusz weboldalára vonatkozó szabály nyitott. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.21](01_OTLETJEGYZEK.md#w03-21) · A vállalkozásoknak és a segélyszervezeteknek erősen ajánlott feltüntetniük az UCSN-tárcacímüket a saját weboldalukon és más saját nyilvános felületeiken. | A [WS06](#ws06) külön ellenőrzi az ajánlást és az állami kötelezettséget. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.22](01_OTLETJEGYZEK.md#w03-22) · A segélyszervezet hivatalos, nyilvánosan ellenőrizhető nyilvántartási adatlapja önmagában is elegendő forrás. Saját weboldal nem szükséges. | A [WS06](#ws06) ellenőrzi a közzétételt egyetlen forrással. Következik a csatolmányok kezelése. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.23](01_OTLETJEGYZEK.md#w03-23) · Az első kiadásban a névjegyhez csak hivatkozással kapcsolható dokumentum. A fájl a külső tárhelyen marad. | A [WS06](#ws06) ellenőrzi a profilüzenetet és a linkek megnyitását. A névjegy visszavonása még nyitott. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W03.24](01_OTLETJEGYZEK.md#w03-24) · A tulajdonos bármikor visszavonhatja a nyilvános profilját egy új, aláírt rendszerüzenettel. A korábbi névjegyek és bizalmi értékelések megmaradnak, a tárca pénzügyi működése változatlan. | A [WS06](#ws06) ellenőrzi a lekérést és a pénzügyi működést. Nyitott az újraközzététel. |
| 2026-12-15 | WS01 | [W03.25](01_OTLETJEGYZEK.md#w03-25) · Teljesen új tevékenységnél az adathitelesítés és a bizalmi index is újraindul. A korábbi értékelések csak az előzményekben maradnak meg. | [WQ03](06_KERDESEK.md#wq03) · A tevékenységváltás megállapítása még nyitott. |
| 2026-12-15 | WS03 | [W02.1](01_OTLETJEGYZEK.md#w02-1) · A tulajdonos önként lemond minden közösségi és gazdasági részvételi jogosultságáról. A tárcán maradhat egyenleg. A kulccsal továbbra is rendelkezhet a pénzével, küldhet és fogadhat, a megfelelő helyreállító adatokkal pedig visszaállíthatja a tárcát. | [WQ26](06_KERDESEK.md#wq26) · Az újrabelépés feltételei még nyitottak. |
| 2026-12-15 | WS07 | [WQ26](06_KERDESEK.md#wq26) · A gazdasági jogosultságokat és a járandóságokat az UCSN-Coin gazdasági motorja határozza meg. A tárca a hálózat által igazolt eredményt jeleníti meg. | Hálózati visszaigazolás és a kijelzett adatok egyezésének ellenőrzése. |
| 2026-12-15 | WS06 | [W03.25](01_OTLETJEGYZEK.md#w03-25) · A tevékenységváltás független az utalásoktól. A bizalmi szavazáshoz a váltás előtt teljesült utalás is beszámít. | [WQ03](06_KERDESEK.md#wq03) · A teljes tevékenységváltás megállapítása még nyitott. |
| 2026-12-15 | WS06 | [W03.25](01_OTLETJEGYZEK.md#w03-25) · A tulajdonos maga állítja be a tevékenységét. Új tevékenységnél ismét megadja az előírt adatokat és forrásokat. A közösség külön szavaz az adatok egyezéséről és a bizalomról. | [WQ03](06_KERDESEK.md#wq03) · A tevékenységváltásról szóló döntés lezárva. |
| 2026-12-15 | WS01 | [WQ03](06_KERDESEK.md#wq03) · [W05.1](01_OTLETJEGYZEK.md#w05-1) · Közzététel előtt a tulajdonos látja a névjegy előnézetét és jóváhagyja az adatköltséget. A saját gazdasági adatok kimaradnak a névjegyből. A közösségi értékelések csak olvashatók. | A [WS06](#ws06) ellenőrzi a közzétételt, a [WS07](#ws07) a gazdasági adatok elkülönítését. |
| 2026-12-15 | WS01 | [WQ25](06_KERDESEK.md#wq25) · [W03.26](01_OTLETJEGYZEK.md#w03-26) · A szavazási szabályok elfogadva. | A [WS06](#ws06) ellenőrzi a döntetlent és az utolsó szavazat visszavonását. |
| 2026-12-15 | WS01 / WS02 | [W08.3](01_OTLETJEGYZEK.md#w08-3) · [Cake Wallet integrációs sprint](07_CAKE_INTEGRACIOS_SPRINT.md) · A funkciók köre és az integráció sorrendje elfogadva. | [Közös próba a Coinnal](07_CAKE_INTEGRACIOS_SPRINT.md#coin) · Az alapváltozat elkészülte után, a külső tesztkiadás előtt. |
| 2026-12-15 | WS02 | [W-R002 · Részletes kompatibilitási vizsgálat](08_CAKE_KOMPATIBILITAS.md) · Három forrásváltozat, 66 fájl és öt célplatform. A v6.6.1 az első próba javasolt alapja. | [WQ05](06_KERDESEK.md#wq05) · Fordítás és kódmérés. [WQ06](06_KERDESEK.md#wq06) · Pontos összegek, aláírás és Coin-visszaigazolás. |
| 2026-12-15 | WS02 | [W08.4](01_OTLETJEGYZEK.md#w08-4) · [Első helyi fizetési próba](09_HELYI_FIZETESI_PROBA.md) · A két teszttárca egyenlege és a jutalék egyezik a Coin referenciájával. | Teljes Cake-fordítás, aláírás és hálózati egyeztetés még nyitott. |
| 2026-12-15 | WS02 | [Linux x64 próba](09_HELYI_FIZETESI_PROBA.md#linux) · [Cake Wallet 6.6.1](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49638657002) · Az eredeti kiadási és az UCSN-menüs fejlesztői változat lefordult. Az önálló előnézet ablakpróbája sikerült. | Következő lépés a beillesztett képernyő megnyitása a Cake beállításaiból, majd a helyi próbautalás megismétlése. |
| 2026-12-15 UTC | WS02 | [Cake 6.6.1 beállítások](09_HELYI_FIZETESI_PROBA.md#linux) · A rejtett és aktív menü, valamint a [natív Linux-próba](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49666167910) sikerült. A teszt közvetlenül nyitotta meg a beállításokat mintatárcával. | Következő ellenőrzés a teljes útvonal a teszttárca főképernyőjétől. A kulcskezelés és a közös Coin-próba továbbra is nyitott. |
| 2026-12-16 | WS02 | [Első indítás új Cake-tárcával](09_HELYI_FIZETESI_PROBA.md#onboarding) · [Sikeres futás](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49690835956) · A két szó ellenőrzésétől a főképernyőn át a helyi utalásig és vissza mindkét tárcával sikerült a próba. | A helyreállítás, az UCSN-cím és aláírás, valamint a közös hálózati próba nyitott. |
| 2026-12-16 | WS02 / WS03 | [UCSN-próbatárca](10_UCSN_PROBATARCA.md) · 18 helyi utalás, három replika, ismételt kézbesítés és visszaellenőrzés. | WQ06, WQ07 és WQ10 nyitott. |

Áttekintett források · [Wallet main 2b97ee2](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/2b97ee2e92c40999b9023e99c6c81c0efc01354d) · [Coin main c9ba66f](https://github.com/neero03gds-a11y/UCSN-Coin/tree/c9ba66fada6bc00f6749adb5a85beadf3e6bcd69) · [Coin prototype 99b02eb](https://github.com/neero03gds-a11y/UCSN-Coin/tree/99b02eb4355eb6dcc973cef4c49af327d3d0c0f7)
