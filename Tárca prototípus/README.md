# Tárca prototípus · Wallet prototype

[English](#english)

A teljes Cake Wallet felületét használó WS03 tesztcsomagok. Nyisd meg a gépedhez tartozó mappát.

| Platform | Csomag |
| --- | --- |
| [Windows](Windows/) | Windows x64 |
| [macOS](macOS/) | Apple silicon, például M1 |
| [IOS](IOS/) | iPhone-szimulátor Apple silicon Macen |

A Cake Beállítások menüjében az **UCSN • Tartós próbatárcák** sor nyitja meg a próbát. Használj külön tesztfelhasználót vagy üres szimulátort, mert az alkalmazás a Cake azonosítóját használja. Az ünnepi próba útvonala Windows → iPhone-szimulátor → Windows, külön visszaállítással a natív macOS-alkalmazásban.

[Magyar telepítési és mentési próbaútmutató](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/ws03/cake-native-trial-packages/docs/hu/12_CAKE_PROBACSOMAGOK.md)

**WS06 fejlesztői változat.** A fejlesztői tárcában kipróbálható a profil közzététele, a kétféle szavazás és az utalási díj ellenőrzése a küldő részvétele alapján. Az utalás összege atomban és UCSN-ben is megadható. A végleges nyugta mindkét fél összegét és a díjakat is mutatja. A fenti letöltések a WS03-hoz tartoznak. [WS06 funkciók és tesztelés](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/b0ff165ba316860f107a2e09f9036f6898e181bd/docs/hu/13_KOZOSSEGI_PROFIL.md)

## Funkciók és beállítások

A **WS03** helyi tárcatára több próbatárcát kezel. A feloldáshoz legalább 12 karakteres jelmondat kell. Bezáráskor és háttérbe lépéskor a tárcatár zárolódik. A titkosított mentés az összes felvett próbatárcát és az aktív kiválasztást is tartalmazza. Üres tárcatárba az eredeti jelmondattal állítható vissza. A PIN, a biometrikus feloldás, az operációs rendszer kulcstára és az élő hálózati címek még nyitott fejlesztések.

- [A WS03 használata, tárolása és igazolt tesztjei](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/ws03/cake-native-trial-packages/docs/hu/11_TARTOS_PROBATARCAK.md)
- [A teljes UCSN-tárca funkciói, beállításai és tervezési döntései](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/main/docs/hu/01_OTLETJEGYZEK.md)
- [A fejlesztési sorrend és az egyes sprintek elfogadási feltételei](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/ws03/cake-native-trial-packages/docs/hu/05_SPRINTEK.md)

## English

These WS03 packages open the full Cake Wallet interface. Choose [Windows x64](Windows/#english), [macOS on Apple silicon](macOS/#english) or the [iPhone simulator on Apple silicon](IOS/#english). Each platform folder contains its installation instructions. Once a package passes the launch check on a fresh host, its ZIP and checksum manifest appear in that folder.

After Cake onboarding, open **Settings → UCSN • Tartós próbatárcák**. The trial screen uses Hungarian labels. Use a dedicated test account or an empty simulator because these builds inherit Cake's application ID. Create or unlock the vault with a passphrase of at least 12 characters. Closing the screen or moving the app to the background locks the vault. The encrypted backup contains all trial wallets and the active selection. Restore it to an empty vault with the original passphrase. PIN, biometrics, OS keychain integration and live network addresses remain open development items.

**WS06 development build.** The development wallet supports profile publication, two independent votes and transfer fee checks based on sender participation. Transfers accept atoms or UCSN. The final receipt shows the recipient credit, sender debit and both fees. The downloads above are WS03 builds. [WS06 features and tests](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/b0ff165ba316860f107a2e09f9036f6898e181bd/docs/en/13_COMMUNITY_PROFILE.md)

The holiday acceptance test transfers an encrypted backup from Windows to the iPhone simulator and back to Windows, and checks a separate restore on native macOS.

- [WS03 wallet functions, storage and test results](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/ws03/cake-native-trial-packages/docs/en/11_PERSISTENT_TRIAL_WALLETS.md)
- [Wallet functions, settings and design decisions](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/main/docs/en/01_IDEA_REGISTER.md)
- [Sprint plan and acceptance criteria](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/ws03/cake-native-trial-packages/docs/en/05_SPRINTS.md)
- [Installation, backup and restore guide](https://github.com/neero03gds-a11y/UCSN-Wallet/blob/ws03/cake-native-trial-packages/docs/en/12_CAKE_TRIAL_PACKAGES.md)
