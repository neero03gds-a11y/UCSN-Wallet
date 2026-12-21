# WS06 · Profil, adathitelesítés és bizalmi szavazás

[English](../en/13_COMMUNITY_PROFILE.md) · [Elfogadott profilszabályok](01_OTLETJEGYZEK.md#w03) · [Sprint elfogadási próbái](05_SPRINTEK.md#ws06)

A fejlesztői tárcában oldd fel a tartós próbatárcát, majd nyisd meg a **Profil és közösségi értékelés** sort. A kapcsolati profil a tesztháló azonosítóját, a megbízható csomópont nyilvános kulcsát, gépnevét és portját tartalmazza. A bizalmi szavazás ugyanazt a végleges utalási előzményt használja, mint az S05 `prior-transfer` lekérdezése. A korábbi WS03 ZIP-ek külön verzióhoz tartoznak.

## Alapfunkciók és működés

| Művelet | Mit lát és mit csinál a felhasználó? | Elfogadási feltétel |
| --- | --- | --- |
| Saját profil és helyi piszkozat | Egy státuszt választ és a saját kulcsához tartozó titkosított piszkozatot menti. | Újranyitáskor visszatölthető. Piszkozat mentésekor a korábbi nyilvános profil marad érvényes. |
| Magánszemély | Minden nyilvános mező elhagyható. | A névjegy közzététele önkéntes. Személyről nem jelenik meg értékelés vagy Vélemény gomb. Magánszemély szervezetet értékelhet. |
| Vállalkozó/vállalat vagy segélyszervezet | Weboldalt vagy nyilvános nyilvántartási adatlapot ad meg. Az adószámot és a nyilvántartási számot külön jelöli, ha van ilyen. | Legalább egy forrás kell. Mindegyik létező azonosítóhoz tényleges érték kell. Segélyszervezetnél a nyilvántartási adatlap önmagában elegendő. A saját oldalon a tárcacím feltüntetése ajánlott. |
| Állam | Az ország hivatalos nevét, a képviselő intézményt, a hivatalos oldalt és az azon olvasott tárcacímet adja meg. Ha van intézményi azonosító, azt is megadja. | A bemásolt teljes címnek egyeznie kell az aláíró tárcáéval. A hivatalos oldal tartalmát az ember ellenőrzi. Az egyezés önmagában nem keletkeztet közösségi hitelesítést. |
| Dokumentumok és források | A forrás és a dokumentum megnyitható HTTP(S) hivatkozásként kerül a névjegyre. | A pénzügyi adatok, kulcsok és csatolmányok kívül maradnak a nyilvános névjegyen. A forrás kiesésekor a közzétett névjegy olvasható marad. |
| Közzététel, frissítés | Az előnézetben látszik minden közzétett adat, az érintett cím, a rendszercím és a tesztdíj. A tulajdonos külön gombbal jóváhagyja és aláírja. | A genezishez kötött rendszercím fogadja az üzenetet. Függő és végleges nyugta megkülönböztethető. Az eredeti aláírás újbóli beadása egyszer számít. |
| Infó lekérés | Érvényes címnél az utalási képernyőről, illetve a profilképernyőről külön gomb indítja a lekérést. | Alapesetben a véglegesített gráfállapotot mutatja offline címzettnél is. A soha nem publikált profil, a visszavont profil és a lekérdezési hiba külön állapot. A cím profil nélkül is használható utalásra. |
| Közvetlen válasz és előzmények | A tulajdonos bekapcsolhatja a saját közzétett névjegye megosztását. A kérdező megadhatja a közvetlen hálózati végpontot. Korábbi névjegyverzió külön kérhető. | A kérdező friss kihívással ellenőrzi a tulajdonosi aláírást és összeveti a tartalmat a végleges verzióval. Offline vagy elavult válasznál az igazolt gráfnévjegyet mutatja. A megosztáshoz elérhető cím és nyitva tartott, feloldott felület kell. |
| Adathitelesítés | A Vélemény alatt külön adható le egyezést megerősítő vagy elutasító voks egy másik szervezeti névjegy aktuális verziójára. | A csomópont 30 napon belüli tulajdonosi gazdasági aktivitást ellenőriz. Automatikus jóváírás vagy egy puszta szavazat nem aktivál. Az inaktivitás a korábbi voksot nem törli. |
| Bizalmi szavazás | A megbízhatóság külön igennel vagy nemmel értékelhető. | A két tárca között legalább egy végleges utalás kell bármelyik irányban. Egy függő fizetés nem elég. Újabb utalások nem növelik a szavazat súlyát. |
| Módosítás, szavazat visszavonása | Saját voks típusonként lecserélhető vagy visszavonható. A két döntés egymástól független. | Típusonként egy szavazó egyszer számít. Egy voks is számít. Döntetlennél nincs adathitelesítési többség, a bizalom 50%. Az utolsó voks visszavonása után nincs százalék. |
| Profilváltozás és teljes tevékenységváltás | Frissítéskor az adathitelesítés újraindul, azonos tevékenységnél a bizalom megmarad. A tulajdonos külön jelöli a teljes tevékenységváltást. | Új tevékenységnél mindkét számláló újraindul. A tárcák közötti régi végleges utalás továbbra is megalapozhat egy új bizalmi voksot. |
| Profil visszavonása | A tulajdonos a visszavonás előnézetét jóváhagyja. A névjegy aktuális állapota visszavontként kérhető le. | Az előzmény külön olvasható. A pénzügyi cím megmarad. A visszavonás és az ismételt beadás újraindítás után sem hoz vissza régi aktuális állapotot. |
| Hiteles hálózati kiolvasás | A tárca ellenőrzi a kitűzött hálózatot és válaszadót, a profil és a két összesítés hash-bizonyítékát, továbbá a blokk legalább két szavazójának aláírását. | Az összesítéseket a csomópont a külön aláírt voksokból számolja. A tulajdonos nem írhat be saját bizalmi indexet. Módosított összesítés ellenőrzése hibát ad. |

A 30 napos szabályt a következő blokk protokollidejében ellenőrzi a hálózat. A határ előtt egy másodperccel még leadható az adatszavazat. Pontosan a határon új szavazat vagy módosítás már nem fogadható el. A korábbi voks beleszámít és visszavonható. Az első új, végleges saját utalás helyreállítja a jogosultságot. A bizalmi szavazásnak külön feltétele van.

Az első közzététel, a módosítás és a teljesen új tevékenység előnézete aláírás előtt megjeleníti ezt a figyelmeztetést.

> A névjegy adatai nyilvánosan és tartósan felkerülnek az UCSN blokkláncára. A névjegyet később visszavonhatod, de a korábban közzétett változatok továbbra is visszakereshetők.

## Elfogadott díjszabás és önkéntes kilépés

A fizetős tesztháló egységára atom/1024 bájt. A díj az aláírt rendszerüzenet kanonikus mérete szorozva az ajánlott blokkmagasságon érvényes egységárral, osztva 1024-gyel, egész atomra felfelé kerekítve. Az aláírás és a jóváhagyott díjmező is beleszámít. A tulajdonos az előnézetben látja a díjat. Elavult ajánlat vagy elégtelen fedezet esetén új közzététel és terhelés nem történik. Az ismételten beadott, már végleges üzenethez az eredeti eredmény kérhető le. A szavazás, a visszavonás és az olvasás díja nulla.

A saját cím **Infó lekérése** után a részvételi állapot mellett lehet kilépni vagy visszalépni. Mindkét művelet külön jóváhagyást igényel. Kilépéskor a korábbi voksok és a pénzügyi funkciók megmaradnak. Új szavazat, módosítás és új közösségi részesedés a kilépés alatt nincs. Visszalépéskor újra az adott jogosultság rendes feltételei érvényesek.

Az új változattal 48 különböző csomóponti, gazdasági és integrációs teszt, 13 Flutter-próba és a külön Dart–S05 hálózati próba ment át. A díjas próbában három szavazó és az üres naplóból felzárkózó olvasó ugyanazt az állapotot kapta. Kilépés után az új utalás teljesült, a szavazási tilalom megmaradt, és a régi voksok számítottak. A visszalépés után a korábbi teljesült utalás alapján ismét lehetett szavazni.

## Utalás véglegesített kilépés után

A tárca az utalás előnézetében külön mutatja a címzettnek küldött összeget, a közösségi jutalékot, az üzemeltetési díjat és a küldő teljes terhelését. A WS06-os küldő részvételi állapotát a saját címére kért hitelesített hálózati állapotból olvassa ki. Az állapot és az ajánlat azonos hálózathoz, blokkmagassághoz és előző végleges blokkhoz tartozik. Aláírás előtt a tárca újra ellenőriz. Változás esetén új előnézetet és jóváhagyást kér. A mentett, már aláírt megbízás újraküldése és a nyugta ellenőrzése az eredeti feltételekkel történik.

Az utalás összegét atomban vagy legfeljebb nyolc tizedesjegyű UCSN-ben adhatod meg. Az alapértelmezett egység az atom. UCSN-ben a tizedesvesszőt és a tizedespontot is használhatod. Egységváltáskor a beírt összeg értéke megmarad. Egy atomnál kisebb összeget a tárca elutasít. UCSN-bevitelnél az aláírás előtt a címzett összege és a teljes terhelés UCSN-ben is látszik.

A végleges nyugta a csomópont válaszából mutatja a címzett jóváírását, a közösségi jutalékot, az üzemeltetési díjat és a küldő terhelését, nyolc tizedesjeggyel. A tárca mind a négy tételt összeveti az aláírt megbízással. Anna végleges kilépése után Bélának 0,01000000 UCSN-t küldött, a teljes terhelése 0,01000005 UCSN volt. Az aktív Béla visszafelé 0,00250000 UCSN-t küldött, 0,00001250 UCSN jutalékkal és 0,00000005 UCSN üzemeltetési díjjal. A két nyugta és az egyenlegváltozások egyeztek az előnézettel. Ezt a próbát a tárca utalási képernyőjén, helyi S05-hálózattal futtattuk. [Anna és Béla közös tárca–S05 próbája](https://github.com/neero03gds-a11y/UCSN-Coin/blob/820cb27be1fa7c35fee24db6ce69f5d09de79cf7/simulations/computational/system_lab/s05_exit_roundtrip_test.dart)

A részvételt nem kezelő régi teszthálózathoz a kapcsolati profil a genezishez kötött `binding` listát is tartalmazza. Ennek lenyomatát a tárca a hálózatazonosítóval egyezteti. Régi négymezős kapcsolatnál a tesztháló indításakor kiírt, kiegészített profilt kell használni az új utaláshoz. A korábban aláírt megbízások nyugtája a régi kapcsolattal is lekérhető.

Példa: 10 UCSN küldése 5 atom üzemeltetési díj mellett a véglegesen kilépett küldőtől 10,00000005 UCSN terhelés, a címzettnek 10 UCSN jóváírás.

## Ellenőrzött tesztváltozat (ws06-v1)

2026. december 17-én a [tárca forrásával](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/dc5d490c544e42e4e1dc0be208a1b931d4cdb33f) és a [korábbi Coin-verzióval](https://github.com/neero03gds-a11y/UCSN-Coin/tree/1fccecf9fb14225e32cde1f8277930b979f0bd48) mind a 26 csomóponti és 13 Flutter-próba átment. A külön Dart–S05 hálózati próba ellenőrizte a közvetlen tulajdonosi választ, a végleges utalást, a szavazásokat, a módosított összesítés elutasítását és a visszavont profil előzményét. A tesztváltozat rögzített közzétételi díja 0 atom.

## Hatókör és megismétlés

A három szavazó és az olvasó ugyanazt a konfigurációt használja. A fizetős változatban a `payments` objektum beállítása `"settlement": "network-v2", "community": "ws06-v2", "profile_rates": [[1,17],[5,23]]`. A két számpár első eleme a hatálybalépés blokkmagassága, a második az atom/1024 bájt egységár. A 17 és a 23 tesztérték. A régebbi, díjmentes `ws06-v1` saját azonosítójával és korábbi naplójával használható. Az éles egységár kalibrálása és a natív csomagok indításpróbája még hátravan.

A [Coin-csomópont](https://github.com/neero03gds-a11y/UCSN-Coin/tree/820cb27be1fa7c35fee24db6ce69f5d09de79cf7) és a Wallet egymáshoz illesztett forrásaival, Flutter 3.41.9 és a Coin labor Python-függőségei mellett az alábbiak futtathatók. A próba három szavazót és egy olvasót indít helyi TCP-kapcsolatokon, külön adatkönyvtárakkal.

```sh
export UCSN_COIN_ROOT=/path/to/UCSN-Coin
cd integration/cake/keys
flutter pub get --enforce-lockfile
dart tool/ws06_roundtrip.dart "$UCSN_COIN_ROOT"
flutter test -j 1 tool/s05_ui_test.dart tool/ws06_ui_test.dart
```

A `UCSN_COIN_ROOT` a Coin ellenőrzött forrásának abszolút útvonala. A Flutter-próba a feloldott tárcából közzétesz, visszaolvas, visszavon, majd az utalási képernyőn lekért másik profilra mindkét típusban szavaz. A négy Flutter-célfelület próbája Linuxon fut. A teljes Cake natív telepítőinek próbája külön ellenőrzés.

## WS06 tárca visszaállítása másik gépen

A kulcsmentéshez és a próbaaláíráshoz elég a helyi Cake alkalmazás. A közzétett profil, a részvételi állapot és az utalási díj ellenőrzéséhez ugyanannak az S05-teszthálózatnak egy elérhető csomópontjára és a hozzá tartozó kapcsolati profilra van szükség.

1. Az első gépen jegyezd fel a két próbacímet és válaszd ki a második tárcát. Ha S05-utalást indítottál, ellenőrizd a nyugtáját a küldő gépen, mielőtt másik eszközről új utalást indítasz.
2. Válaszd a **Titkosított mentés megjelenítése** gombot. A teljes mentést a [platformközi próba](12_CAKE_PROBACSOMAGOK.md) szerint állítsd vissza egy üres tárcatárba az eredeti jelmondattal. A mentés tartalmazza mindkét aláírókulcsot és az aktív kiválasztást. A helyi névjegypiszkozat és a helyben tárolt aláírt S05-megbízás az eredeti telepítésben marad.
3. Ellenőrizd a címeket, majd a visszaállított tárcában add meg az erről az eszközről elérhető S05-kapcsolatot. Az **Infó lekérés** megmutatja a már véglegesített részvételi állapotot és a profil állapotát. Visszavont névjegynél az **Előző változat** gombbal olvasható a korábbi közzététel.
4. Kilépett küldőnél egy új utalás előnézetében a közösségi jutalék 0%. Ellenőrizd a végleges nyugtát, válts az első tárcára, majd készíts új mentést. Az ellenkező irányú visszaállítás után az első cím legyen aktív.

A Dart–S05 próba két friss tárcatárba állít vissza, és valódi helyi csomópontokról ellenőrzi a végleges állapotot. A Windows, iPhone-szimulátor és macOS közötti kézi próbához a három megfelelő WS06 ZIP szükséges.

## Egyenleg, előzmények és eszközfeloldás a fejlesztői változatban

Az **Egyenleg és előzmények** képernyőn illeszd be a saját S05 kapcsolati profilodat, majd nyomj a **Frissítés** gombra. Itt látod a végleges és az elkölthető egyenleget, a foglalásokat és a függő beérkezéseket. Válassz irányt az utalásokhoz. Minden végleges tétel megmutatja a másik címet, az összeget, a jutalékot, az üzemeltetési díjat és a megbízás azonosítóját. Ha lapozás közben új blokk érkezik, frissítsd a listát.

A **Saját gazdasági adatok** alatt a **Gazdasági adatok ellenőrzése** gombbal kérheted le a privát kimutatást a v2 gazdasági profilt támogató csomópontról. A Cake az egyenleghez tartozó blokkmagasságon ellenőrzi a tárcát, a szavazói igazolásokat, a fizetési lezárás bizonyítékait és a gazdasági adatokat a blokkhoz kötő igazolást. Megmutatja a bejövő és kimenő referenciaforgalmat, a felhasznált alapot, a visszaosztási jogosultságot, a hátralévő kizárást és a megszerzett, kifizetett, függő járandóságot. Ha közben új blokk érkezett, frissítsd az egyenleget és kérd le újra a kimutatást. Az első végleges blokk előtt a felület jelzi, hogy még nincs igazolt kimutatás. A közösségi részvétel állapota továbbra is külön lekérhető.

Küldésnél üresen hagyhatod a **Választott jutalék** mezőt. Aktív tárcánál az S05 alapértéke 0,50%. Önkéntesen emelheted a jutalékot két tizedesjegy pontossággal, legfeljebb 100%-ig. A jóváhagyás előtt ellenőrizd a teljes terhelést. Kilépett tárcánál a hálózati alapérték 0%, az üzemeltetési díj megmarad. Kedvezményes utaláshoz írd be a 0,25 értéket. Ehhez közösségi részvétel és a kedvezményes kulcsot engedélyező hálózat szükséges (S05 teszthálózaton `--wallet-economy`). A Cake a hálózattól kéri az ajánlatot, megmutatja a teljes terhelést és a visszaosztásból való átmeneti kizárást. Aláírás előtt újra ellenőrzi a díjat és a lezárási magasságot.

Az **Eszközfeloldás** bekapcsolásához nyisd meg a tárat jelmondattal, válaszd az **Engedélyezés ezen az eszközön** gombot és hitelesíts a Cake-ben. A helyi biztonságos tárolóba az adott tár feloldókulcsa kerül. Zárolás után a Cake PIN-nel vagy az ott engedélyezett biometriával is feloldhatod. Az eszközfeloldást ugyanitt kapcsolhatod ki. Másik eszközön a titkosított mentéshez továbbra is kell a jelmondat. Bekapcsolt Cake TOTP esetén a tárcatár a jelmondatos feloldást kínálja.

## A 0,25%-os utalás megismételhető próbája

Az `integration/cake/keys` könyvtárból futtasd a küldőképernyő tesztjét az UCSN-Coin `fbb1ece` vagy kompatibilis v2 forrásával. A próba ideiglenes tárcákat és hálózatot hoz létre. Az 1 000 000 atomos utaláson 2500 atom a közösségi jutalék, 5 atom az üzemeltetési díj. A teszt ellenőrzi a függő és a végleges nyugtát, az ismételt beadást, a számlaegyenlegeket és a visszaosztási kizárást.

```sh
flutter test --dart-define=UCSN_COIN_ROOT=/path/to/UCSN-Coin test/ws05_discount_test.dart
```

## Rögzített 50/50-es kérelem · 2026. december 21.

Mindkét tárcában ugyanannak a `--shared-levy` v2 teszthálózatnak az ajánlatot kiadó szavazójához tartozó saját kapcsolati profilt használd. A fogadó az S05 utalási képernyőn válassza az **50/50-es kérelem létrehozása** módot, adja meg a fizető címét és a bruttó összeget. Az előnézet után írja alá a kérelmet, majd az **Aláírt kérelem másolása** gombbal adja át a JSON-t a fizetőnek. A fogadói aláírás önmagában nem foglal pénzt.

A fizető válassza az **50/50-es kérelem fizetése** módot, és illessze be a kérelmet. Ellenőrizze a két címet, a jutalékrészeket, a nettó jóváírást és a teljes terhelést, majd hagyja jóvá. Ha közben új blokk zárult le, a fogadónak új kérelmet kell aláírnia. A már benyújtott megbízáshoz a mentett példányból kérhető le ismét a nyugta.

1000 atom bruttó összegből 5 atom a jutalék. A fizető 2, a fogadó 3 atomot visel. Az 5 atom üzemeltetési díjat a fizető állja. A terhelés 1007, a jóváírás 997 atom. A referenciaforgalom a küldőnél 1000, a fogadónál 997 atom. Az új képernyő működését két független tárcatárral, három helyi szavazó és egy olvasó node mellett ellenőrzi a teszt.

```sh
flutter test --dart-define=UCSN_COIN_ROOT=/path/to/UCSN-Coin test/ws05_shared_test.dart
```
