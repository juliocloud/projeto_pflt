# Projet LT/PF — WHILEb

Analyse syntaxique (OCaml) et sémantique (Rocq) du langage WHILEb.
Rendu : lundi 4 janvier 2027.

## Avancement

### 1. Préliminaires théoriques
- [x] 1.1.1 Hiérarchie de types OCaml (`var`, `aexp`, `winstr`)
  - [ ] Harmoniser : `If` prend un `aexp`, `While` un `var`
- [x] 1.1.2 Grammaire WHILEb--
- [x] 1.1.3 Grammaire sans récursion gauche (`S ::= S1 S'`, `S' ::= ';' S1 S' | ε`)
- [ ] 1.1.4 (*) Grammaire non récursive gauche des expressions WHILEb
- [x] 1.2.1 Règles SN du `if` (iftrue / iffalse)

### 2. Partie principale

**2.1 Analyseur (OCaml, combinateurs)**
- [x] 2.1.1 Analyseur WHILEb--
  - [x] Terminaux, `p_V`, `p_B`, `p_T`, `p_A`, groupe `let rec ... and ...`
  - [x] Mettre `epsilon` en dernier dans `p_S1` et `p_S'` (sinon rien n'est consommé)
  - [x] Version qui construit l'AST (`ranalist`, `++>`, `-+>`, `+|`, `terminal_res`, `epsilon_res`), nécessaire pour 2.2
- [x] 2.1.2 Programmes de test (`assert (test "..." = [])`, dont l'exemple de l'énoncé)
- [x] 2.1.3 (*) Expressions WHILEb dans l'analyseur
- [ ] 2.1.4 (facultatif) Blancs arbitraires

**2.2 Exécution (OCaml)**
- [x] 2.2.1 Type d'état + interpréteur SN (AST + état initial → état final), chaîné avec l'analyseur
- [x] 2.2.2 (*) Interpréteur pour WHILEb

**2.3 Preuves SN (Rocq, TD6)**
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
| 1 | Partie 1 + 2.1.1 (avec AST) + 2.1.2 + 2.2.1 | Base PF (barème non précisé ; combinateurs mieux notés) |
| 2 | 2.3 bien réalisé | LT ≈ 11–12/20 (selon l'énoncé) |
| 3 | Parties 1 et 2 complètes + extensions (3.1, 3.6, 3.8) | > 12/20 |

Seul le palier LT 11–12 est chiffré dans l'énoncé ; le reste est une estimation.

## Prochaines étapes
1. Corriger l'ordre de `epsilon`, ajouter les tests 2.1.2
2. Version AST de l'analyseur
3. Interpréteur SN (2.2.1)
4. Preuves 2.3 (TD6)

## Utilisation
```ocaml
#use "anacomb.ml";;
#use "main.ml";;
test "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}";;  (* doit rendre [] *)
```
