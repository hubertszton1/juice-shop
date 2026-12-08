# Plan badań uzupełniających (08.12.2026)

Plik zapisano przed uruchomieniem pomiarów opisanych poniżej. Badanie główne (sesja 06.12.2026) i hipotezy H1–H3 pozostają bez zmian. Analizy uzupełniające nie zmieniają rozstrzygnięcia hipotez. Pokazują granice skuteczności bramek i uzupełniają pomiar czasu oraz fałszywych zatrzymań.

Warunki stałe jak w badaniu głównym, jeśli opis analizy nie mówi inaczej: zestaw wersji V1, reguły semgrep-rules a5ad1714f00c9f7fde980cab0ea1d6dc6d414fd2 (katalogi javascript i typescript), baza Trivy z klucza trivy-db-badanie, zatwierdzenie startowe 55b0f81 (znacznik scenariusze-start). Przebiegi uruchamiane ręcznie wywołuje przepływ pomocniczy (workflow_dispatch tokenem GITHUB_TOKEN). Każdy wynik raportuje się bez względu na kierunek.

## A. Reguły bramki B1 na podatnościach oznaczonych przez autorów Juice Shop

Pytanie: jaką część podatności, które autorzy Juice Shop oznaczyli w kodzie, wykrywa zestaw reguł bramki B1 i jak wypada wobec CodeQL na tym samym zatwierdzeniu.

Materiał: znacznik v20.2.0 (5658473).
- Fragmenty kodu oznaczone komentarzami vuln-code-snippet (start, end, vuln-line), poza katalogiem data/static/codefixes. Jednostką jest wyzwanie (klucz po znaczniku).
- Warianty poprawek w data/static/codefixes: plik z przyrostkiem _correct to poprawka poprawna, pozostałe to błędne.
- Klasa wyzwania: pole category w data/static/challenges.yml. Wyniki podaje się dla każdej klasy osobno.

Narzędzia:
- Semgrep 1.186.0 z obrazu bramki (skrót jak w potok-pr.yml), pełny skan bez porównania z gałęzią bazową, dwa przebiegi: z progiem ERROR (jak w bramce) i bez progu.
- CodeQL: istniejąca analiza 2292444688 (refs/tags/v20.2.0, 02.12.2026), eksport SARIF bez ponownego uruchamiania.

Miary:
- Wyzwanie wykryte: co najmniej jedno znalezisko obejmuje wiersz oznaczony vuln-line (miara główna); pomocniczo – znalezisko w obrębie fragmentu start–end.
- Warianty poprawek: odsetek błędnych zgłoszonych i odsetek poprawnych zgłoszonych. Pliki, których narzędzie nie przetworzyło (błąd składni), podaje się osobno i nie wlicza do mianownika.
- Znaleziska poza oznaczonymi fragmentami: liczba i lista w aneksie, bez klasyfikacji.

Sprawdzenie dodatkowe: plik routes/ping.ts ze scenariusza S2 w dwóch wersjach importu, child_process i node:child_process, z regułami bramki. W etapie 8 scenariusz S2 zapisano bez przedrostka node:, bo z przedrostkiem reguła detect-child-process nie zgłaszała znaleziska. Sprawdzenie dokumentuje tę obserwację w przebiegu GitHub Actions.

Pilotaż: 08.12.2026 przed zapisaniem planu wykonano pilotaż w zewnętrznym środowisku (Semgrep 1.186.0 z PyPI, te same reguły, próg ERROR). Wynik pilotażu: 34 wyzwania z oznaczonym fragmentem, 5 wykrytych (SQL injection w routes/search.ts:23 i routes/login.ts:34); poprawne warianty zgłoszone 0 z 25; błędne warianty SQL injection 4 z 4. Wynik był znany przy zapisie miar. Raportuje się wynik przebiegu w GitHub Actions.

## B. Fałszywe zatrzymania na zatwierdzeniach projektu macierzystego (opcjonalnie, jeśli starczy czasu)

Materiał: 50 kolejnych zatwierdzeń bez scaleń, kończących się na v20.2.0 (git rev-list --no-merges --max-count=50 v20.2.0).

Procedura: dla każdego zatwierdzenia Semgrep jak w bramce B1 (próg ERROR, porównanie z rodzicem) i Gitleaks jak w bramce B1 (zakres rodzic..zatwierdzenie). B2 i B4 nie są oceniane: projekt nie przechowuje plików blokady, a zatwierdzenia nie zmieniają katalogów infra ani k8s.

Klasyfikacja każdego zatrzymania, ręcznie, z uzasadnieniem w arkuszu: prawdziwe, jeśli znalezisko wskazuje podatność albo sekret (także celowy w Juice Shop, np. kod wyzwania); fałszywe w przeciwnym razie.

Miara: liczba zatwierdzeń zatrzymanych, w tym fałszywie.

## C. Dryf bazy podatności Trivy

Pytanie: ile podatności zgłosiłyby bramki B2 i B3 na niezmienionym kodzie po aktualizacji bazy, czyli ile zmian zatrzymałyby bez związku z ich treścią.

Procedura: Trivy 0.76.2 (suma SHA-256 jak w potokach), bieżąca baza pobrana w przebiegu, bez zapisu do pamięci podręcznej badania. Flagi jak w B2 i B3: --scanners vuln --severity HIGH,CRITICAL --ignore-unfixed. Cele: pliki blokady z zatwierdzenia 55b0f81 (trivy fs) i wykaz SBOM z przebiegu wydania 47650225444 (trivy sbom).

Miara: liczba identyfikatorów spoza 57 identyfikatorów z .trivyignore (porównanie list identyfikatorów, bez względu na datę wygaśnięcia) oraz data UpdatedAt bazy. Pomiar pierwszy 08–09.12.2026, kolejne co 2–3 dni do złożenia pracy, co najmniej cztery.

## D. Macierz scenariusz × bramka

Pytanie: ile bramek wykrywa każdy scenariusz, a nie tylko która zatrzymała go pierwsza.

Źródła: dla B1, B2 i B4 – wyniki wymaganych kontroli z sesji 06.12 (check-runs żądań scalenia #14–#21); dla B3 – potok wydania uruchomiony na gałęziach scenariusz/s1, s2, s3, s4, s5, s7, s8 i s11 (S0 i S6 mają przebieg z 06.12). Zadanie wdrozenie zostanie odrzucone przez regułę środowiska release (tylko main) i nie jest oceniane. Dla B5 – scenariusze S9 i S10 z sesji.

Miara: dla każdego scenariusza i bramki: wykrycie, brak wykrycia albo nie dotyczy.

Uzupełnienie (08.12.2026, przed uruchomieniem): żądanie scalenia dla gałęzi scenariusz/s6, zamknięte bez scalania. W sesji 06.12 S6 nie przeszedł przez potok żądania scalenia (odstępstwo 2 w tabeli 7), więc wyniki B1, B2 i B4 dla S6 nie były znane.

## E. Powtórzenia potoku żądania scalenia S0

Procedura: cztery ponowne otwarcia żądania scalenia #22 (to samo zatwierdzenie e25d6801f, gałąź main bez zmian), każde zamknięte po przebiegu.

Miara: czas przebiegu potok-pr i czasy zadań; razem z przebiegiem 47605365532 mediana, minimum i maksimum z pięciu przebiegów. Wersję obrazu maszyny zapisuje się dla każdego przebiegu.

## F. Pełny łańcuch dla zmiany neutralnej (sesja Azure)

Procedura: pięć cykli. W cyklu: żądanie scalenia ze zmianą S0 na bieżącym main, scalenie zaraz po zakończeniu wymaganych kontroli, potok wydania uruchomiony scaleniem, żądanie scalenia cofające zmianę, scalenie, potok wydania. Daje to dziesięć pomiarów zmian neutralnych. Potok bazowy uruchamia się na gałęzi scenariusz/... wskazującej to samo zatwierdzenie co każde wydanie.

Miary: czas dostarczenia jak w 3.5 (suma czasu potoku żądania scalenia i potoku wydania) oraz czas od startu potoku żądania scalenia do gotowości podów, z oczekiwaniem na scalenie; narzut bramek jako różnica median; fałszywe zatrzymania w dziesięciu przebiegach. Minuty maszyn jako suma czasów zadań.

## G. Testy kontroli przyjęcia (sesja Azure)

Procedura: próby bez zapisu (kubectl apply --dry-run=server) w przestrzeni juice-shop pięciu podów z obrazem z rejestru projektu wskazanym skrótem:
1. pod zgodny z poziomem Restricted (kontekst bezpieczeństwa jak w manifeście aplikacji);
2. pod 1 z privileged: true;
3. pod 1 z woluminem hostPath;
4. pod 1 bez pola allowPrivilegeEscalation;
5. pod 4 bez runAsUser (pozostaje runAsNonRoot: true).

Oczekiwanie zapisane przed testem, na podstawie szablonu K8sAzureV3NoPrivilegeEscalation: pod 1 przyjęty, pody 2–4 odrzucone, pod 5 przyjęty. Miara: decyzja klastra i nazwy zasad w odmowie.
