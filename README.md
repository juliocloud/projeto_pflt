# Projet LT/PF — WHILEb

Analyse syntaxique (OCaml) et sémantique (Rocq) du langage WHILEb.
Énoncé : [`projet.pdf`](projet.pdf). Rendu : lundi 4 janvier 2027.

## Organisation du dépôt

```
lib/anacomb.ml                combinateurs d'analyseurs (analist / ranalist), fournis en PF
whileb--/                     langage simplifié WHILEb-- (conditions = variable, affectation = 0/1/variable)
  src/ast.ml                  1.1.1 types OCaml, 1.1.2 et 1.1.3 grammaires, 1.2.1 règles SN du if
  src/parser.ml               2.1.1 analyseur (p_* sans résultat, pr_* construisant l'AST), 2.1.4 gestion des blancs
  src/interp.ml               2.2.1 état + interpréteur SN (exec_ast)
  tests/                      2.1.2 tests de l'analyseur et de l'interpréteur
whileb/                       langage complet WHILEb (expressions booléennes + . ! et parenthèses)
  src/ast.ml                  1.1.4 grammaire non récursive gauche des expressions, AST bexp
  src/parser.ml               2.1.3 analyseur étendu (p_E/pr_E, priorités et associativité à gauche), 2.1.4 gestion des blancs
  src/interp.ml               2.2.2 interpréteur SN avec eval_bexp
  tests/                      tests de l'analyseur et de l'interpréteur WHILEb
whileb_blancs/                version étendue de WHILEb (blancs par combinateurs + interpréteur SOS et mode interactif)
  src/ast.ml                  1.1.4 grammaire et AST WHILEb
  src/parser.ml               2.1.3 & 2.1.4 analyseur avec combinateurs de blancs (p_blancs, tok) préservant ':='
  src/interp.ml               2.2.2 interpréteur SN (eval_bexp, exec_ast)
  src/sos.ml                  3.4 module abstrait State immuable + interpréteur SOS (config, faire_un_pas, executer) ; 3.5 compteur et mode interactif
  src/demo_interactif.ml      3.5 démonstration interactive pas à pas dans le terminal
  tests/                      test_parser.ml (2.1.3/2.1.4), test_interp.ml (2.2.2), test_sos.ml (3.4, équivalence SOS/SN, 3.5)
TD06_TD07_winstr.v            fichier Rocq unique (LT) : partie commune + TD6 (SN, 2.3) + TD7 (SOS, 3.1/3.8)
projet.pdf                    énoncé
```

Dans `whileb--/` et `whileb/`, chaque fichier charge ses dépendances lui-même (`parser.ml` → `anacomb.ml` + `ast.ml`, `interp.ml` → `parser.ml`). Dans `whileb_blancs/`, les modules de `src/` sont sans directives `#use` et ce sont les points d'entrée (`tests/*.ml` et `src/demo_interactif.ml`) qui chargent les dépendances une seule fois. Tous les scripts peuvent être lancés depuis la racine, depuis le sous-projet ou depuis `tests/`.

## Lancer les tests

```sh
ocaml whileb--/tests/test_parser.ml
ocaml whileb--/tests/test_interp.ml
ocaml whileb/tests/test_parser.ml
ocaml whileb/tests/test_interp.ml
ocaml whileb_blancs/tests/test_parser.ml
ocaml whileb_blancs/tests/test_interp.ml
ocaml whileb_blancs/tests/test_sos.ml
```

Chaque script affiche des lignes `[OK] ...` ; un test qui échoue lève `Assert_failure` (code de sortie ≠ 0).

## Mode interactif SOS (3.5)

À lancer dans un terminal depuis la racine du dépôt (ou depuis `whileb_blancs/`) :

```sh
ocaml whileb_blancs/src/demo_interactif.ml
```

Le programme propose de lancer l'exemple indenté du sujet (touche `Entrée`) ou de saisir un programme `WHILEb` personnalisé, puis affiche à chaque pas l'état courant de la mémoire et le programme restant :
- `Entrée` : exécuter la transition `SOS_1` suivante
- `c` : terminer l'exécution sans pause et afficher le nombre total de pas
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

L'état est une liste d'association `(var * bool) list` ; une variable absente vaut `false` (0). Dans `whileb_blancs/src/sos.ml`, cette représentation est encapsulée derrière le type abstrait `State.t` du module `State`.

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
- [x] 2.1.4 (facultatif) Blancs arbitraires (espaces, tabulations, retours à la ligne) — pré-traitement dans `whileb/`, et gestion par combinateurs (`p_blancs`, `tok`, rejet de `a : = 1`) dans `whileb_blancs/src/parser.ml`

**2.2 Exécution (OCaml)**
- [x] 2.2.1 Type d'état + interpréteur SN (`exec_ast`, `exec_str`), tests avec un état initial vide ou non vide
- [x] 2.2.2 (*) Interpréteur pour WHILEb (`eval_bexp`)

**2.3 Preuves SN (Rocq, TD6)** — `TD06_TD07_winstr.v`, section TD6
- [x] 2.3.1 `reduction_Pcarre_2` (Júlio César JURIOLLI FILHO)
- [x] 2.3.2 `SN_SN'` (Júlio César JURIOLLI FILHO et Kauan MIRANDA TAVARES)
- [x] 2.3.3 `SN'_SN`(Kauan MIRANDA TAVARES)
- [x] 2.3.4 `repeat_while_correct` (Kauan MIRANDA TAVARES)
- [x] 2.3.5 `while_repeat_correct` (Kauan MIRANDA TAVARES)

### 3. Extensions (optionnelles)
- 3.1 Preuves SOS (TD7) — `TD06_TD07_winstr.v`, section TD7
  - 3.1.1 Propriétés générales
    - [x] Formaliser la transitivité de SOS (`SOS_trans`) (Júlio César JURIOLLI FILHO)
    - [x] Démontrer `SOS_trans` (Júlio César JURIOLLI FILHO)
    - [x] Énoncer en français la propriété de `SOS_seqf` (commentaire au-dessus du lemme) (Júlio César JURIOLLI FILHO)
  - 3.1.2 Pcarre_2
    - [x] `SOS_Pcarre_2_1er_tour` (Júlio César JURIOLLI FILHO)
    - [x] `SOS_Pcarre_inf_1er_tour` (Júlio César JURIOLLI FILHO)
    - [ ] Signification de `SOS_Pcarre_2_2e_tour`
    - [ ] `SOS_Pcarre_2_fini`
    - [ ] `SOS_Pcarre_2_fin_V1`
  - [ ] 3.1.3 Pcarre et Pcarre_inf
  - [x] 3.1.4 Version fonctionnelle de SOS_1 (Camila PENHA)
- 3.4 (*) Mécanique d'état et interpréteur SOS (OCaml) — `whileb_blancs/src/sos.ml`
  - [x] 3.4.1 Module abstrait immuable `State : STATE` (`init`, `get`, `update`, `eval_bexp`, `affecter`) et justification contre les structures mutables
  - [x] 3.4.2 Type `config` (`Inter` / `Final`) et fonction de transition `faire_un_pas`
  - [x] 3.4.3 Fonction `executer` et tests d'équivalence SOS / SN (`whileb_blancs/tests/test_sos.ml`)
- 3.5 Interpréteur amélioré (OCaml) — `whileb_blancs/src/sos.ml` et `demo_interactif.ml`
  - [x] (*) Compteur et affichage du nombre de pas (`executer_compteur`, `executer_et_afficher`)
  - [x] (**) Mode interactif pas à pas (`executer_interactif`, `demo_interactif.ml`)
- [ ] 3.6 Threads
- [ ] 3.8 Preuves Rocq avancées
- [ ] Autres : 3.2, 3.3, 3.7, 3.9, 3.10

## Paliers de note (indicatifs)

| Palier | Contenu | Note |
|---|---|---|
| 1 | Partie 1 + 2.1 + 2.2 (fait) | Base PF (barème non précisé ; combinateurs mieux notés) |
| 2 | 2.3 bien réalisé | LT ≈ 11–12/20 (selon l'énoncé) |
| 3 | Parties 1 et 2 complètes + extensions (3.1, 3.4, 3.5, 3.6, 3.8) | > 12/20 |

Seul le palier LT 11–12 est chiffré dans l'énoncé ; le reste est une estimation.

## Prochaines étapes
1. Finaliser les extensions SOS en Rocq : 3.1 (TD7) puis 3.8
