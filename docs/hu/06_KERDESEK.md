# UCSN-Wallet · Nyitott kérdések és ellenőrzések

[English](../en/06_QUESTIONS.md) · [Sprintterv](05_SPRINTEK.md) · [Jogosultsági lista](05_SPRINTEK.md#eligibility)

2026-12-15 · 2 lezárt döntés és 23 nyitott tétel. **D** projektgazdai döntést, **C** a Coinból szükséges adatot vagy interfészt, **M** Wallet-mérést vagy próbát jelöl. Az azonosító állandó. Lezáráskor a sor mellé kerüljön a döntés vagy eredmény dátuma és hivatkozása, és frissüljön a sprintnapló. A Coin-kérdések hivatkozások, a nyilvántartást a Walletben vezetjük.

**Következő döntés** · [WQ03](#wq03) – Milyen státuszok és mezők választhatók az első kiadásban?

## [WS01](05_SPRINTEK.md#ws01) · Követelmények és nyitott kérdések

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq01"></a>WQ01 | D | **LEZÁRVA · 2026-12-15** · [W03.14](01_OTLETJEGYZEK.md#w03-14) · Az M05 szerinti 30 napos inaktivitás az adathitelesítési szavazat leadását és módosítását szünetelteti. A korábbi voksok megmaradnak, új aktivitáskor a jogosultság helyreáll. Az M03 nem korlátozza a szavazást. A bizalmi szavazat feltétele változatlan. | [W03.13](01_OTLETJEGYZEK.md#w03-13) · [Q41](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q41) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q52) |
| <a id="wq02"></a>WQ02 | D | **LEZÁRVA · 2026-12-15** · [W03.15](01_OTLETJEGYZEK.md#w03-15) · A módosított névjegy közzététele után új adathitelesítés kell. A bizalmi index megmarad, a korábbi névjegy visszakereshető marad a gráfból. A fennmaradó szavazási kérdéseket a [WQ25](#wq25) tartalmazza. | [W03.13](01_OTLETJEGYZEK.md#w03-13) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q52) · [Q66](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q66) |
| <a id="wq03"></a>WQ03 | D | **Milyen státuszok és mezők választhatók az első kiadásban?** Készüljön mezőlista a többes státusz, a nyilvánosság, a szerkeszthetőség, a hivatkozások, csatolmányok és visszavonás szabályaival. | [W03.1](01_OTLETJEGYZEK.md#w03-1) · [W05.1](01_OTLETJEGYZEK.md#w05-1) · [Q51](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q51) · [Q71](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q71) |
| <a id="wq04"></a>WQ04 | D | **Mi fér bele az első tesztkiadásba?** Jelöljük a szükséges és halasztható funkciókat, a még nem támogatott műveletek megjelenítését és a platformok tervezett sorrendjét. | [W04.3](01_OTLETJEGYZEK.md#w04-3) · [W07](01_OTLETJEGYZEK.md#w07) · [W08.2](01_OTLETJEGYZEK.md#w08-2) · [Q49](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q49) · [Q53](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q53) · [Q56](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q56) |
| <a id="wq25"></a>WQ25 | D | **Milyen szabályok szerint összesítsük a szavazatokat?** Tisztázzuk a saját szavazat visszavonását, a minimális részvételt és a döntetlen kezelését külön az adathitelesítésnél és a bizalmi indexnél. | [WQ02](#wq02) · [W03.7](01_OTLETJEGYZEK.md#w03-7) · [W03.15](01_OTLETJEGYZEK.md#w03-15) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q52) |

## [WS02](05_SPRINTEK.md#ws02) · A Cake Wallet alkalmassága

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq05"></a>WQ05 | M | **Melyik rögzített Cake Wallet-verzió illeszthető a legkevesebb saját kóddal?** Verzió, licencek, függőségek, újrahasználható modulok, módosítandó fájlok és platformkorlátok összevetése szükséges. | [W08.2](01_OTLETJEGYZEK.md#w08-2) · [Q65](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q65) · [Q70](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q70) |
| <a id="wq06"></a>WQ06 | C | **Milyen minimális API-val igazolható az illeszthetőség?** A cím, aláírás, állapotlekérés és próbautalás közös tesztjéhez szükséges interfészek és tesztadatok. | [W08.2](01_OTLETJEGYZEK.md#w08-2) · [Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q21) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q25) · [Q65](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q65) |

## [WS03](05_SPRINTEK.md#ws03) · Tárcák és kulcsok kezelése

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq07"></a>WQ07 | C | **Hogyan tartoznak a címek és a kulcsok egy tárcához?** Egyeztetett tesztpéldák kellenek több címre, kulcsváltásra és helyreállításra. | [W02](01_OTLETJEGYZEK.md#w02) · [Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q21) |
| <a id="wq08"></a>WQ08 | D | **Hogyan kezeljük a több saját tárcát és a helyi védelmet?** Döntés kell az importálásról, mentésről, váltásról, PIN-ről, biometrikus feloldásról és a sikertelen helyreállítás jelzéséről. | [W01](01_OTLETJEGYZEK.md#w01) · [W02](01_OTLETJEGYZEK.md#w02) · [Q21](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q21) · [Q70](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q70) |

## [WS04](05_SPRINTEK.md#ws04) · UCSN-kapcsolat és közös API

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq09"></a>WQ09 | C | **Miből ellenőrzi a kliens a hálózatot és az eseményeket?** API-verzió, csatlakozás, rendszercím, eseményazonosító, állapotbizonyíték és hibakód szükséges. | [W03.12](01_OTLETJEGYZEK.md#w03-12) · [W04.6](01_OTLETJEGYZEK.md#w04-6) · [Q20](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q20) · [Q23](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q23) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q25) · [Q61](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q61) |
| <a id="wq10"></a>WQ10 | M | **Hogyan áll helyre az állapot újracsatlakozás után?** Mérjük a függő tételek egyeztetését, az elavult válaszok felismerését és az ismételt események hatását. | [W04.6](01_OTLETJEGYZEK.md#w04-6) · [Q01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q01) · [Q02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q02) · [Q05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q05) · [Q24](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q24) |
| <a id="wq24"></a>WQ24 | C | **Hogyan ismeri fel a tárca az induló és a jelenleg hatályos jogosultsági szabályokat?** Vizsgálandó a genezishez kötött verzió és szabálylenyomat, az ellenőrizhető szabályleírás elérése, a későbbi változások hatálya és az ismeretlen verzió jelzése. | [W05.3](01_OTLETJEGYZEK.md#w05-3) · [W03.12](01_OTLETJEGYZEK.md#w03-12) · [Q20](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q20) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q25) · [Q48](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q48) |

## [WS05](05_SPRINTEK.md#ws05) · Küldés, fogadás és fizetési kérelmek

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq11"></a>WQ11 | C | **Mikor tekinthető érvényesnek a díjelőnézet?** A hálózati díjforrás, érvényességi idő, kerekítés és megváltozott feltételek jóváhagyási rendje szükséges. | [W04.4](01_OTLETJEGYZEK.md#w04-4) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q25) · [Q39](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q39) · [Q67](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q67) |
| <a id="wq12"></a>WQ12 | C | **Mikor engedélyezhető a megosztott jutalékú kérelem?** Az ECO-R004 támogatása, kétoldalú feltételek, lejárat, visszavonás és egyszeri teljesítés igazolása szükséges. | [W04.2](01_OTLETJEGYZEK.md#w04-2) · [W04.3](01_OTLETJEGYZEK.md#w04-3) · [Q64](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q64) · [Q68](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q68) · [Q69](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q69) |
| <a id="wq13"></a>WQ13 | M | **Helyesen követi a tárca a fizetés állapotát?** Foglalás, értesítés, függő állapot és végleges jóváírás vizsgálata kieséssel és késve érkező nyugtával. | [W04.5](01_OTLETJEGYZEK.md#w04-5) · [W04.6](01_OTLETJEGYZEK.md#w04-6) · [Q01](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q01) · [Q02](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q02) · [Q53](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q53) |

## [WS06](05_SPRINTEK.md#ws06) · Nyilvános profil és közösségi értékelés

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq14"></a>WQ14 | C | **Hogyan igazolható a legfrissebb közzétett profil?** Közvetlen válasz és gráflekérés sorrendje, frissesség, adatméret, adattárolás és a közzétevő díjának igazolása. Hogyan kérhető le egy korábbi változat a gráfból, és mi igazolja, melyik változatra adták le az adathitelesítési szavazatot? | [W03.15](01_OTLETJEGYZEK.md#w03-15) · [W03.9](01_OTLETJEGYZEK.md#w03-9) · [W03.11](01_OTLETJEGYZEK.md#w03-11) · [Q62](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q62) · [Q66](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q66) |
| <a id="wq15"></a>WQ15 | C | **Mivel igazolja a hálózat a két szavazási feltételt?** Az aktivitást és az értékelt tárcával teljesült utalást külön kell igazolni. A tárca jelezze az ismeretlen állapotot is. Az M05 aktivitást az M03 kizárástól függetlenül kell tudni lekérni. | [W03.13](01_OTLETJEGYZEK.md#w03-13) · [W03.14](01_OTLETJEGYZEK.md#w03-14) · [Q41](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q41) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q52) |
| <a id="wq16"></a>WQ16 | M | **Helyes marad a két összesítés módosítás után?** Nulla szavazat, ismételt utalás, válaszcsere és újraszinkronizálás mellett ellenőrizzük a darabszámokat és arányokat. Vizsgáljuk a 30 napos határ előtti és utáni állapotot, a határpillanatot, a megmaradó voksokat és az újraaktiválást M03 kizárás alatt is. Piszkozat mentésekor mindkét összesítés maradjon változatlan. Közzététel után csak az adathitelesítés induljon újra. Ellenőrizzük, hogy az új változat első szavazata után és újraszinkronizáláskor sem számítanak bele a régi voksok, a régi névjegy pedig külön lekérhető. | [W03.7](01_OTLETJEGYZEK.md#w03-7) · [W03.8](01_OTLETJEGYZEK.md#w03-8) · [W03.13](01_OTLETJEGYZEK.md#w03-13) · [W03.14](01_OTLETJEGYZEK.md#w03-14) · [W03.15](01_OTLETJEGYZEK.md#w03-15) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q52) · [Q66](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q66) |

## [WS07](05_SPRINTEK.md#ws07) · Gazdasági adatok és jogosultságok

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq17"></a>WQ17 | C | **Hogyan jelennek meg az igazolt gazdasági adatok?** Adatforrás és frissítési idő kell a referenciaforgalomhoz, járandósághoz, kifizetéshez és a szünetelés okához. | [W05](01_OTLETJEGYZEK.md#w05) · [W05.1](01_OTLETJEGYZEK.md#w05-1) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q25) · [Q40](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q40) · [Q41](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q41) · [Q43](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q43) · [Q44](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q44) |
| <a id="wq18"></a>WQ18 | D | **Hol és milyen részletességgel látható az összes feltételes jogosultság?** Az összesítés elfogadott. A Profil menü, az állapotnevek, az indoklás és az elérhető következő lépés szövege egyeztetendő. | [W05.2](01_OTLETJEGYZEK.md#w05-2) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q25) · [Q41](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q41) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q52) · [Q53](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q53) |

## [WS08](05_SPRINTEK.md#ws08) · Automatizálás és értesítések

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq19"></a>WQ19 | D | **Mi történik egy időzített utalással offline állapotban?** Határozzuk meg az engedély időtartamát, a módosítás és visszavonás határát, a kimaradt időpont és új díj kezelését. | [W01](01_OTLETJEGYZEK.md#w01) · [W07](01_OTLETJEGYZEK.md#w07) · [Q64](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q64) · [Q72](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q72) |
| <a id="wq20"></a>WQ20 | M | **Mely események igényelnek új értesítést?** Háttérből visszatéréskor se legyen kétszeres jelzés vagy régebbi állapotra visszalépés. | [W04.6](01_OTLETJEGYZEK.md#w04-6) · [W07](01_OTLETJEGYZEK.md#w07) · [Q05](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q05) · [Q72](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q72) |

## [WS09](05_SPRINTEK.md#ws09) · Biztonsági és platformpróbák

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq21"></a>WQ21 | M | **Mely platformokon igazolt a biztonságos helyreállítás és frissítés?** Platformonkénti telepítési, mentési, visszaállítási és migrációs jegyzőkönyv kell. | [W02](01_OTLETJEGYZEK.md#w02) · [W08.2](01_OTLETJEGYZEK.md#w08-2) · [Q49](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q49) · [Q54](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q54) · [Q70](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q70) |
| <a id="wq22"></a>WQ22 | M | **Teljes és következetes a jogosultsági összesítés?** Vessük össze az összes feltételes műveletet a megfelelő képernyővel és hálózati állapottal. A hiányzó adatot külön próbáljuk. | [W05.2](01_OTLETJEGYZEK.md#w05-2) · [Q25](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q25) · [Q52](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q52) · [Q53](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q53) |

## [WS10](05_SPRINTEK.md#ws10) · Teszthálózati kiadás

| ID | Típus | Kérdés és lezárási feltétel | Kapcsolat |
|---|---|---|---|
| <a id="wq23"></a>WQ23 | D | **Milyen feltételekkel adható ki a tesztverzió?** A támogatott platformok, a jogosultsági összesítés végső ellenőrzése, hibajegyzék, kiadási felelős és kiadási döntés rögzítése. | [W05.2](01_OTLETJEGYZEK.md#w05-2) · [W08.2](01_OTLETJEGYZEK.md#w08-2) · [Q49](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q49) · [Q55](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q55) · [Q56](https://github.com/neero03gds-a11y/UCSN-Coin/blob/prototype/docs/prototype/QUESTIONS.md#q56) |
