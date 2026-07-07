# Audyt kodu i pipeline'u — darn-content-gap-analyzer (v3.2.3)

Data audytu: 2026-07-07. Zakres: cały kod repozytorium — SKILL.md, 17 plików referencyjnych, install.sh, SETUP-CLAUDE-AI.md (Cloudflare Worker), evals, README/CHANGELOG/CONTRIBUTING — oraz logika pipeline'u analitycznego (fazy D0–D5, T0–T5, wspólne 6–8).

Legenda priorytetów: 🔴 krytyczne (psuje działanie lub wprowadza użytkownika w błąd) · 🟠 istotne (niespójność, która zmienia wynik analizy) · 🟡 drobne · 🔵 optymalizacja/rozwój.

> **Status (2026-07-07, v3.3.0):** pozycje 1–10 z sekcji 9 zostały wdrożone w tej samej gałęzi — patrz `CHANGELOG.md` → `[3.3.0]`. Otwarte pozostają: runner do evali (pkt 7.4), eval przypadków mixed-mode (7.5), progi Demand per rynek (7.6), krok seasonality (7.7), historyczne wpisy CHANGELOG sprzed 3.2.3 (7.9 — dodano jedynie notę).

---

## 1. Podsumowanie wykonawcze

Skill jest metodologicznie dojrzały — semantyka `target1`/`target2` w gap mode jest udokumentowana poprawnie (najczęstszy błąd w tego typu narzędziach), kody lokalizacji DataForSEO są prawidłowe, reguły uczciwości ("honesty rules") i kontrola budżetu to wzorcowe praktyki. Struktura (cienki SKILL.md + referencje ładowane na żądanie) jest zgodna z zaleceniami Anthropic.

Główne problemy to **rozjazdy między plikami, które opisują to samo w dwóch miejscach**: koszty faz Domain Mode różnią się między SKILL.md a domain-mode-workflow.md nawet 10–40×, kryteria Tier 1 i bonusy co-occurrence są zdefiniowane inaczej w trzech plikach, a dwie z trzech ścieżek instalacji opisanych w README nie działają. Do tego nazwy narzędzi MCP w całej dokumentacji **nie zgadzają się z rzeczywistymi nazwami oficjalnego serwera DataForSEO MCP** (zweryfikowano na żywym serwerze).

Żaden z problemów nie jest trudny do naprawy — większość to konsolidacja "jednego źródła prawdy" + prosty skrypt walidacyjny w CI, który zapobiegnie regresji.

---

## 2. Błędy krytyczne 🔴

### 2.1. Nazwy narzędzi MCP niezgodne z rzeczywistym serwerem DataForSEO

Cała dokumentacja (SKILL.md, endpoints.md, domain/topic-mode-workflow.md, setup.md) używa nazw z sufiksem `_live` i innym rozmieszczeniem członu `google`, których **oficjalny serwer DataForSEO MCP nie eksponuje** (zweryfikowano na podłączonym serwerze `mcp.dataforseo.com`):

| W dokumentacji skilla | Rzeczywista nazwa narzędzia MCP |
|---|---|
| `dataforseo_labs_google_domain_intersection_live` | `dataforseo_labs_google_domain_intersection` |
| `serp_google_organic_live_advanced` | `serp_organic_live_advanced` |
| `dataforseo_labs_google_bulk_keyword_difficulty_live` | `dataforseo_labs_bulk_keyword_difficulty` |
| `dataforseo_labs_google_ranked_keywords_live` | `dataforseo_labs_google_ranked_keywords` |
| `dataforseo_labs_google_keyword_suggestions_live` | `dataforseo_labs_google_keyword_suggestions` |
| `dataforseo_labs_google_related_keywords_live` | `dataforseo_labs_google_related_keywords` |
| `dataforseo_labs_google_competitors_domain_live` | `dataforseo_labs_google_competitors_domain` |
| `dataforseo_labs_locations_and_languages` | brak takiego narzędzia (jest m.in. `serp_locations`) |

Claude zwykle dopasuje nazwę rozmyto, ale: (a) instrukcja weryfikacji w setup.md („Claude should list tools like `dataforseo_labs_google_domain_intersection_live`") każe użytkownikowi oczekiwać nazw, których nigdy nie zobaczy; (b) przy wielu podłączonych serwerach MCP rośnie ryzyko nietrafionych wywołań. **Fix:** globalna zamiana nazw + adnotacja, że nazwy mogą się różnić między serwerem oficjalnym a `dataforseo-mcp-server` (npm).

### 2.2. Sprzeczne koszty faz Domain Mode (rozjazd do 40×)

| Faza | SKILL.md | domain-mode-workflow.md | endpoints.md (per call) |
|---|---|---|---|
| D1 | ~$0.15 | ~$0.50 | ~$0.01/call |
| D2 | ~$0.10–0.20 | **~$2–5** | ~$0.01/call |
| D3 | ~$0.75 | **~$3–8** | ~$0.02–0.05/call |
| D4 | ~$0.20 | **~$1–3** | ~$0.002/call |
| D5 | ~$0.01 | ~$0.50 | ~$0.01/batch |

Suma z domain-mode-workflow.md ($7–17) przeczy deklarowanemu "typowo $1–5", podczas gdy SKILL.md, endpoints.md i worked-examples.md (~$1.23 za pełną analizę) są ze sobą zgodne. Ponieważ skill każe Claude'owi „potwierdzić szacunek kosztu z użytkownikiem przed pierwszym płatnym wywołaniem", estymacja zależy od tego, który plik model akurat wczytał — użytkownik dostanie raz $1.50, raz $10 za tę samą analizę. **Fix:** wartości z domain-mode-workflow.md sprowadzić do zgodności z SKILL.md/endpoints.md; koszty trzymać w jednym pliku (endpoints.md) i wszędzie indziej tylko linkować.

### 2.3. Dwie z trzech ścieżek instalacji w README nie działają

- **Option B (manual git clone):** `git clone … ~/.claude/skills/content-gap-analyzer` klonuje **cały root repo**, więc SKILL.md ląduje w `~/.claude/skills/content-gap-analyzer/content-gap-analyzer/SKILL.md` — jeden poziom za głęboko; skill nie zostanie wykryty. Fix: `git clone … /tmp/darn && cp -r /tmp/darn/content-gap-analyzer ~/.claude/skills/` albo instrukcja `--depth 1` + kopiowanie podkatalogu.
- **Option C (plugin marketplace):** `/plugin marketplace add MarcinZmuda/darn-content-gap-analyzer` wymaga `.claude-plugin/marketplace.json` — **plik nie istnieje w repo**, mimo że README pokazuje go w drzewie struktury (sekcja „Structure"). Fix: dodać manifest albo usunąć Option C i wpis z drzewa.

### 2.4. `allowed-tools` nie obejmuje narzędzi MCP, od których skill zależy

Frontmatter deklaruje `allowed-tools: web_search, str_replace, create_file, view, bash_tool`. Skill jest bezużyteczny bez narzędzi DataForSEO MCP (i opcjonalnie GSC MCP), a te nie są dopuszczone. W klientach, które egzekwują `allowed-tools` jako whitelistę (Claude Code robi to dla skilli), **rdzeń funkcjonalności zostanie zablokowany**. Dodatkowo podane nazwy to konwencja claude.ai — w Claude Code narzędzia nazywają się inaczej (Read/Write/Edit/Bash/WebSearch). Fix: dodać wzorce `mcp__*` dla DataForSEO/GSC (lub usunąć `allowed-tools` w ogóle — jest opcjonalne, a obecna lista szkodzi bardziej niż pomaga).

---

## 3. Niespójności istotne dla wyniku analizy 🟠

### 3.1. Trzy różne definicje kryteriów Tier 1 (Topic Mode)

- `topic-mode-workflow.md` (Phase T3): 2 warunki — intent informational **i** jeden sygnał wtórny (pytanie / long-tail / SERP blogowy).
- `topic-mode-filtering.md`: 3 warunki — powyższe **plus** `volume ≥ 100/mo OR co-occurrence ≥ 3`.

Model czytający tylko workflow zaklasyfikuje do Tier 1 keywordy, które wg pliku filtrującego tam nie należą. Fix: workflow powinien tylko streszczać i odsyłać, pełne kryteria wyłącznie w topic-mode-filtering.md.

### 3.2. Sprzeczne bonusy co-occurrence i brak bonusów Topic Mode w prioritization.md

- SKILL.md (Phase 6): co-occurrence w 3+ footprintach = **+10** (bonusy po +10, cap +30) + bonus tierowy (T1 +10 / T2 +5).
- topic-mode-filtering.md: **+5** za co-occurrence 3–5, **+10** za 6+.
- prioritization.md (plik, do którego Phase 6 wprost odsyła): lista bonusów zawiera **wyłącznie bonusy Domain Mode** — brak bonusu co-occurrence i tierowego w ogóle.

Ten sam cluster dostanie inny priorytet zależnie od pliku, na którym oparł się model. Fix: jedna tabela bonusów w prioritization.md z kolumnami Domain/Topic, reszta plików linkuje.

### 3.3. Druga passa „partial gaps" — sprzeczne przypisanie targetów i zakresów pozycji

- `domain-mode-workflow.md` (D2): `intersections: true`, filtr `target1.rank_group <= 10 AND target2.rank_group 11–100` (target1 = konkurent).
- `endpoints.md` (Phase 2): targety **odwrócone** (`target1` = twoja domena) i zakres **21–100** zamiast 11–100.

Obie wersje są wykonalne, ale dają różne zbiory „easy wins" (pozycje 11–20 gubią się w wariancie z endpoints.md, mimo że to najcenniejszy przedział). Fix: ujednolicić na jeden wzorzec (rekomendacja: zakres 11–100, konwencja targetów spójna z gap mode).

### 3.4. Rozjazd progów GSC między plikami

`domain-mode-workflow.md` D2.5 ma 5 etykiet (w tym `marginal` dla wpisów z <100 wyświetleń), `gsc-integration.md` dla Domain Mode opisuje 4 kubełki i pomija warunek `impressions ≥ 100` przy „already_ranking" (ma go tylko dla Topic Mode). Efekt: keyword na pozycji 8 z 12 wyświetleniami raz zostanie wyrzucony z listy gapów, raz nie. Fix: jedna tabela progów w gsc-integration.md.

### 3.5. Prawdopodobnie zaniżony koszt SERP Advanced z PAA click depth

Wszystkie szablony używają `people_also_ask_click_depth: 4` przy deklarowanym koszcie „~$0.002 per call". DataForSEO dolicza opłatę za każdy poziom rozwinięcia PAA (koszt rzędu dodatkowej strony SERP na klik), więc realny koszt wywołania może być kilkukrotnie wyższy — pomnożone przez 30 head terms w D4/T5 zauważalnie zmienia budżet. **Do zweryfikowania na cenniku** i skorygowania; ewentualnie obniżyć domyślny click_depth do 2 (tak jak już jest w T5 — kolejna wewnętrzna niespójność: D4 używa 4, T5 używa 2, bez uzasadnienia różnicy).

### 3.6. Brak normalizacji wejścia (domeny/URL-e)

Endpointy Labs wymagają domeny **bez** protokołu (`faktura.app`), a `ranked_keywords` w trybie URL — **pełnego URL-a z protokołem**. Użytkownicy wklejają `https://faktura.app/`, `www.faktura.app` itd. Skill nigdzie nie każe znormalizować wejścia przed wywołaniami → realne ryzyko pustych wyników lub błędów API interpretowanych jako „brak gapów". Fix: krótka reguła normalizacji w Phase D0/T1 (strip protokołu i trailing slash dla domen; wymuś pełny URL w T2).

---

## 4. Drobne błędy 🟡

1. **README, ostatnia linia:** „Current version: **v3.1.0**" — wszędzie indziej v3.2.3. Wersja jest hardcodowana w 5 miejscach (SKILL.md, README badge, install.sh, evals, CHANGELOG) — idealny kandydat na check w CI.
2. **README:** „Full audit in CHANGELOG" — CHANGELOG nie zawiera żadnego audytu; „~88/100 on technical construction benchmarks" — brak źródła/metodologii.
3. **evals/test-queries.json:** `"trigger_count": 41`, faktycznie triggerów w frontmatter jest **46**.
4. **README:** „Topic Mode is ~20× cheaper than Domain Mode" — wg własnych tabel to ~3× ($1–5 vs $0.40–1.50); 20× wychodzi tylko przy porównaniu enterprise vs narrow.
5. **SKILL.md:** opis Topic Mode podaje "$0.35–0.80", a sekcja Prerequisites obok "$0.40–1.50" — dwa różne przedziały w tym samym pliku.
6. **prioritization.md, pseudokod `serp_overlap`:** `{item.url for ...}[:10]` — slice na secie to błąd składniowy w Pythonie, a set nie ma kolejności, więc „top 10" nie istnieje; dzielenie przez sztywne 10 zaniża overlap przy SERP-ach z <10 wyników organicznych. Poprawnie: posortować po pozycji, wziąć listę, dzielić przez `min(len(a), len(b))`.
7. **prioritization.md:** „OpenLinkProfiler" jako narzędzie do spot-checku backlinków — serwis nie działa od lat; `site:domain.com` jako miara wielkości indeksu jest dziś bardzo niewiarygodne.
8. **CONTRIBUTING.md:** każe dodawać sekcję `## Market defaults` w SKILL.md (nie istnieje — jest „Market-specific aggregator filtering" w referencjach) i tworzyć `references/market-profiles/COUNTRY.md`, podczas gdy konwencja repo to jeden plik `market-specifics.md`. Wspomina też o „critical semantic bug v3.0 → v3.1", którego nie ma w CHANGELOG (historia zaczyna się od 3.2.3 jako „initial release" — sprzeczność sama w sobie).
9. **worked-examples.md, Example 3:** z promptu użytkownika (3 konkurentów) „ekstrahowany" kontekst zawiera nagle czwartego (fakturownia.pl) — przykład uczy model dopowiadania danych, których nie było na wejściu.
10. **worked-examples.md, nota końcowa:** przywołuje kwotę „$2.40", która nie występuje w żadnym przykładzie.
11. **Duplikacja tabeli location codes** w endpoints.md (10 rynków) i market-specifics.md (17 rynków) — już się rozjechały; zostawić jedną.
12. **install.sh:** interaktywny `read -p` zawiesza się przy `curl | bash` / środowiskach nieinteraktywnych — dodać flagę `--force`/`-y`; warto dodać `set -u -o pipefail`.
13. **report-template.md / SKILL.md:** zapis xlsx do `/mnt/user-data/outputs/` — ścieżka istnieje tylko w sandboxie claude.ai; w Claude Code/Desktop skill deklaruje wsparcie, ale ścieżka nie istnieje. Powinno być „zapisz do katalogu wyjściowego właściwego dla klienta (np. `/mnt/user-data/outputs/` w claude.ai, katalog roboczy w Claude Code)".
14. **SETUP-CLAUDE-AI.md, kod Workera:** przy wywołaniu na ścieżce root `url.pathname` = `/`, więc target to `https://mcp.dataforseo.com/http/` (z trailing slashem) — własny troubleshooting w setup.md ostrzega, że trailing slash psuje połączenie. Bezpieczniej: `const path = url.pathname === '/' ? '' : url.pathname`.
15. **api-templates.md:** `curl -u login:password` zostawia hasło w historii shella — zalecić `-u "$DFS_LOGIN:$DFS_PASS"` z env/`.netrc`. Python: brak `r.raise_for_status()` i obsługi `tasks[0].status_code` (DataForSEO zwraca 200 HTTP nawet przy błędzie taska — kod przykładowy wywali się na KeyError zamiast pokazać błąd API).
16. **Frontmatter `triggers:`** — lista 46 triggerów jest metadanymi bez efektu (skill matching w kliencie Anthropic działa wyłącznie po `description`); to nie błąd, ale kontrybutorzy będą edytować triggery myśląc, że coś zmieniają. Warto dodać komentarz, że to dokumentacja intencji, a mechanizmem jest `description`.

---

## 5. Bezpieczeństwo 🟠

Ogólnie dobrze: sekcje security w setup.md i SETUP-CLAUDE-AI.md są rzetelne (sekrety jako Secret type, rotacja, limit dzienny). Dwie uwagi:

1. **Worker bez żadnej autoryzacji + `Access-Control-Allow-Origin: *`** — URL Workera to de facto klucz do konta DataForSEO. Dokument to uczciwie flaguje, ale „optional hardening" (nagłówek `X-Proxy-Secret`) powinien być **domyślną częścią wklejanego kodu** (z komentarzem jak wyłączyć), nie opcją na końcu. Koszt: 3 linie kodu; zysk: leak URL-a przestaje być leakiem portfela.
2. **Brak wzmianki o limicie wydatków jako pierwszej linii obrony** w setup.md (jest tylko w SETUP-CLAUDE-AI.md) — ustawienie dziennego capu w panelu DataForSEO powinno być krokiem instalacji, nie poradą po fakcie.

---

## 6. Optymalizacje pipeline'u 🔵

1. **T2: przenieś filtr wolumenu do API.** endpoints.md słusznie ma `search_volume >= 50` w `filters`, ale szablon w topic-mode-workflow.md filtruje dopiero po stronie klienta („early filter during extraction") — płacisz za zwrócone wiersze i tokeny na ich przetworzenie. Ujednolicić na filtr w wywołaniu.
2. **D2: filtr wolumenu również w Domain Intersection.** Obecny szablon zwraca do 1000 keywordów bez progu wolumenu — przy 5 konkurentach to 5000 wierszy, z których większość odpada w Phase 6. `["keyword_data.keyword_info.search_volume", ">=", 50]` w filtrze zmniejszy szum i kontekst.
3. **Deduplikacja przed bulk KD.** Nigdzie nie jest powiedziane wprost, żeby do `bulk_keyword_difficulty` wysyłać listę **po dedupe** i po filtrze T3 (Domain Mode robi KD „for all candidates" — po co KD dla keywordów, które odpadną?). Kolejność: dedupe → filtr → KD.
4. **Cache SERP między T1 a T5 / D4.** T5 ponownie odpyta SERP dla head termów, z których część była już w T1 (seed) — warto dodać regułę „nie odpytuj ponownie keywordów, dla których masz SERP z tej sesji".
5. **`include_serp_info: true` tylko tam, gdzie klastrowanie SERP-overlap jest planowane** — to pole znacząco powiększa odpowiedzi (kontekst!); przy klastrowaniu LLM-assisted jest zbędne w D2.
6. **Depth w T1:** przy SERP-ach ciężkich od features 20 pozycji może dać <15 wyników organicznych; dodać regułę fallbacku `depth: 30`, gdy organicznych < 15.
7. **Skill nie wspomina, że dane Labs nie są „live"** — pozycje z Domain Intersection/Ranked Keywords pochodzą z bazy DataForSEO (odświeżanej okresowo), a nie z żywego SERP-a. To powinno trafić do „Honesty rules" (wyjaśnia klasę false-positives, które teraz łata dopiero GSC cross-check).

---

## 7. Możliwości rozwojowe 🔵

1. **CI z walidacją spójności (najwyższy ROI).** Prosty GitHub Action + skrypt: (a) jedna wersja we wszystkich 5 plikach, (b) `description` < 1024 znaków, (c) SKILL.md < 500 linii, (d) walidacja JSON evals, (e) linki względne istnieją, (f) grep zakazanych nazw narzędzi (`_live`). Wyłapałby ~połowę znalezisk tego audytu automatycznie.
2. **Jedno źródło prawdy dla kosztów i progów.** Tabela kosztów per-endpoint tylko w endpoints.md; progi GSC tylko w gsc-integration.md; bonusy scoringu tylko w prioritization.md. SKILL.md i workflow-y linkują zamiast kopiować. To eliminuje klasę błędów z sekcji 2.2 i 3.x trwale.
3. **Manifest pluginu** (`.claude-plugin/` z `plugin.json`/`marketplace.json`) — odblokuje deklarowaną w README dystrybucję przez marketplace Claude Code.
4. **Runner do evals.** `evals/test-queries.json` jest martwym artefaktem bez harnessu — skrypt (choćby markdown z instrukcją „wklej te 20 promptów, policz TP/FP") albo automatyzacja przez Agent SDK podniosłaby go do realnego testu regresji triggerów.
5. **Eval przypadków niejednoznacznych trybu** — test-queries nie zawierają ani jednego przypadku „mixed" („analyze rozwód for faktura.app"), które SKILL.md każe rozstrzygać pytaniem; warto dodać 2–3 z `expected: ask_user`.
6. **Progi Demand (Axis 1) per rynek** — obecnie tylko „PL" i „US/UK ×3"; dla DE/FR/ES użytkownik nie wie, co robić. Prosty mnożnik populacyjny w market-specifics.md domknąłby lukę.
7. **Seasonality check** — honesty rules każą flagować sezonowość, ale pipeline nie ma żadnego kroku, który by ją wykrywał; tanie `dataforseo_labs_google_historical_keyword_data` lub Google Trends na top 10 head termów dałoby te dane za grosze.
8. **market-profiles rozszerzalne zgodnie z CONTRIBUTING** — skoro CONTRIBUTING zaprasza do PR-ów rynkowych, struktura plików powinna być gotowa (katalog `references/market-profiles/` albo poprawa CONTRIBUTING na obecną konwencję).
9. **Wersjonowana historia CHANGELOG** — uzupełnić wpisy 3.0/3.1/3.2 (choćby skrótowo), skoro CONTRIBUTING się na nie powołuje; „initial release" pod numerem 3.2.3 bez historii podważa wiarygodność semver.

---

## 8. Co jest zrobione dobrze ✅

- **Semantyka gap mode (`target1`=konkurent, `target2`=twoja domena, `intersections: false`)** — poprawna, zgodna z docs DataForSEO, z jasnym ostrzeżeniem „opposite of intuition"; to najczęstszy błąd w tego typu narzędziach i tu jest obsłużony wzorowo (spójnie w 4 plikach).
- **Kody lokalizacji** (2616/2840/2826/2276/2250/2724/…) — wszystkie zweryfikowane, poprawne.
- **Honesty rules** — rzadko spotykany, bardzo dobry wzorzec (nie zaokrąglaj, flaguj niską pewność, ETV jako sufit nie prognoza).
- **Kontrola budżetu** — potwierdzenie kosztu przed pierwszym płatnym wywołaniem + running total + guardrail 50% budżetu w troubleshooting.
- **Architektura progressive disclosure** — SKILL.md 454 linii (<500), description 933 znaki (<1024), referencje ładowane na żądanie.
- **Filozofia filtra T3** („over-inclusive do Tier 3 zamiast drop — użytkownik nie może zignorować tego, czego nie widzi") — dojrzała decyzja projektowa, dobrze uzasadniona.
- **Troubleshooting** pokrywa realne tryby awarii (pusty SERP, monopol domeny, konflikt kontekstu z promptem, mismatch formatu siteUrl w GSC).

---

## 9. Rekomendowana kolejność napraw

| # | Działanie | Effort | Priorytet |
|---|---|---|---|
| 1 | Globalna korekta nazw narzędzi MCP (usunąć `_live`, poprawić `serp_organic_live_advanced`, `bulk_keyword_difficulty`) | 30 min | 🔴 |
| 2 | Ujednolicenie kosztów faz (domain-mode-workflow.md → wartości z endpoints.md) | 20 min | 🔴 |
| 3 | Naprawa instalacji: Option B (komenda z podkatalogiem) i Option C (manifest albo usunięcie) | 30 min | 🔴 |
| 4 | `allowed-tools`: dodać MCP lub usunąć pole | 5 min | 🔴 |
| 5 | Konsolidacja Tier 1 / bonusów / progów GSC do pojedynczych źródeł prawdy | 1–2 h | 🟠 |
| 6 | Ujednolicenie „partial gaps" (targety + zakres 11–100) | 15 min | 🟠 |
| 7 | Reguła normalizacji domen/URL-i na wejściu | 15 min | 🟠 |
| 8 | Weryfikacja kosztu PAA click depth; ujednolicenie depth 4 vs 2 | 30 min | 🟠 |
| 9 | Drobne poprawki z sekcji 4 (wersja w README, trigger_count, pseudokod, itd.) | 1 h | 🟡 |
| 10 | CI walidujące spójność + runner evals | 2–4 h | 🔵 |
