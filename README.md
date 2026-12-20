# Professor Layton and the New World of Steam: Nederlandse vertaling

Een fanvertaling van *Professor Layton and the New World of Steam* (Steam-versie, Windows) naar het Nederlands.

- Alle teksten: verhaal, puzzels, hints, menu's, dagboek en meer.
- Plaatjes met tekst, zoals puzzelplaatjes, titels en het logo.
- Engelse maten in de puzzels (ounce, mijl, yard enzovoort) zijn omgezet naar metrische eenheden. De getallen zijn hetzelfde gebleven, dus de puzzels werken nog precies zo.

> Dit is een onofficiële fanvertaling. Ze is niet gemaakt door of in samenwerking met LEVEL-5.
> Je hebt je eigen, gekochte exemplaar van het spel nodig.

## Er zitten geen spelbestanden in

Dit pakket bevat alleen de Nederlandse teksten en de *verschillen* voor de plaatjes. Het installatieprogramma bouwt de mod op je eigen computer, uit je eigen exemplaar van het spel. Daarbij verandert er niets aan de bestaande spelbestanden. Er komen alleen 3 nieuwe bestanden bij in de map `Paks`:

```
L5LT_UE-Windows_NL_P.pak
L5LT_UE-Windows_NL_P.utoc
L5LT_UE-Windows_NL_P.ucas
```

## Installeren

1. Sluit het spel af.
2. Download dit pakket: klik op de groene knop **Code** en dan op **Download ZIP**.
3. Pak de zip uit, bijvoorbeeld op je bureaublad.
4. Dubbelklik op **`Installeer.bat`**.
   - Geeft Windows een waarschuwing ("Windows heeft uw pc beschermd")? Klik dan op *Meer info* en daarna op *Toch uitvoeren*.
   - Het installatieprogramma zoekt zelf naar het spel. Vindt het het spel niet, dan vraagt het je de spelmap aan te wijzen.
   - Tijdens de installatie wordt het hulpprogramma [retoc](https://github.com/trumank/retoc) gedownload. Daarvoor heb je internet nodig.
5. Start het spel en kies in het taalmenu **Nederlands**.

Nederlands staat in het spel op de plek van Duits. Wil je de Duitse tekst terug, verwijder dan de vertaling (zie hieronder).

## Na een update van het spel

Als het spel een update krijgt, start je `Installeer.bat` gewoon opnieuw. Meldt het installatieprogramma dat bestanden "afwijken van wat deze vertaling verwacht"? Dan is de vertaling nog niet aangepast aan die update. Kijk dan of er een nieuwere versie van dit pakket is.

## Verwijderen

Dubbelklik op **`Verwijder.bat`**. Dat haalt alleen de 3 bestanden van de vertaling weg.

## Inhoud van dit pakket

| Map of bestand | Wat het is |
|---|---|
| `vertaling/` | De Nederlandse teksten, per onderdeel van het spel (JSON) |
| `data/patches/` | Alleen de gewijzigde stukjes van de plaatjes |
| `data/manifest.json` | Welk spelbestand de basis is voor welk Nederlands plaatje, met controlegetallen |
| `data/LaytonNL.cs` | Code die de plaatjes en de teksttabel samenstelt |
| `installeer.ps1`, `Installeer.bat`, `Verwijder.bat` | Het installatieprogramma |
| `tools/maak_patch.py` | Script waarmee de patches gemaakt zijn (alleen voor makers) |

## Fouten gevonden?

Zie je een fout in de vertaling, een tekst die buiten beeld loopt of iets anders? Maak dan een *Issue* aan op deze GitHub-pagina. Vermeld erbij waar in het spel het was, bijvoorbeeld het hoofdstuk of het puzzelnummer.

## Dank

- [retoc](https://github.com/trumank/retoc) (MIT-licentie) voor het lezen en schrijven van de Unreal Engine-bestanden.
- De lettertypen in de Nederlandse plaatjes zijn Russo One en Lilita One (SIL Open Font License).
