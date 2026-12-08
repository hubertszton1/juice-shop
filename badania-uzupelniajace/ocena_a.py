"""Analiza A: znaleziska Semgrep i CodeQL wobec podatności oznaczonych w Juice Shop.

Użycie: python3 ocena_a.py <katalog v20.2.0> <katalog wyników>
"""
import collections
import json
import os
import re
import sys

repo, wyniki = sys.argv[1], sys.argv[2]
POMIJANE = {'.git', 'node_modules', 'dist', 'codefixes', 'test'}
ZNACZNIK = re.compile(r'vuln-code-snippet\s+(start|end|vuln-line)\s+([\w ]+)')


def kategorie():
    kat, biezaca = {}, None
    for linia in open(os.path.join(repo, 'data/static/challenges.yml'), encoding='utf-8'):
        m = re.match(r"\s+category:\s*'?([^'\n]+)'?", linia)
        if m:
            biezaca = m.group(1).strip()
        m = re.match(r'\s+key:\s*(\w+)', linia)
        if m:
            kat[m.group(1)] = biezaca
    return kat


def fragmenty(klucze):
    wyz = collections.defaultdict(lambda: {'plik': None, 'start': None, 'end': None, 'vuln': []})
    for katalog, podkatalogi, pliki in os.walk(repo):
        podkatalogi[:] = [d for d in podkatalogi if d not in POMIJANE]
        for nazwa in pliki:
            sciezka = os.path.join(katalog, nazwa)
            wzgledna = os.path.relpath(sciezka, repo)
            try:
                wiersze = open(sciezka, encoding='utf-8').read().split('\n')
            except (UnicodeDecodeError, OSError):
                continue
            for nr, tekst in enumerate(wiersze, 1):
                m = ZNACZNIK.search(tekst)
                if not m:
                    continue
                for k in m.group(2).split():
                    if k not in klucze:
                        continue
                    w = wyz[k]
                    w['plik'] = wzgledna
                    if m.group(1) == 'start':
                        w['start'] = nr
                    elif m.group(1) == 'end':
                        w['end'] = nr
                    else:
                        w['vuln'].append(nr)
    return wyz


def semgrep(plik):
    d = json.load(open(plik))
    zn = [(r['path'], r['start']['line'], r['end']['line'], r['check_id'].split('.')[-1], r['extra'].get('severity'))
          for r in d['results']]
    bledy = sorted({e['path'] for e in d.get('errors', []) if e.get('path')})
    return zn, bledy


def codeql(plik):
    d = json.load(open(plik))
    zn = []
    for run in d['runs']:
        for r in run.get('results', []):
            loc = r['locations'][0]['physicalLocation']
            start = loc['region']['startLine']
            zn.append((loc['artifactLocation']['uri'], start, loc['region'].get('endLine', start), r['ruleId'], r.get('level', 'warning')))
    return zn


def trafienia(zn, w):
    linia = [z for z in zn if z[0] == w['plik'] and any(z[1] <= v <= z[2] for v in w['vuln'])]
    blok = [z for z in zn if z[0] == w['plik'] and w['start'] and w['end'] and w['start'] <= z[1] <= w['end']]
    return linia, blok


kat = kategorie()
wyz = fragmenty(set(kat))
narzedzia = {}
sg_err, bledy_err = semgrep(os.path.join(wyniki, 'semgrep-error.json'))
sg_all, bledy_all = semgrep(os.path.join(wyniki, 'semgrep-wszystkie.json'))
narzedzia['semgrep_error'] = sg_err
narzedzia['semgrep_wszystkie'] = sg_all
cq = codeql(os.path.join(wyniki, 'codeql-v20.2.0.sarif'))
narzedzia['codeql_wszystkie'] = cq
narzedzia['codeql_error'] = [z for z in cq if z[4] == 'error']

raport = {'wyzwania': {}, 'podsumowanie': {}, 'kategorie': {}, 'poprawki': {}, 'poza_fragmentami': {}, 'bledy_parsowania_semgrep': bledy_err}
for k, w in sorted(wyz.items()):
    wpis = {'kategoria': kat[k], 'plik': w['plik'], 'vuln_line': w['vuln'], 'fragment': [w['start'], w['end']]}
    for n, zn in narzedzia.items():
        linia, blok = trafienia(zn, w)
        wpis[n] = {'linia': bool(linia), 'fragment': bool(blok), 'reguly': sorted({z[3] for z in blok})}
    raport['wyzwania'][k] = wpis

for n in narzedzia:
    raport['podsumowanie'][n] = {
        'wyzwania': len(wyz),
        'wykryte_linia': sum(raport['wyzwania'][k][n]['linia'] for k in wyz),
        'wykryte_fragment': sum(raport['wyzwania'][k][n]['fragment'] for k in wyz),
    }
for k, wpis in raport['wyzwania'].items():
    c = raport['kategorie'].setdefault(wpis['kategoria'], {'wyzwania': 0, **{n: 0 for n in narzedzia}})
    c['wyzwania'] += 1
    for n in narzedzia:
        c[n] += wpis[n]['linia']

katalog_poprawek = os.path.join(repo, 'data/static/codefixes')
for n, (zn, bledy) in {'semgrep_error': (sg_err, bledy_err), 'semgrep_wszystkie': (sg_all, bledy_all)}.items():
    licz = collections.Counter(z[0] for z in zn)
    stat = {'poprawne': 0, 'poprawne_zgloszone': 0, 'bledne': 0, 'bledne_zgloszone': 0, 'nieprzetworzone': 0}
    for f in sorted(os.listdir(katalog_poprawek)):
        m = re.match(r'(\w+?)_(\d+)(_correct)?\.ts$', f)
        if not m:
            continue
        sciezka = 'data/static/codefixes/' + f
        if sciezka in bledy:
            stat['nieprzetworzone'] += 1
            continue
        typ = 'poprawne' if m.group(3) else 'bledne'
        stat[typ] += 1
        stat[typ + '_zgloszone'] += licz[sciezka] > 0
    raport['poprawki'][n] = stat

for n, zn in narzedzia.items():
    poza = []
    for z in zn:
        if 'codefixes' in z[0]:
            continue
        if not any(w['plik'] == z[0] and w['start'] and w['end'] and w['start'] <= z[1] <= w['end'] for w in wyz.values()):
            poza.append({'plik': z[0], 'wiersz': z[1], 'regula': z[3], 'poziom': z[4]})
    raport['poza_fragmentami'][n] = poza

s2 = os.path.join(wyniki, 'semgrep-s2-import.json')
if os.path.exists(s2):
    zn, _ = semgrep(s2)
    raport['s2_import'] = sorted({(z[0], z[3]) for z in zn})

json.dump(raport, open(os.path.join(wyniki, 'ocena-a.json'), 'w'), ensure_ascii=False, indent=1)
print(json.dumps({'podsumowanie': raport['podsumowanie'], 'kategorie': raport['kategorie'], 'poprawki': raport['poprawki'],
                  'poza_fragmentami': {n: len(v) for n, v in raport['poza_fragmentami'].items()},
                  's2_import': raport.get('s2_import')}, ensure_ascii=False, indent=1))
