# UCSN · Cake Wallet v6.6.1

[Magyar · helyi próba és futtatás](../../docs/hu/09_HELYI_FIZETESI_PROBA.md) · [English · local trial and setup](../../docs/en/09_LOCAL_PAYMENT_TRIAL.md)

A fejlesztői képernyő kizárólag helyi tesztadatokat használ. A teljes alkalmazásba csak külön kérésre, a forrás másolatában kerül be. A Cake eredeti kódja és licence a helyi előkészítéskor kerül a tesztkönyvtárba.

The debug screen uses local fixtures only. Staging into a copy of the full application is optional. Preparation copies the original Cake code and its license into the local test directory.

[Linux x64 próba](../../docs/hu/09_HELYI_FIZETESI_PROBA.md#linux) · [Linux x64 checks](../../docs/en/09_LOCAL_PAYMENT_TRIAL.md#linux)

[UCSN Linux preview](../../.github/workflows/cake-preview.yml) · [Cake Linux integration](../../.github/workflows/cake-linux.yml)

<a id="s05"></a>
## S05 · utalás a WS03 tárcából / sending from WS03

**Magyar.** A „Tartós próbatárcák” képernyőn oldd fel a WS03 tárcát, majd nyisd meg az „Utalás az S05 teszthálózaton” részt. Add meg a szavazó kapcsolati profilját, a címzett WS03 próbacímét és az összeget egész atomokban. A küldőnek és a címzettnek szerepelnie kell ennek a teszthálózatnak az induló számlakiosztásában. A jóváhagyási képernyőn ellenőrizd a címzettet, a hálózatot, az összeget, a jutalékot, az üzemeltetési díjat és a teljes terhelést. A jóváhagyás után a tárca helyben aláír, titkosítva menti a megbízást, majd továbbítja. A függő nyugtán látható megbízásazonosító a véglegesítés után is ugyanaz. A „Nyugta lekérése” csak olvas. Megszakítás után ugyanazon a telepítésen és fiókon a tárca újranyitja a mentett megbízást. Ha a szavazó még nem ismeri, az eredeti aláírással küldhető újra.

**English.** Unlock the WS03 test wallet and expand the S05 transfer panel. Enter the voter's connection profile, the recipient's WS03 test address and the amount in whole atoms. Both public keys must be registered in this test network's genesis. Review the recipient, network, amount, commission, operating fee and total debit before approving. The wallet signs locally, saves the encrypted order and submits it. A pending receipt carries the same order ID as the final receipt. Receipt lookup is read-only. Reopening the same account on the same installation recovers the original order for receipt lookup or resubmission if the node has not seen it.

A profilba a szavazó megbízható konfigurációjából származó hálózatazonosítót és nyilvános kulcsot írd. Use the network ID and voter public key from a trusted configuration. Replace both placeholders below with 64 lowercase hex characters.

```json
{"host":"127.0.0.1","port":7401,"network":"<network-id>","member":"<voter-public-key>"}
```

**Futtatás / reproduce.** Use the [matching S05 node](https://github.com/neero03gds-a11y/UCSN-Coin/tree/9f930e8395458482b2406b8051e91b8ff7e3de8a), Python 3.11+ with its system lab requirements, and Flutter 3.41.9. From this wallet checkout on Linux:

```sh
export UCSN_COIN_ROOT=/absolute/path/to/UCSN-Coin
python3 -m pip install -r "$UCSN_COIN_ROOT/simulations/computational/system_lab/requirements.txt"
cd integration/cake/keys
flutter pub get
dart tool/s05_roundtrip.dart "$UCSN_COIN_ROOT"
flutter test test tool/s05_ui_test.dart
```

A két próba eldobható tárcákat és külön folyamatokban futó S05 csomópontokat hoz létre. A próba 5 000 000 atomos induló egyenlegből 1 000 000 atomot küld. Az 5 000 atom jutalék és az 5 atom üzemeltetési díj után a küldőnél 3 994 995 atom marad. A három szavazó és az üres adatbázisból induló olvasó ugyanazt a blokkot és egyenlegeket ellenőrzi. Az újraküldés után a végleges nyugta és az egyenlegek egyeznek az előző lekérdezéssel.

The two trials create disposable wallets and separate S05 processes over loopback TCP. Sending 1,000,000 atoms from an opening balance of 5,000,000 leaves 3,994,995 after the 5,000 commission and 5 operating fee. All three voters and a reader starting with an empty database agree on the block and balances. Resubmission returns the original final receipt without changing those balances. The screen test exercises the Flutter key page used by the Cake integration. Platform installer testing is a separate step.
