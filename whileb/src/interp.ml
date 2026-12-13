(* Ajout des chemins de recherche (depuis la racine, le sous-projet ou tests/) *)
#directory "lib";;
#directory "../lib";;
#directory "../../lib";;
#directory "whileb/src";;
#directory "src";;
#directory "../src";;

(* Chargement des dépendances *)
#use "anacomb.ml";;
#use "ast.ml";;
#use "parser.ml";;(* Ajout des chemins de recherche (depuis la racine ou depuis un sous-dossier) *)
#directory "lib";;
#directory "src";;
#directory "../lib";;
#directory "../src";;

type state = (var * bool) list

(* Recherche la valeur d'une variable dans la mémoire (false par défaut) *)
let rec get : var -> state -> bool = fun v s ->
  match s with
  | [] -> false
  | (v', b) :: s' -> if v' = v then b else get v s'

(* Met à jour ou ajoute une variable dans la mémoire sans doublons *)
let rec update : var -> bool -> state -> state = fun v b s ->
  match s with
  | [] -> [(v, b)]
  | (v', b') :: s' ->
    if v' = v
    then (v', b) :: s'
    else (v', b') :: update v b s'

let rec eval_bexp : (bexp -> state -> bool) =
  fun e s ->
  match e with
  | Ava (v) -> get v s 
  | Aco b -> b
  | Band (e1, e2) -> (eval_bexp e1 s) && (eval_bexp e2 s)
  | Bor (e1, e2) -> (eval_bexp e1 s) || (eval_bexp e2 s)
  | Bnot e -> not (eval_bexp e s)
    
let rec exec : (winstr -> state -> state) = fun p s ->
  match p with
  | Skip -> s
  | Assign (v, e) -> update v (eval_bexp e s) s
  | If (e, p1, p2) ->
    if eval_bexp e s
    then exec p1 s
    else exec p2 s
  | While (e, p) ->
    if eval_bexp e s
    then
      let s1 = exec p s in
      exec (While (e,p)) s1
    else s
  | Seq (p1, p2) ->
    let s1 = exec p1 s in
    let s2 = exec p2 s1 in
    s2;;

let executer_programme texte etat =
  exec (parse_programme texte) etat;;