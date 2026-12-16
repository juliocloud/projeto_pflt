# Projet LT/PF — WHILEb

Analyse syntaxique (OCaml) et sémantique (Rocq) du langage WHILEb.
Énoncé : [`projet.pdf`](projet.pdf). Rendu : lundi 4 janvier 2027.

## Organisation du dépôt

```
lib/anacomb.ml          combinateurs d'analyseurs (analist / ranalist), fournis en PF
whileb--/               langage simplifié WHILEb-- (conditions = variable, affectation = 0/1/variable)
  src/ast.ml            1.1.1 types OCaml, 1.1.2 et 1.1.3 grammaires, 1.2.1 règles SN du if
  src/parser.ml    2.1.1 analyseur (p_* sans résultat, pr_* construisant l'AST), 2.1.4 gestion des blancs
  src/interp.ml         2.2.1 état + interpréteur SN (exec_ast)
  tests/                2.1.2 tests de l'analyseur et de l'interpréteur
whileb/                 langage complet WHILEb (expressions booléennes + . ! et parenthèses)
  src/ast.ml            1.1.4 grammaire non récursive gauche des expressions, AST bexp
  src/parser.ml    2.1.3 analyseur étendu (p_E/pr_E, priorités et associativité à gauche), 2.1.4 gestion des blancs
  src/interp.ml         2.2.2 interpréteur SN avec eval_bexp
  tests/                tests de l'analyseur et de l'interpréteur WHILEb
TD06_SN_winstr.v        2.3 preuves SN en Rocq
projet.pdf              énoncé
```

Dans `whileb--/` et `whileb/`, chaque fichier charge ses dépendances lui-même.
Dans `whileb_blancs/`, les fichiers sources (`ast.ml`, `parser.ml`, `interp.ml`, `sos.ml`) sont des modules purs sans `#use` ; les scripts de `tests/` et `demo_interactif.ml` chargent les dépendances dans l'ordre et peuvent être lancés depuis la racine, depuis `whileb_blancs/` ou depuis `tests/`.

## Lancer les tests et démonstrations

Depuis la racine du dépôt :

```sh
# WHILEb-- (2.1.1, 2.1.2, 2.2.1)
ocaml whileb--/tests/test_parser.ml
ocaml whileb--/tests/test_interp.ml

# WHILEb (2.1.3, 2.2.2)
ocaml whileb/tests/test_parser.ml
ocaml whileb/tests/test_interp.ml

# WHILEb avec blancs par combinateurs et interpréteur SOS (2.1.4, 3.4, 3.5)
ocaml whileb_blancs/tests/test_parser.ml
ocaml whileb_blancs/tests/test_interp.ml
ocaml whileb_blancs/tests/test_sos.ml
```

Chaque script affiche des lignes `[OK] ...` ; un test qui échoue lève `Assert_failure` (code de sortie ≠ 0).

### Mode interactif pas à pas (3.5)

À lancer dans un terminal système :

```sh
ocaml whileb_blancs/src/demo_interactif.ml
```

Appuyez sur `Entrée` pour lancer l'exemple indenté du sujet (ou saisissez un programme WHILEb personnalisé), puis utilisez :
- `Entrée` : avancer d'une transition `SOS_1`
- `c` : terminer l'exécution sans pause
- `q` : interrompre l'exécution

## Utilisation dans le toplevel

```ocaml
#use "whileb/src/interp.ml";;

let ast = parse "a := 1; b := 1; c := 1; w(a){i(c){c := 0; a := b}{b := 0; c := a}}";;
exec_ast ast [];;   (* état final : a = b = c = 0 *)

(* Exécution directe depuis une chaîne *)
exec_str "a := 1; b := a" [];;

(* Exécution avec un état initial non vide *)
exec_str "b := a" [(A, true)];;
```

L'état est une liste d'association `(var * bool) list` ; une variable absente vaut `false` (0).
Dans `whileb_blancs/src/sos.ml`, cette représentation est encapsulée dans le module abstrait immuable `State : STATE` afin d'éviter les effets de bord liés aux structures mutables (comme `array`).

## Avancement

### 1. Préliminaires théoriques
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
- [x] 2.1.4 (facultatif) Blancs arbitraires (espaces, tabulations, retours à la ligne) — implémenté par combinateurs (`p_blancs`, `tok`) dans `whileb_blancs/src/parser.ml` (préserve l'atomicité de `:=`)

**2.2 Exécution (OCaml)**
- [x] 2.2.1 Type d'état + interpréteur SN (`exec_ast`, `exec_str`), tests avec un état initial vide ou non vide
- [x] 2.2.2 (*) Interpréteur pour WHILEb (`eval_bexp`)

**2.3 Preuves SN (Rocq, TD6)** — `TD06_TD07_winstr.v`, section TD6
- [x] 2.3.1 `reduction_Pcarre_2` (Júlio César JURIOLLI FILHO)
- [x] 2.3.2 `SN_SN'` (Júlio César JURIOLLI FILHO)
- [x] 2.3.3 `SN'_SN`
- [x] 2.3.4 `repeat_while_correct`
- [x] 2.3.5 `while_repeat_correct`

### 3. Extensions (optionnelles)
- 3.1 Preuves SOS (TD7)
  - [ ] 3.1.1 Proprietes
  - [ ] 3.1.2 Pcarre2
  - [ ] 3.1.3 Pcarre et Pcarre_inf
  - [ ] 3.1.4 SOS1 Fonctionel
- [ ] 3.6 Threads
- [ ] 3.8 Preuves Rocq avancées
- [ ] Autres : 3.2, 3.3, 3.7, 3.9, 3.10

## Paliers de note (indicatifs)

| Palier | Contenu | Note |
|---|---|---|
| 1 | Partie 1 + 2.1 + 2.2 (fait) | Base PF (barème non précisé ; combinateurs mieux notés) |
| 2 | 2.3 bien réalisé (fait) | LT ≈ 11–12/20 (selon l'énoncé) |
| 3 | Parties 1 et 2 complètes + extensions (3.4, 3.5 côté OCaml ; 3.1, 3.6, 3.8 côté Rocq) | > 12/20 |

Seul le palier LT 11–12 est chiffré dans l'énoncé ; le reste est une estimation.

## Prochaines étapes
1. Preuves Rocq 2.3 (TD6) : ajouter un dossier `rocq/` avec le fichier du TD complété
2. Extensions SOS : 3.1 (TD7) puis 3.8 ; côté OCaml, 3.4/3.5 (interpréteur SOS pas à pas)
