# Projet LT/PF — WHILEb

Analyse syntaxique (OCaml) et sémantique (Rocq) du langage WHILEb.
Énoncé : [`projet.pdf`](projet.pdf). Rendu : lundi 4 janvier 2027.

## Organisation du dépôt

```
lib/anacomb.ml          combinateurs d'analyseurs (analist / ranalist), fournis en PF
whileb--/               langage simplifié WHILEb-- (conditions = variable, affectation = 0/1/variable)
  src/ast.ml            1.1.1 types OCaml, 1.1.2 et 1.1.3 grammaires, 1.2.1 règles SN du if
  src/parser.ml         2.1.1 analyseur (p_* sans résultat, pr_* construisant l'AST)
  src/interp.ml         2.2.1 état + interpréteur SN (exec)
  tests/                2.1.2 tests de l'analyseur et de l'interpréteur
whileb/                 langage complet WHILEb (expressions booléennes + . ! et parenthèses)
  src/ast.ml            1.1.4 grammaire non récursive gauche des expressions, AST bexp
  src/parser.ml         2.1.3 analyseur étendu (p_E/pr_E, priorités et associativité à gauche)
  src/interp.ml         2.2.2 interpréteur SN avec eval_bexp
  tests/                tests de l'analyseur et de l'interpréteur WHILEb
projet.pdf              énoncé
```

Chaque fichier charge ses dépendances lui-même (`parser.ml` → `anacomb.ml` + `ast.ml`,
`interp.ml` → `parser.ml`) et peut être lancé depuis la racine, depuis le sous-projet ou depuis `tests/`.

## Lancer les tests

```sh
ocaml whileb--/tests/test_parser.ml
ocaml whileb--/tests/test_interp.ml
ocaml whileb/tests/test_parser.ml
ocaml whileb/tests/test_interp.ml
```

Chaque script affiche des lignes `[OK] ...` ; un test qui échoue lève `Assert_failure` (code de sortie ≠ 0).

## Utilisation dans le toplevel

```ocaml
#use "whileb/src/interp.ml";;
let (ast, reste) = pr_S (list_of_string "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}");;
(* reste = [] *)
exec ast [];;   (* état final : a = b = c = 0 *)
```

L'état est une liste d'association `(var * bool) list` ; une variable absente vaut `false` (0).
Énoncé : [`projet.pdf`](projet.pdf). Rendu : lundi 4 janvier 2027.

## Organisation du dépôt

```
lib/anacomb.ml          combinateurs d'analyseurs (analist / ranalist), fournis en PF
whileb--/               langage simplifié WHILEb-- (conditions = variable, affectation = 0/1/variable)
  src/ast.ml            1.1.1 types OCaml, 1.1.2 et 1.1.3 grammaires, 1.2.1 règles SN du if
  src/parser.ml         2.1.1 analyseur (p_* sans résultat, pr_* construisant l'AST)
  src/interp.ml         2.2.1 état + interpréteur SN (exec)
  tests/                2.1.2 tests de l'analyseur et de l'interpréteur
whileb/                 langage complet WHILEb (expressions booléennes + . ! et parenthèses)
  src/ast.ml            1.1.4 grammaire non récursive gauche des expressions, AST bexp
  src/parser.ml         2.1.3 analyseur étendu (p_E/pr_E, priorités et associativité à gauche)
  src/interp.ml         2.2.2 interpréteur SN avec eval_bexp
  tests/                tests de l'analyseur et de l'interpréteur WHILEb
projet.pdf              énoncé
```

Chaque fichier charge ses dépendances lui-même (`parser.ml` → `anacomb.ml` + `ast.ml`,
`interp.ml` → `parser.ml`) et peut être lancé depuis la racine, depuis le sous-projet ou depuis `tests/`.

## Lancer les tests

```sh
ocaml whileb--/tests/test_parser.ml
ocaml whileb--/tests/test_interp.ml
ocaml whileb/tests/test_parser.ml
ocaml whileb/tests/test_interp.ml
```

Chaque script affiche des lignes `[OK] ...` ; un test qui échoue lève `Assert_failure` (code de sortie ≠ 0).

## Utilisation dans le toplevel

```ocaml
#use "whileb/src/interp.ml";;
let (ast, reste) = pr_S (list_of_string "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}");;
(* reste = [] *)
exec ast [];;   (* état final : a = b = c = 0 *)
```

L'état est une liste d'association `(var * bool) list` ; une variable absente vaut `false` (0).

## Avancement

### 1. Préliminaires théoriques
- [x] 1.1.1 Hiérarchie de types OCaml (`var`, `aexp`, `winstr`) — `whileb--/src/ast.ml`
- [x] 1.1.1 Hiérarchie de types OCaml (`var`, `aexp`, `winstr`) — `whileb--/src/ast.ml`
- [x] 1.1.2 Grammaire WHILEb--
- [x] 1.1.3 Grammaire sans récursion gauche (`S ::= S1 S' | ε`, `S' ::= ';' S1 S' | ε`)
- [x] 1.1.4 (*) Grammaire non récursive gauche des expressions (`E ::= T E'`, `T ::= F T'`, …) — `whileb/src/ast.ml`
- [x] 1.2.1 Règles SN du `if` (iftrue / iffalse)

### 2. Partie principale

**2.1 Analyseur (OCaml, combinateurs)**
- [x] 2.1.1 Analyseur WHILEb-- avec combinateurs, version pure (`p_S`) et version AST (`pr_S`)
- [x] 2.1.2 Programmes de test, dont l'exemple de l'énoncé et des cas de rejet
- [x] 2.1.3 (*) Expressions WHILEb (`+`, `.`, `!`, parenthèses ; priorités et associativité à gauche)
- [ ] 2.1.4 (facultatif) Blancs arbitraires (espaces, tabulations, retours à la ligne)
- [x] 2.1.1 Analyseur WHILEb-- avec combinateurs, version pure (`p_S`) et version AST (`pr_S`)
- [x] 2.1.2 Programmes de test, dont l'exemple de l'énoncé et des cas de rejet
- [x] 2.1.3 (*) Expressions WHILEb (`+`, `.`, `!`, parenthèses ; priorités et associativité à gauche)
- [ ] 2.1.4 (facultatif) Blancs arbitraires (espaces, tabulations, retours à la ligne)

**2.2 Exécution (OCaml)**
- [x] 2.2.1 Type d'état + interpréteur SN, chaîné avec l'analyseur dans les tests
- [x] 2.2.2 (*) Interpréteur pour WHILEb (`eval_bexp`)
- [x] 2.2.1 Type d'état + interpréteur SN, chaîné avec l'analyseur dans les tests
- [x] 2.2.2 (*) Interpréteur pour WHILEb (`eval_bexp`)

**2.3 Preuves SN (Rocq, TD6)** — aucun fichier `.v` dans le dépôt pour l'instant
**2.3 Preuves SN (Rocq, TD6)** — aucun fichier `.v` dans le dépôt pour l'instant
- [ ] 2.3.1 `reduction_Pcarre_2`
- [ ] 2.3.2 `SN_SN'`
- [ ] 2.3.3 `SN'_SN`
- [ ] 2.3.4 `repeat_while_correct`
- [ ] 2.3.5 `while_repeat_correct`

### 3. Extensions (optionnelles)
- [ ] 3.1 Preuves SOS (TD7), prioritaires pour dépasser 12 en LT
- [ ] 3.6 Threads
- [ ] 3.8 Preuves Rocq avancées
- [ ] Autres : 3.2, 3.3, 3.4, 3.5, 3.7, 3.9, 3.10

## Paliers de note (indicatifs)

| Palier | Contenu | Note |
|---|---|---|
| 1 | Partie 1 + 2.1 + 2.2 (fait) | Base PF (barème non précisé ; combinateurs mieux notés) |
| 1 | Partie 1 + 2.1 + 2.2 (fait) | Base PF (barème non précisé ; combinateurs mieux notés) |
| 2 | 2.3 bien réalisé | LT ≈ 11–12/20 (selon l'énoncé) |
| 3 | Parties 1 et 2 complètes + extensions (3.1, 3.6, 3.8) | > 12/20 |

Seul le palier LT 11–12 est chiffré dans l'énoncé ; le reste est une estimation.

## Prochaines étapes
1. Preuves Rocq 2.3 (TD6) : ajouter un dossier `rocq/` avec le fichier du TD complété
2. 2.1.4 : ignorer les blancs (par ex. un `p_blancs = star (terminal_cond est_blanc)` avant chaque terminal)
3. Extensions SOS : 3.1 (TD7) puis 3.8 ; côté OCaml, 3.4/3.5 (interpréteur SOS pas à pas)

1. Preuves Rocq 2.3 (TD6) : ajouter un dossier `rocq/` avec le fichier du TD complété
2. 2.1.4 : ignorer les blancs (par ex. un `p_blancs = star (terminal_cond est_blanc)` avant chaque terminal)
3. Extensions SOS : 3.1 (TD7) puis 3.8 ; côté OCaml, 3.4/3.5 (interpréteur SOS pas à pas)
