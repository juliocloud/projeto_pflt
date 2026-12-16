(* Ajout des chemins de recherche (depuis la racine ou depuis un sous-dossier) *)
#directory "lib";;
#directory "src";;
#directory "../lib";;
#directory "../src";;

#use "anacomb.ml";;
#use "ast.ml";;

(* 2.1.3 complementer l'analyseur pour whileb*)

(* prend char list, et rendre char list*)
(* Les terminaux *)
let p_parouv : char analist = terminal '(';;
let p_parferm : char analist = terminal ')';;
let p_accouv : char analist = terminal '{';;
let p_accoferm : char analist = terminal '}';;
 
let p_i : char analist = terminal 'i';;
let p_w : char analist = terminal 'w';;

let p_a : char analist = terminal 'a';;
let p_b : char analist = terminal 'b';;
let p_c : char analist = terminal 'c';;
let p_d : char analist = terminal 'd';;

let p_0 : char analist = terminal '0';;
let p_1 : char analist = terminal '1';;

let p_pp : char analist = terminal ':';;
let p_eqq : char analist = terminal '=';;
let p_pvir : char analist = terminal ';';;
let p_plus : char analist = terminal '+';;
let p_point : char analist = terminal '.';;
let p_not : char analist = terminal '!';;

let testing = ['(';')';'{'];;

(* Testing quelques terminaux *)
let remove_parouv = p_parouv testing;;
let () = assert (remove_parouv = [')';'{']);;

let remove_parferm = p_parferm remove_parouv;;
let () = assert (remove_parferm = ['{']);;

(* := *)
let p_eq : char analist = p_pp --> p_eqq;;

(* Les non-terminaux *)

let p_B : char analist = p_0 -| p_1 

let p_V : char analist = p_a -| p_b -| p_c -| p_d;;
let p_X : char analist = p_V -| p_B;;

(* Circular definitions (requires and)*)
let rec p_S : char analist = fun l ->
  l |> ((p_S1 --> p_S') -| epsilon)

and p_S' : char analist = fun l ->
  l |> (p_pvir --> p_S1 --> p_S') -| epsilon 

and p_S1 : char analist = fun l -> l |> 
  (p_A -| p_I -| p_W)

and p_E : char analist = fun l -> l |>
  p_T --> p_E'
  
and p_E' : char analist = fun l -> l |>
  (p_plus --> p_T --> p_E') -| epsilon
  
and p_T : char analist = fun l -> l |>
  p_F --> p_T'
  
and p_T' : char analist = fun l -> l |>
  (p_point --> p_F --> p_T') -| epsilon
  
and p_F : char analist = fun l -> l |>
  (p_not --> p_F) -|
  (p_X) -|
  (p_parouv --> p_E --> p_parferm)

and p_A : char analist = fun l -> l |>
  p_V --> p_eq --> p_E

and p_I : char analist = fun l -> l |>
  p_i --> p_parouv --> p_E --> p_parferm --> 
  p_accouv  --> p_S --> p_accoferm --> 
  p_accouv  --> p_S --> p_accoferm
  
and p_W : char analist = fun l -> l |>
  p_w --> p_parouv --> p_E --> p_parferm --> 
  p_accouv --> p_S --> p_accoferm
;;

(*Ranalist pour AST*)
let pr_a : (var, char) ranalist = p_a -+> epsilon_res A;;
let pr_b : (var, char) ranalist = p_b -+> epsilon_res B;;
let pr_c : (var, char) ranalist = p_c -+> epsilon_res C;;
let pr_d : (var, char) ranalist = p_d -+> epsilon_res D;;

let pr_0 : (bexp, char) ranalist = p_0 -+> epsilon_res (Aco false);;
let pr_1 : (bexp, char) ranalist = p_1 -+> epsilon_res (Aco true);;

let pr_B : (bexp, char) ranalist = pr_0 +| pr_1
let pr_V : (var, char) ranalist = pr_a +| pr_b +| pr_c +| pr_d
let pr_X : (bexp, char) ranalist = fun l ->
  l |>
  (pr_V ++> (fun v ->
      epsilon_res (Ava v)))
  +| pr_B


let _ = pr_V (list_of_string "a");;

let rec pr_S : (winstr, char) ranalist = fun l ->
  l |> ((pr_S1 ++> (fun s -> pr_S' s)) +| epsilon_res Skip)
       
and pr_S' (acc: winstr) : (winstr, char) ranalist = fun l ->
  l |> (p_pvir -+> pr_S1 ++> (fun s -> pr_S' (Seq (acc, s)))) +| epsilon_res acc
  
and pr_S1 : (winstr, char) ranalist = fun l ->
  l |> pr_A +| pr_I +| pr_W

and pr_E : (bexp, char) ranalist = fun l -> l |>
  pr_T ++> (fun t -> pr_E' t)
  
and pr_E' (acc: bexp) : (bexp, char) ranalist = fun l -> l |>
  (p_plus -+> pr_T ++> (fun t -> pr_E' (Bor (acc, t)))) +| epsilon_res acc
  
and pr_T : (bexp, char) ranalist = fun l -> l |>
  pr_F ++> (fun f -> pr_T' f)
  
and pr_T' (acc: bexp) : (bexp, char) ranalist = fun l -> l |>
  (p_point -+> pr_F ++> (fun f -> pr_T' (Band (acc, f)))) +| epsilon_res acc
  
and pr_F : (bexp, char) ranalist = fun l -> l |>
  (p_not -+> pr_F ++> (fun e -> epsilon_res (Bnot e)))
  +| pr_X  
  +| (p_parouv -+> pr_E ++> (fun e -> p_parferm -+> epsilon_res e))

and pr_A : (winstr, char) ranalist = fun l ->
  l |>
  pr_V ++> (fun v ->
      p_eq -+> pr_E ++> (fun a ->
          epsilon_res (Assign (v, a))))
  
and pr_I : (winstr, char) ranalist = fun l ->
  l |>
  (p_i --> p_parouv -+> pr_E ++> (fun e ->
       p_parferm --> p_accouv -+> pr_S ++> (fun s1 ->
           p_accoferm --> p_accouv -+> pr_S ++> (fun s2 ->
               p_accoferm -+> epsilon_res (If (e, s1, s2))))))
  
and pr_W : (winstr, char) ranalist = fun l ->
  l |>
  (p_w --> p_parouv -+> pr_E ++> (fun e ->
       p_parferm --> p_accouv -+> pr_S ++> (fun s ->
         p_accoferm -+> epsilon_res (While (e, s)))));;


(* 2.1.4 Gestion des blancs (version simplifiée). La version complète est dans whileb_blancs/src/parser.ml. *)
let blanc c =
  c = ' ' || c = '\t' || c = '\n' || c = '\r';;

let supp_blanc l =
  List.filter (fun c -> not (blanc c)) l;;

let parse s =
  match pr_S (supp_blanc (list_of_string s)) with
  | (p, []) -> p
  | _ -> raise Echec;;