"""Analiza C: podatności spoza rejestru zaakceptowanych znalezisk przy bieżącej bazie Trivy.

Użycie: python3 ocena_c.py <plik .trivyignore> <katalog wyników>
"""
import json
import os
import re
import sys

ignore, wyniki = sys.argv[1], sys.argv[2]
rejestr = set()
for linia in open(ignore, encoding='utf-8'):
    m = re.match(r'\s*([A-Z]+-[\w-]+)', linia)
    if m:
        rejestr.add(m.group(1))

wersja = json.load(open(os.path.join(wyniki, 'trivy-wersja.json')))
raport = {'baza': wersja.get('VulnerabilityDB', {}), 'trivy': wersja.get('Version'), 'rejestr': len(rejestr), 'skany': {}}
for nazwa in ('fs', 'obraz'):
    plik = os.path.join(wyniki, nazwa + '.json')
    if not os.path.exists(plik):
        continue
    d = json.load(open(plik))
    wszystkie, nowe = set(), {}
    for wynik in d.get('Results') or []:
        for v in wynik.get('Vulnerabilities') or []:
            wszystkie.add(v['VulnerabilityID'])
            if v['VulnerabilityID'] not in rejestr:
                nowe.setdefault(v['VulnerabilityID'], {
                    'istotnosc': v.get('Severity'), 'opublikowano': v.get('PublishedDate'), 'pakiety': set()})
                nowe[v['VulnerabilityID']]['pakiety'].add(f"{v['PkgName']} {v['InstalledVersion']} -> {v.get('FixedVersion')}")
    raport['skany'][nazwa] = {
        'identyfikatory': len(wszystkie),
        'z_rejestru': len(wszystkie & rejestr),
        'spoza_rejestru': len(nowe),
        'lista': {k: {**w, 'pakiety': sorted(w['pakiety'])} for k, w in sorted(nowe.items())},
    }
json.dump(raport, open(os.path.join(wyniki, 'ocena-c.json'), 'w'), ensure_ascii=False, indent=1)
print(json.dumps({'baza': raport['baza'], 'rejestr': raport['rejestr'],
                  'skany': {k: {x: y for x, y in v.items() if x != 'lista'} for k, v in raport['skany'].items()}},
                 ensure_ascii=False, indent=1))
for k, v in raport['skany'].items():
    for vid, w in v['lista'].items():
        print(k, vid, w['istotnosc'], w['opublikowano'], '; '.join(w['pakiety']))
