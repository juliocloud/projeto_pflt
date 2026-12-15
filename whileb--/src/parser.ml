(* Ajout des chemins de recherche (depuis la racine, le sous-projet ou tests/) *)
#directory "lib";;
#directory "../lib";;
#directory "../../lib";;
#directory "whileb--/src";;
#directory "src";;
#directory "../src";;

(* Chargement des dépendances *)
#use "anacomb.ml";;
#use "ast.ml";;

(* 2.1.1 analyseur *)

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

let testing = ['(';')';'{'];;

(* Testing quelques terminaux *)
let remove_parouv = p_parouv testing;;
let () = assert (remove_parouv = [')';'{']);;

let remove_parferm = p_parferm remove_parouv;;
let () = assert (remove_parferm = ['{']);;

(* := *)
let p_eq : char analist = p_pp --> p_eqq;;

(* Les non-terminaux *)

let p_B : char analist = p_0 -| p_1;;

let p_V : char analist = p_a -| p_b -| p_c -| p_d;;
let p_T : char analist = p_V -| p_B;;

let p_A : char analist = p_V --> p_eq --> p_T;;

(* Circular definitions (requires and)*)
let rec p_S : char analist = fun l -> l |> ((p_S1 --> p_S') -| epsilon)

and p_I : char analist = fun l -> l |> p_i --> p_parouv --> p_V --> p_parferm --> 
  p_accouv  --> p_S --> p_accoferm --> 
  p_accouv  --> p_S --> p_accoferm
  
and p_W : char analist = fun l -> l |> p_w --> p_parouv --> p_V --> p_parferm --> 
  p_accouv --> p_S --> p_accoferm

and p_S' : char analist = fun l -> l |> (p_pvir --> p_S1 --> p_S') -| epsilon 

and p_S1 : char analist = fun l -> l |> 
  p_A -|
  p_I -|
  p_W
;;

(*Ranalist pour AST*)
let pr_a : (var, char) ranalist = p_a -+> epsilon_res A;;
let pr_b : (var, char) ranalist = p_b -+> epsilon_res B;;
let pr_c : (var, char) ranalist = p_c -+> epsilon_res C;;
let pr_d : (var, char) ranalist = p_d -+> epsilon_res D;;

let pr_0 : (aexp, char) ranalist = p_0 -+> epsilon_res (Aco false);;
let pr_1 : (aexp, char) ranalist = p_1 -+> epsilon_res (Aco true);;

let pr_B : (aexp, char) ranalist = pr_0 +| pr_1;;
let pr_V : (var, char) ranalist = pr_a +| pr_b +| pr_c +| pr_d;;
let pr_T : (aexp, char) ranalist = fun l ->
  l |>
  (pr_V ++> (fun v ->
      epsilon_res (Ava v)))
  +| pr_B;;


let _ = pr_V (list_of_string "a");;

let pr_A : (winstr, char) ranalist = fun l ->
  l |>
  pr_V ++> (fun v ->
      p_eq -+> pr_T ++> (fun e ->
          epsilon_res (Assign (v, e))));;


let rec pr_S : (winstr, char) ranalist = fun l ->
  l |> ((pr_S1 ++> (fun s -> pr_S' s)) +| epsilon_res Skip)
       
and pr_S' (acc: winstr) : (winstr, char) ranalist = fun l ->
  l |> (p_pvir -+> pr_S1 ++> (fun s -> pr_S' (Seq (acc, s)))) +| epsilon_res acc
  
and pr_S1 : (winstr, char) ranalist = fun l ->
  l |> (pr_A +| pr_I +| pr_W)

and pr_I : (winstr, char) ranalist = fun l ->
  l |>
  (p_i --> p_parouv -+> pr_V ++> (fun v ->
       p_parferm --> p_accouv -+> pr_S ++> (fun s1 ->
           p_accoferm --> p_accouv -+> pr_S ++> (fun s2 ->
               p_accoferm -+> epsilon_res (If (v, s1, s2))))))
  
and pr_W : (winstr, char) ranalist = fun l ->
  l |>
  (p_w --> p_parouv -+> pr_V ++> (fun v ->
       p_parferm --> p_accouv -+> pr_S ++> (fun s ->
         p_accoferm -+> epsilon_res (While (v, s)))));;

(* 2.1.4 Gestion des blancs *)
let blanc l =
  l = ' ' || l = '\t' || l = '\n' || l = '\r';;

let supp_blanc l =
  List.filter (fun c -> not (blanc c)) l;;

let parse s =
  match pr_S (supp_blanc (list_of_string s)) with
  | (p, []) -> p
  | _ -> raise Echec;;