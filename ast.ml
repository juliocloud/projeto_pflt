#use "anacomb.ml";;

(* GRAMÁTICA SEM RECURSÃO À ESQUERDA (Ex. 7.3 - Q2):
     C  ::= '3' | '8'
     E  ::= C SE
     SE ::= '+' C SE | ε
*)

(* TIPO DA AST (fornecido pelo TD): *)
type aexp =
  | Acst of int
  | Apl  of aexp * aexp  (* addition *)
  | Amo  of aexp * aexp  (* soustraction *)
  | Amu  of aexp * aexp  (* multiplication *)

(* MISSÃO — Resolva na ordem:

   1. Escreva os validadores puros (analist):
        val pa_C  : char analist
        val pa_E  : char analist
        val pa_SE : char analist

   2. Escreva o leitor de constante (ranalist):
        val pr_C : (int, char) ranalist
      (Lê '3' e devolve 3; lê '8' e devolve 8.)

   3. Escreva os construtores de AST com associatividade à esquerda:
        val pr_SE : aexp -> (aexp, char) ranalist
        val pr_E  : (aexp, char) ranalist
*)

let trois_ou_huit = fun c -> c = '3' || c = '8'

let pa_C : char analist = terminal_cond trois_ou_huit
  
let rec pa_SE : char analist = fun l ->
  l |> (terminal '+' --> pa_C --> pa_SE) -| epsilon
let pa_E : char analist = fun l ->
  l |> pa_C --> pa_SE

let _ = pa_E (list_of_string "3+8");;

let pr_C : (int, char) ranalist = fun l ->
  l |> (terminal '3' -+> epsilon_res 3) +| (terminal '8' -+> epsilon_res 8)

let _ = pr_C (list_of_string "3+8")

let rec pr_SE (acc: aexp) : (aexp, char) ranalist = fun l ->
  l |> (terminal '+' -+> pr_C ++> (fun c -> pr_SE (Apl (Acst c, acc)))) +| epsilon_res acc

let pr_E: (aexp, char) ranalist = fun l ->
  l |> (pr_C ++> (fun c -> pr_SE (Acst c)))

(* Testes do analist (Etapa 1) — todos devem devolver [] ou ['a']: *)
let _ = pa_E (list_of_string "8+3+3")
let _ = pa_E (list_of_string "3a")

(* Testes do ranalist (Etapa 3): *)
let _ = pr_E (list_of_string "3")
(* esperado: (Acst 3, []) *)

let _ = pr_E (list_of_string "8+3+3")
(* esperado: (Apl (Apl (Acst 8, Acst 3), Acst 3), []) *)

let _ = pr_E (list_of_string "8+3a")
(* esperado: (Apl (Acst 8, Acst 3), ['a']) *)


