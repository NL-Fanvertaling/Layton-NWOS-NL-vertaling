"""Maakt data/manifest.json en data/patches/*.gz voor het installatieprogramma.

Gebruik:  python -I maak_patch.py <mod_legacy_map> <originelen_map> <uitvoer_data_map>

- mod_legacy_map:   map met de aangepaste bestanden (L5LT_UE/Content/...)
- originelen_map:   dezelfde bestanden zoals ze in het spel staan (uitgepakt met
                    retoc to-legacy), plus eventueel Engelse varianten
- uitvoer_data_map: hier komen manifest.json en patches/

Per doelbestand wordt het meest gelijkende originele spelbestand gekozen en worden
alleen de verschillende stukken opgeslagen. Er gaan dus geen complete spelbestanden
in de patch.
"""
import gzip, hashlib, json, os, re, struct, sys

BLOK = 16


def sha(b):
    return hashlib.sha256(b).hexdigest()


def varianten(p):
    v = [p]
    for a, b in [('/de/', '/en/'), ('_de.', '_en.'), ('_de_', '_en_'), ('_DE.', '_EN.'),
                 ('_de', '_en'), ('_DE', '_EN')]:
        if a in p:
            v.append(p.replace(a, b))
    v.append(re.sub(r'_(de|DE)\.', '.', p))
    return list(dict.fromkeys(v))


def bereiken(src, doel):
    """Lijst (offset, bytes) zodat src (aangepast op lengte) -> doel."""
    basis = src[:len(doel)] + bytes(max(0, len(doel) - len(src)))
    uit = []
    i = 0
    n = len(doel)
    while i < n:
        if basis[i:i + BLOK] == doel[i:i + BLOK]:
            i += BLOK
            continue
        s = i
        while i < n and basis[i:i + BLOK] != doel[i:i + BLOK]:
            i += BLOK
        e = min(i, n)
        if uit and s - (uit[-1][0] + len(uit[-1][1])) <= BLOK:
            o = uit[-1][0]
            uit[-1] = (o, doel[o:e])
        else:
            uit.append((s, doel[s:e]))
    return uit


def main():
    mod, org, out = sys.argv[1:4]
    idx = {}
    for d, _, fs in os.walk(org):
        for f in fs:
            p = os.path.relpath(os.path.join(d, f), org).replace('\\', '/')
            idx[p.lower()] = p
    os.makedirs(os.path.join(out, 'patches'), exist_ok=True)
    items = []
    for d, _, fs in sorted(os.walk(mod)):
        for f in sorted(fs):
            full = os.path.join(d, f)
            p = os.path.relpath(full, mod).replace('\\', '/')
            doel = open(full, 'rb').read()
            beste = None
            for v in varianten(p):
                q = idx.get(v.lower())
                if not q:
                    continue
                src = open(os.path.join(org, q), 'rb').read()
                r = bereiken(src, doel)
                kosten = sum(len(b) for _, b in r)
                if beste is None or kosten < beste[0]:
                    beste = (kosten, q, src, r)
            if beste is None:
                sys.exit('Geen origineel gevonden voor ' + p)
            kosten, q, src, r = beste
            item = {'doel': p, 'bron': q, 'bron_sha256': sha(src), 'lengte': len(doel),
                    'doel_sha256': sha(doel)}
            if r:
                naam = '%04d.gz' % len(items)
                data = b''.join(struct.pack('<II', o, len(b)) + b for o, b in r)
                with gzip.open(os.path.join(out, 'patches', naam), 'wb', 9) as g:
                    g.write(struct.pack('<I', len(r)) + data)
                item['patch'] = naam
            items.append(item)
    json.dump({'versie': 1, 'bestanden': items}, open(os.path.join(out, 'manifest.json'), 'w',
              encoding='utf-8'), ensure_ascii=False, indent=1)
    print(len(items), 'bestanden,', sum(1 for i in items if 'patch' in i), 'met patch')


if __name__ == '__main__':
    main()
