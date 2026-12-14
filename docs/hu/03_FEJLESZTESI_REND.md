# Dokumentációs és fejlesztési rend

2026-12-14 · projektgazdai irány: külön tároló, egyelőre csak ötletgyűjtés.

- Az UCSN-Coin gazdasági döntései, kutatási dokumentációja, tényleges kódja és kapcsolódó bizonyítékai saját státuszuk szerint irányadók. [Forrástérkép](https://github.com/neero03gds-a11y/UCSN-Coin/blob/main/docs/hu/09_AKTUALIS_FORRASOK.md).
- Az eltérést helyben jelölni kell, közvetlen hivatkozással; eredeti történeti szöveg és korábbi döntések megőrzendők. A kód nem írhatja felül hallgatólagosan az elfogadott szabályokat.
- PROPOSED, ACCEPTED, SUPERSEDED, IMPLEMENTED és VERIFIED külön állapot. A mérések csak igazolt hatókörükben értelmezhetők.
- Magyar elsődleges, angol tartalmilag egyező. Minden új ötlet kapjon azonosítót, dátumot, státuszt és forrást; jóváhagyás szükséges az elfogadott szabályok megváltoztatásához.
- A tárcakutatás követi a hálózat alakulását: nyitott tárcaazonosítás, tranzakcióformátum, aláírás, állapotbizonyítás, API és gazdasági állapot leképezése. Ezek nem rögzíthetők véglegesnek a hálózati specifikáció előtt.
- A jelenlegi dokumentációs szakaszban nincs alkalmazáskód, fork, új tesztfutás vagy hálózati módosítás. A folyamatban lévő UCSN-Coin I1–I6/T10 integráció és későbbi I7 nem változik. Az implementáció megkezdése külön egyeztetendő.
- Későbbi sorrend (javaslat): kompatibilitási felmérés → közös adapter és teszthálózati prototípus → felhasználói felület → ellenőrzés és platformtesztek → kiadási döntés.
- A POST-R001 kommunikációs és pénzügyi szolgáltatói integrációk csak működőképes alapverzió után kutatandók.
- A projekt saját anyagainak javasolt licence MIT; átvett kódra az upstream feltételek és értesítések megmaradnak.
