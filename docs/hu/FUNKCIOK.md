# UCSN Wallet – funkciólista

2026. december 22. · A Cake Wallet UCSN fejlesztői változata, `codex/merchant-qr-finality` ág. A tárca helyben kezeli a kulcsot és a jóváhagyást. A foglalást, a végleges jóváírást és a gazdasági jogosultságokat az S05 zárt teszthálózat igazolja.

## Tárcakezelés és fizetés

| Funkció | Mit tehet a felhasználó? | Forrás |
|---|---|---|
| Saját tárca és helyreállítás | Saját címet és kulcsot hozhat létre, zárolhatja a tárat, jelmondattal titkosított mentést készíthet és másik eszközön visszaállíthatja. | [Tartós próbatárcák](11_TARTOS_PROBATARCAK.md) |
| Eszközfeloldás | Jelmondatos feloldás után engedélyezheti a Cake PIN-t vagy a beállított biometriát az adott eszközön. A mentés másik eszközön a jelmondattal nyitható meg. | [Eszközfeloldás](13_KOZOSSEGI_PROFIL.md) |
| Fogadás címre vagy QR-rel | Megoszthatja a saját címét vagy a hálózat és az ajánlott csomópont azonosítóját is tartalmazó QR-címet. A küldő beírhatja az összeget, vagy a QR tartalmazhatja. Az egyszer fizethető bolti kérelem külön aláírást kap. | [Fogadási cím és QR](../../integration/cake/README.md) |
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
| Vásárlásonként egy fizethető QR | A fogadó az összeget és a kérés azonosítóját is aláírja. Két jóváhagyás után egy fizető lát végleges nyugtát. A másik azt látja, hogy a kérést lefoglalták. | [Natív próba](../../integration/cake/checks/merchant_qr/2026-12-22-native.json) |
| Megszakítás a foglalás után | A bolt 1 000 000 függő atom mellett 0 végleges atomot látott. Helyreállás után az ismételt beadás ugyanazt a nyugtát adta, és mind a négy csomópont egyetlen jóváírást mutatott. | [Bolti ellenőrzés](../../integration/cake/checks/merchant_qr/README.md) |
| Foglalási értesítés bezárt Cake mellett | A teljes Cake alkalmazás iPhone-szimulátoros próbájában egy rendszerértesítés érkezett. Újranyitáskor egy bejövő tétel és 1 000 000 atom végleges egyenleg látszott. Fizikai iPhone-on az Apple APNs-szerverein át történő kézbesítés külön, még nyitott próba. | [Jegyzőkönyv és nyers eredmény](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/tests/2026-12-21-v2/cake-bezart-tarca.md) |

A csomagolt változatok és az aktuális fejlesztési ág külön verziók. A platformonként elvégzett próbákhoz és a hátralévő feladatokhoz lásd a [próbacsomagokat](12_CAKE_PROBACSOMAGOK.md) és a [tárca sprinttervét](05_SPRINTEK.md).

## Mi védi a fizetést?

| Helyzet és cél | Hogyan működik? | Mit kell még tudni? |
|---|---|---|
| A hálózati forgalomból ne lehessen kiolvasni az összeget és a címeket | A [távoli kapcsolat](../../integration/cake/keys/lib/ucsn_lab/ws03/secure_link.dart) legalább TLS 1.3-at kér. A tárca a profilban kapott tanúsítványt fogadja el, és a kapcsolat felépítése után a teljes DER-tartalmat is összeveti. | Hiányzó vagy idegen tanúsítványnál a küldés leáll. Sima TCP csak a gépen belüli, számmal megadott visszacsatolási címhez használható. A TLS végpontja olvassa a neki küldött adatot. |
| A tárca a megfelelő hálózat válaszát fogadja el | Az [S05 kliens](../../integration/cake/keys/lib/ucsn_lab/ws03/s05.dart) ellenőrzi a csomópont nyilvános tagkulcsát és a kéréshez kötött Ed25519-aláírást. Az aláírt bolti kérelmet a fogadó kulcsával ellenőrzi. | Az első kapcsolati profil a bizalom kiindulópontja. A próba során hitelesített SSH-kapcsolaton adtuk át. Az egyszerű QR-cím önmagában nem igazolja a kereskedő személyét. |
| A bolt és a fizető ugyanazt a fizetést tekintse lezártnak | A [bolti nyugta ellenőrzése](../../integration/cake/keys/lib/ucsn_lab/ws03/economy.dart) összeveti az eredeti megbízást, az összegeket, a fizetőt, a blokkot, a magasságot és az ellenőrzőpontot a hálózati igazolással. | A foglalás függő tétel. A végleges egyenleg csak az igazolt jóváírás után nőhet. A másik vevő foglalása nem eredményezhet saját sikerjelzést. |
| Átjáróhiba miatt ne vesszen el az eredmény | A [helyreállítás](../../integration/cake/keys/lib/ucsn_lab/ws03/recovery.dart) a kapcsolati profilban ismert, azonos hálózathoz tartozó címeket próbálja. A nyugta olvasásánál 900 ms után egy további útvonalat indíthat. Kapcsolati hibánál azonnal továbbléphet. | Csak olvasást indít párhuzamosan. Nem ír alá új fizetést, és nem módosítja a befogadót. A tartalék címnek előre ismertnek és elérhetőnek kell lennie. |
| Terhelés alatt se legyen téves sikertelenség vagy dupla fizetés | A [küldési felület](../../integration/cake/keys/lib/ucsn_lab/ws03/send_panel.dart) a mentett aláírás alapján keresi a nyugtát. Négy rövid, 95 ms-os várakozás után a lekérdezések közti szünet 2,5 másodpercig nő. A lekérdezési ciklus 45 másodperces időkerettel dolgozik. | Az időtúllépés bizonytalan eredmény. A korábbi függő állapot megmarad, és a nyugta újból lekérhető. Új ajánlat csak igazolt kimaradás után, új jóváhagyással használható. |
| A tesztkulcs maradjon meg a teljes lezárásig | A [páros próba](../../integration/cake/checks/desktop_pair/main.dart) helyi jelmondattal nyitja a külön [titkosított tárat](../../integration/cake/keys/lib/ucsn_lab/ws03/vault.dart). Az Argon2id kulcsszármaztatást és az AES-GCM titkosítást használó tár mellett a tárca külön menti a kérelmet, a megbízást és az igazolást. | Bezáráskor a memóriában lévő feloldókulcsot törli. A visszanyitható tárat nem törli automatikusan. Függő tétel vagy fennmaradó egyenleg mellett meg kell őrizni. A régi, már elveszett egyszeri kulcsot az új verzió nem állítja vissza. |
| Közvetlen tárcakapcsolatnál a válasz a névjegy tulajdonosától jöjjön | A [közvetlen névjegy](../../integration/cake/keys/lib/ucsn_lab/ws03/direct_card.dart) távoli eléréséhez helyi kiszolgálói tanúsítvány szükséges. A kliens a titkosított kapcsolaton egyszeri kihívást küld, majd összeveti az aláírt választ a közzétett névjeggyel. | A teszt ezt külön TLS-végpontokkal ugyanazon a gépen ellenőrizte. A tesztátjárón átadott QR esetében az átjáró hozzáfér a tartalomhoz. |

## Ellenőrzött állapot és kiadás

A [december 22-i eredmények](../../integration/cake/checks/merchant_qr/2026-12-22-halozat.md) a verziókat és a mérés határait is rögzítik. A TLS-t használó változatban [23 teszt, köztük 11 kötelező eset](../../integration/cake/checks/merchant_qr/network/tls-s05.json) sikerült. A két gépen három külön hálózaton 36 fizetést és 12 rendszerüzenetet ellenőriztünk.

Az [önálló iOS-tesztalkalmazás](../../integration/cake/checks/ios_trial/main.dart) kamerás QR-olvasást és külön jóváhagyást tartalmaz. Elkészült az aláíratlan iPhone ARM64-fordítás. A TestFlight-terjesztés, a fizikai kamera és a mobilinternet próbája még nyitott. A teljes Cake korábbi szimulátoros eredménye másik verzióra vonatkozik. A Wallet módosításai az [5. számú összevonási kérelemben](https://github.com/neero03gds-a11y/UCSN-Wallet/pull/5) követhetők.
