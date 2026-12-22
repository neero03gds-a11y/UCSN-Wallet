# UCSN Wallet – funkciólista

2026. december 21. · A Cake Wallet UCSN fejlesztői változata, `wallet/adaptive-payment-entry` ág. A tárca helyben kezeli a kulcsot és a jóváhagyást. A foglalást, a végleges jóváírást és a gazdasági jogosultságokat az S05 zárt teszthálózat igazolja.

## Tárcakezelés és fizetés

| Funkció | Mit tehet a felhasználó? | Forrás |
|---|---|---|
| Saját tárca és helyreállítás | Saját címet és kulcsot hozhat létre, zárolhatja a tárat, jelmondattal titkosított mentést készíthet és másik eszközön visszaállíthatja. | [Tartós próbatárcák](11_TARTOS_PROBATARCAK.md) |
| Eszközfeloldás | Jelmondatos feloldás után engedélyezheti a Cake PIN-t vagy a beállított biometriát az adott eszközön. A mentés másik eszközön a jelmondattal nyitható meg. | [Eszközfeloldás](13_KOZOSSEGI_PROFIL.md) |
| Fogadás címre vagy QR-rel | Megoszthatja a saját címét vagy a hálózat és az ajánlott csomópont azonosítóját is tartalmazó QR-címet. Ezen az ágon az összeg a küldőnél adható meg. | [Fogadási cím és QR](../../integration/cake/README.md) |
| Csomópontválasztás | A tárca ellenőrzi a hálózatot és a jelöltek aláírt válaszait, majd a friss végleges állapot és a válaszidő alapján választ befogadót. A helymeghatározás opcionális. | [Mobil csomópontválasztás](../../integration/cake/README.md) |
| Küldés és jutalék | A küldő látja az összeget, az üzemeltetési díjat és a teljes terhelést, majd helyben aláír. A normál jutalék 0,50%, önként emelhető. A 0,25%-os ajánlatot a megfelelő hálózati szabály és jogosultság mellett kérheti. | [Díjak és próbautalások](13_KOZOSSEGI_PROFIL.md) |
| Közös jutalék | Az 50/50-es fizetési kérelmet a fogadó és a megnevezett fizető is jóváhagyja. Előre látható mindkét fél jutalékrésze és a nettó jóváírás. Ehhez a hálózaton is engedélyezni kell a megosztott jutalékot. | [Két jóváhagyású fizetés](13_KOZOSSEGI_PROFIL.md) |
| Egyenleg, előzmények és nyugta | Megnézheti a végleges és elkölthető egyenleget, a foglalásokat és a függő beérkezéseket. A bejövő és kimenő tételekben látható a másik cím, az összeg, a két díj és a megbízás azonosítója. A mentett megbízás nyugtája újra lekérhető. | [Egyenleg és előzmények](13_KOZOSSEGI_PROFIL.md) |

## Közösségi és gazdasági funkciók

| Funkció | Mit tehet a felhasználó? | Forrás |
|---|---|---|
| Névjegy | Magánszemélyként, vállalkozásként, segélyszervezetként vagy állami szereplőként piszkozatot menthet, előnézetet kérhet, jóváhagyhatja a közzététel díját, majd közzéteheti, frissítheti és visszavonhatja a profilt. | [Nyilvános profil](13_KOZOSSEGI_PROFIL.md) |
| Adathitelesítés és bizalom | Egy szervezet adatairól és megbízhatóságáról külön szavazhat. Az adatszavazathoz friss tulajdonosi aktivitás, a bizalmi szavazathoz a két tárca közötti végleges utalás kell. A saját voks módosítható és visszavonható. | [Szavazási feltételek](13_KOZOSSEGI_PROFIL.md) |
| Privát gazdasági kimutatás | Ellenőrizheti saját referenciaforgalmát, visszaosztási jogosultságát, a kizárásból hátralévő időt, valamint a megszerzett, kifizetett és függő járandóságát. | [Saját gazdasági adatok](13_KOZOSSEGI_PROFIL.md) |
| Önkéntes kilépés | Kiléphet a közösségi részvételből. A tárcája továbbra is küldhet és fogadhat. Kilépés után az alapjutalék 0%, az üzemeltetési díj megmarad. | [Kilépés és utalás](13_KOZOSSEGI_PROFIL.md) |

## Bolti fizetés és rendszerértesítés

| Funkció | Ellenőrzött állapot | Forrás |
|---|---|---|
| Két vásárló fizet ugyanannak a boltnak | A helyi és a távoli kapcsolatot modellező próbában két küldő ugyanazt a fogadási QR-címet használta. A bolt mind a 48 külön utalás véglegesítését ellenőrizte. | [Mérés és hálózati elrendezés](../../integration/cake/checks/paired_checkout/README.md) |
| Vásárlásonként egy fizethető QR | A külön fejlesztési ágon a fogadó aláírt QR-be teszi a címet, az összeget, a csomópontját és a fizetésazonosítót. Bármelyik tárca fizethet az első igazolt foglalásig. A mentett utalás újrapróbálásakor a tárca ellenőrzi, teljesítette-e már valaki a kérést. A tárcaoldali módosítás ezen a napon még összevonásra vár. | [Wallet #4](https://github.com/neero03gds-a11y/UCSN-Wallet/pull/4) |
| Foglalási értesítés bezárt Cake mellett | A teljes Cake alkalmazás iPhone-szimulátoros próbájában egy rendszerértesítés érkezett. Újranyitáskor egy bejövő tétel és 1 000 000 atom végleges egyenleg látszott. Fizikai iPhone-on az Apple APNs-szerverein át történő kézbesítés külön, még nyitott próba. | [Jegyzőkönyv és nyers eredmény](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/tests/2026-12-21-v2/cake-bezart-tarca.md) |

A csomagolt változatok és az aktuális fejlesztési ág külön verziók. A platformonként elvégzett próbákhoz és a hátralévő feladatokhoz lásd a [próbacsomagokat](12_CAKE_PROBACSOMAGOK.md) és a [tárca sprinttervét](05_SPRINTEK.md).
