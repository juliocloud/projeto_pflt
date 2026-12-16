(* 2.1.3 & 2.1.4 : Analyseur syntaxique WHILEb avec gestion des blancs *)

(* Gestion des espaces, tabulations et retours à la ligne (2.1.4) *)
let p_blanc : char analist =
  terminal ' ' -| terminal '\t' -| terminal '\n' -| terminal '\r'

let rec p_blancs : char analist = fun l ->
  l |> (p_blanc --> p_blancs) -| epsilon

(* Enveloppe un terminal pour ignorer les blancs avant et après *)
let tok (p : char analist) : char analist =
  p_blancs --> p --> p_blancs

(* Les terminaux de base *)
let p_parouv : char analist = tok (terminal '(')
let p_parferm : char analist = tok (terminal ')')
let p_accouv : char analist = tok (terminal '{')
let p_accoferm : char analist = tok (terminal '}')

let p_i : char analist = tok (terminal 'i')
let p_w : char analist = tok (terminal 'w')

let p_a : char analist = tok (terminal 'a')
let p_b : char analist = tok (terminal 'b')
let p_c : char analist = tok (terminal 'c')
let p_d : char analist = tok (terminal 'd')

let p_0 : char analist = tok (terminal '0')
let p_1 : char analist = tok (terminal '1')

(* Opérateur ':=' : aucun blanc autorisé entre ':' et '=' *)
let p_pp : char analist = terminal ':'
let p_eqq : char analist = terminal '='
let p_eq : char analist = tok (p_pp --> p_eqq)

let p_pvir : char analist = tok (terminal ';')
let p_plus : char analist = tok (terminal '+')
let p_point : char analist = tok (terminal '.')
let p_not : char analist = tok (terminal '!')

(* Analyseur syntaxique pur (analist) *)

let p_B : char analist = p_0 -| p_1
let p_V : char analist = p_a -| p_b -| p_c -| p_d
let p_X : char analist = p_V -| p_B

(* Définitions mutuellement récursives pour la grammaire WHILEb *)
let rec p_S : char analist = fun l ->
  l |> (p_blancs --> ((p_S1 --> p_S') -| epsilon))

and p_S' : char analist = fun l ->
  l |> (p_pvir --> p_S1 --> p_S') -| epsilon

and p_S1 : char analist = fun l ->
  l |> p_A -| p_I -| p_W

and p_E : char analist = fun l ->
  l |> p_T --> p_E'

and p_E' : char analist = fun l ->
  l |> (p_plus --> p_T --> p_E') -| epsilon

and p_T : char analist = fun l ->
  l |> p_F --> p_T'

and p_T' : char analist = fun l ->
  l |> (p_point --> p_F --> p_T') -| epsilon

and p_F : char analist = fun l ->
  l |> (p_not --> p_F)
    -| p_X
    -| (p_parouv --> p_E --> p_parferm)

and p_A : char analist = fun l ->
  l |> p_V --> p_eq --> p_E

and p_I : char analist = fun l ->
  l |> p_i --> p_parouv --> p_E --> p_parferm -->
       p_accouv --> p_S --> p_accoferm -->
       p_accouv --> p_S --> p_accoferm

and p_W : char analist = fun l ->
  l |> p_w --> p_parouv --> p_E --> p_parferm -->
       p_accouv --> p_S --> p_accoferm

(* Analyseur avec construction de l'AST (ranalist) *)

(* Feuilles réutilisant les terminaux déjà enveloppés avec tok *)
let pr_a : (var, char) ranalist = p_a -+> epsilon_res A
let pr_b : (var, char) ranalist = p_b -+> epsilon_res B
let pr_c : (var, char) ranalist = p_c -+> epsilon_res C
let pr_d : (var, char) ranalist = p_d -+> epsilon_res D

let pr_0 : (bexp, char) ranalist = p_0 -+> epsilon_res (Aco false)
let pr_1 : (bexp, char) ranalist = p_1 -+> epsilon_res (Aco true)

let pr_B : (bexp, char) ranalist = pr_0 +| pr_1
let pr_V : (var, char) ranalist = pr_a +| pr_b +| pr_c +| pr_d

let pr_X : (bexp, char) ranalist = fun l ->
  l |> (pr_V ++> (fun v -> epsilon_res (Ava v)))
    +| pr_B

let rec pr_S : (winstr, char) ranalist = fun l ->
  l |> (p_blancs -+> ((pr_S1 ++> (fun s -> pr_S' s)) +| epsilon_res Skip))

and pr_S' (acc : winstr) : (winstr, char) ranalist = fun l ->
  l |> (p_pvir -+> pr_S1 ++> (fun s -> pr_S' (Seq (acc, s))))
    +| epsilon_res acc

and pr_S1 : (winstr, char) ranalist = fun l ->
  l |> pr_A +| pr_I +| pr_W

and pr_E : (bexp, char) ranalist = fun l ->
  l |> pr_T ++> (fun t -> pr_E' t)

and pr_E' (acc : bexp) : (bexp, char) ranalist = fun l ->
  l |> (p_plus -+> pr_T ++> (fun t -> pr_E' (Bor (acc, t))))
    +| epsilon_res acc

and pr_T : (bexp, char) ranalist = fun l ->
  l |> pr_F ++> (fun f -> pr_T' f)

and pr_T' (acc : bexp) : (bexp, char) ranalist = fun l ->
  l |> (p_point -+> pr_F ++> (fun f -> pr_T' (Band (acc, f))))
    +| epsilon_res acc

and pr_F : (bexp, char) ranalist = fun l ->
  l |> (p_not -+> pr_F ++> (fun e -> epsilon_res (Bnot e)))
    +| pr_X
    +| (p_parouv -+> pr_E ++> (fun e -> p_parferm -+> epsilon_res e))

and pr_A : (winstr, char) ranalist = fun l ->
  l |> pr_V ++> (fun v ->
         p_eq -+> pr_E ++> (fun a ->
           epsilon_res (Assign (v, a))))

and pr_I : (winstr, char) ranalist = fun l ->
  l |> (p_i --> p_parouv -+> pr_E ++> (fun e ->
          p_parferm --> p_accouv -+> pr_S ++> (fun s1 ->
            p_accoferm --> p_accouv -+> pr_S ++> (fun s2 ->
              p_accoferm -+> epsilon_res (If (e, s1, s2))))))

and pr_W : (winstr, char) ranalist = fun l ->
  l |> (p_w --> p_parouv -+> pr_E ++> (fun e ->
          p_parferm --> p_accouv -+> pr_S ++> (fun s ->
            p_accoferm -+> epsilon_res (While (e, s)))))

let parse s =
  match pr_S (list_of_string s) with
  | (p, []) -> p
  | _ -> raise Echec;;