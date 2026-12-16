# UCSN-próbatárca és a Coin helyi ellenőrzése

2026-12-16 · [English](../en/10_UCSN_TRIAL_WALLET.md) · [WS02](05_SPRINTEK.md#ws02) · [WS03](05_SPRINTEK.md#ws03) · [Első fizetési próba](09_HELYI_FIZETESI_PROBA.md)

**A fejlesztői Cake Walletben az új tárcák közül közvetlenül elérhető az UCSN-próba.** A két számozott teszttárca csak a megnyitott képernyő élettartamáig él. A próba nem hoz létre tartós Cake-bejegyzést, és nem ad valódi fogadási címet. Tényleges pénzt nem kezel.

## Kipróbálás

1. A [fejlesztői másolatban](09_HELYI_FIZETESI_PROBA.md#setup) válaszd az új tárca létrehozását, majd az **UCSN • Próbatárca** sort. Meglévő Cake-tárcából a **Beállítások → UCSN • Helyi próba** is használható. A helyreállítási és a hardvertárca-listába nem kerül UCSN-sor.
2. Az A tárca tesztazonosítója 0, a B tárcáé 1. Mindkettő 0,90000000 UCSN-ről indul. A jobb felső hálózati ikonnal az első jóváhagyás előtt választhatsz az R2-P9 v1, R2-P9 v2 és DAG-2 adatai közül. Az alapbeállítás R2-P9 v1. A váltás törli az előnézetet. Jóváhagyás után az alaphelyzetbe állítással kezdhetsz másik próbát.
3. Ellenőrizd az összeget, a jutalékot és a teljes terhelést. A **Próbafoglalás jóváhagyása** létrehozza a tesztkérelmet. A B tárcára váltva láthatod a függő beérkezést. A képernyőn a **Jóváírás szimulálása** gombbal léptethető a folyamat. A későbbi hálózati fogadás ettől független.

## Mit ellenőriztünk?

| Ellenőrzés | Eredmény |
|---|---|
| [Flutter és helyi előnézet](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49708637975) | 8 fizetési modellteszt, 6 felületi teszt és 6 kérelemteszt sikerült. |
| [Cake Wallet 6.6.1 Linux](https://github.com/neero03gds-a11y/UCSN-Wallet/actions/runs/49708062837) | A teljes alkalmazás ellenőrzése folyamatban. |
| [Tárca → Coin](../../integration/cake/tool/coin_check.py) | A Coin 18 érvényes kérelmet elfogadott és 246 módosított esetet elutasított. A kérelmek bájtsorozata megegyezett a Coin által előállított mintával. |
| Három helyi pénzügyi replika | Mind a 18 esetben egyezett az elkölthető, a foglalt és a könyvelt összeg a foglaláskor és a jóváírás után. A művelet megismétlése nem változtatta meg a már lezárt állapotot. |
| [Coin → tárca](../../integration/cake/tool/lab_receipts.dart) | A külön Dart-ellenőrző elfogadta mind a 18 teljes igazolássort. A 144 hibás vagy másik kérelemhez tartozó sor után a tárca foglalása változatlan maradt. |

A [18 eset](../../integration/cake/tool/lab_packets.dart) három hálózati változatot, két utalási irányt és három összeg–jutalék párost fed le. A 100 000 atomos utalásnál 50 bázisponttal a díj 500 atom. A küldőnek 89 899 500, a fogadónak 90 100 000 atomja marad. A 100 atomos próbákban 25 és 50 bázispont mellett egyaránt nulla a díj. A két választás mégis eltérő hitelesítő kódot ad. A külön üzemeltetési díj a rögzített Coin-mintában nulla.

A [tárca kódja](../../integration/cake/lib/ucsn_lab/lab_proof.dart) az `UCSN-payment-v2` formátumot használja. A HMAC-SHA256 kód a hálózat nevét, verzióját, változatát, genezislenyomatát és a kérelem hét mezőjét köti össze. A [Coin laborja](https://github.com/neero03gds-a11y/UCSN-Coin/blob/f03b594050f62849b1df4edf84d5b5b894fa99dd/simulations/computational/system_lab/execution.py) nyilvános mintakulcsokat használ. Ezekkel bárki előállíthatja a kódot, így az nem bizonyít tulajdonjogot.

## Az ellenőrzés határa

A teszt egyetlen, előre sorrendbe tett műveletet ad át a Coin eredeti pénzügyi kódjának. A három példány helyi üzenetsorral dolgozik. A teszt a foglalás, a terhelés és a jóváírás után bezárja, majd újranyitja az ideiglenes adatbázisokat. Az egyes lépésekhez tartozó két különböző szavazatot, a megelőző állapotot és a döntések egymásra hivatkozását a [visszaellenőrzés](../../integration/cake/tool/check_receipts.dart) az eredeti tárcaadatokból vizsgálja. A teszt a második kézbesítést és a késve érkező foglalást is kezeli.

Ez az ellenőrzés az első műveletre, a rögzített nyitóállapotra és a nyilvános laboradatokra érvényes. A képernyő nincs összekötve a tesztprogrammal. A hálózati sorrend, a működő csomóponthoz való újracsatlakozás, a tartós UCSN-tárcatípus, a privát kulcsos aláírás és a kulcsmentésből történő helyreállítás még nyitott. Lásd [WQ06](06_KERDESEK.md#wq06), [WQ07](06_KERDESEK.md#wq07) és [WQ10](06_KERDESEK.md#wq10).

## Megismétlés

A [Wallet 8099392](https://github.com/neero03gds-a11y/UCSN-Wallet/tree/8099392405d7296c4af4bd957c7a7e46c2a3dbe1) és a [Coin f03b594](https://github.com/neero03gds-a11y/UCSN-Coin/tree/f03b594050f62849b1df4edf84d5b5b894fa99dd) állapotával, Linux x64-en, Flutter 3.41.9 és Dart 3.11.5 mellett. A [helyi előkészítés](09_HELYI_FIZETESI_PROBA.md#setup) után az `integration/cake` könyvtárban futtasd. A Coin forrása csak olvasásra kell, a fájlokat a teszt ideiglenes könyvtárba írja.

```bash
set -e
work=$(mktemp -d)
git clone --branch prototype --single-branch https://github.com/neero03gds-a11y/UCSN-Coin.git "$work/coin"
git -C "$work/coin" checkout --detach f03b594050f62849b1df4edf84d5b5b894fa99dd
dart tool/lab_packets.dart > "$work/packets.ndjson"
python3 -B tool/coin_check.py "$work/coin" "$work/receipts.json" < "$work/packets.ndjson"
dart tool/check_receipts.dart "$work/receipts.json"
```
