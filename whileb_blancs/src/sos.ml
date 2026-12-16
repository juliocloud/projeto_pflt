(* 3.4 et 3.5 : Interpréteur à petits pas (SOS), compteur et mode interactif *)

(* 3.4.1 : Module d'abstraction de l'état mémoire *)

(*
  Remarque sur les structures mutables (ex. array) :
  L'utilisation d'un tableau mutable modifierait l'état en place par effet de
  bord. Cela empêcherait de conserver un historique fiable des états successifs
  (toutes les références pointeraient vers l'état final) et poserait problème
  en cas d'exécutions concurrentes ou exploratoires. On choisit donc une liste
  associative immuable encapsulée dans un module à type abstrait.
*)

module type STATE = sig
  type t
  val init : t
  val get : var -> t -> bool
  val update : var -> bool -> t -> t
  val eval_bexp : bexp -> t -> bool
  val affecter : var -> bexp -> t -> t
  val to_string : t -> string
end

module State : STATE = struct
  type t = (var * bool) list

  (* Initialise toutes les variables booléennes à 0 (false) *)
  let init : t =
    [(A, false); (B, false); (C, false); (D, false)]

  (* Lit la valeur d'une variable dans l'état (false par défaut) *)
  let rec get : var -> t -> bool = fun v s ->
    match s with
    | [] -> false
    | (v', b) :: s' -> if v' = v then b else get v s'

  (* Met à jour la valeur d'une variable sans effet de bord ni doublon *)
  let rec update : var -> bool -> t -> t = fun v b s ->
    match s with
    | [] -> [(v, b)]
    | (v', b') :: s' ->
      if v' = v then (v', b) :: s'
      else (v', b') :: update v b s'

  (* Évalue une expression booléenne dans l'état courant *)
  let rec eval_bexp : bexp -> t -> bool = fun e s ->
    match e with
    | Ava v -> get v s
    | Aco b -> b
    | Bnot e1 -> not (eval_bexp e1 s)
    | Band (e1, e2) -> (eval_bexp e1 s) && (eval_bexp e2 s)
    | Bor (e1, e2) -> (eval_bexp e1 s) || (eval_bexp e2 s)

  (* Exécute une instruction d'affectation v := e sur l'état s *)
  let affecter : var -> bexp -> t -> t = fun v e s ->
    update v (eval_bexp e s) s

  (* Convertit l'état en chaîne lisible pour l'affichage *)
  let to_string : t -> string = fun s ->
    let bit : bool -> string = fun b -> if b then "1" else "0" in
    Printf.sprintf "{ a=%s; b=%s; c=%s; d=%s }"
      (bit (get A s))
      (bit (get B s))
      (bit (get C s))
      (bit (get D s))
end

(* Fonctions d'affichage de l'AST (utilisées par le mode interactif 3.5) *)

let string_of_var : var -> string = fun v ->
  match v with
  | A -> "a"
  | B -> "b"
  | C -> "c"
  | D -> "d"

let rec string_of_bexp : bexp -> string = fun e ->
  match e with
  | Ava v -> string_of_var v
  | Aco true -> "1"
  | Aco false -> "0"
  | Bnot e1 -> "!(" ^ string_of_bexp e1 ^ ")"
  | Band (e1, e2) -> "(" ^ string_of_bexp e1 ^ "." ^ string_of_bexp e2 ^ ")"
  | Bor (e1, e2) -> "(" ^ string_of_bexp e1 ^ "+" ^ string_of_bexp e2 ^ ")"

let rec string_of_winstr : winstr -> string = fun p ->
  match p with
  | Skip -> "skip"
  | Assign (v, e) -> string_of_var v ^ ":=" ^ string_of_bexp e
  | Seq (p1, p2) -> string_of_winstr p1 ^ "; " ^ string_of_winstr p2
  | If (e, p1, p2) ->
    "i(" ^ string_of_bexp e ^ "){" ^ string_of_winstr p1 ^ "}{" ^ string_of_winstr p2 ^ "}"
  | While (e, corps) ->
    "w(" ^ string_of_bexp e ^ "){" ^ string_of_winstr corps ^ "}"

(* 3.4.2 : Type config et fonction de transition élémentaire (faire_un_pas) *)

type config =
  | Inter of winstr * State.t
  | Final of State.t

(* Effectue exactement une transition à petits pas (SOS_1) *)
let rec faire_un_pas : winstr -> State.t -> config = fun p s ->
  match p with
  | Skip -> Final s
  | Assign (v, e) -> Final (State.affecter v e s)
  | Seq (p1, p2) ->
    (match faire_un_pas p1 s with
     | Final s' -> Inter (p2, s')
     | Inter (p1', s') -> Inter (Seq (p1', p2), s'))
  | If (e, p1, p2) ->
    if State.eval_bexp e s
    then Inter (p1, s)
    else Inter (p2, s)
  | While (e, corps) ->
    if State.eval_bexp e s
    then Inter (Seq (corps, While (e, corps)), s)
    else Final s

(* 3.4.3 : Exécution complète jusqu'à une configuration finale *)

let executer : winstr -> State.t = fun p ->
  let rec aux : winstr -> State.t -> State.t = fun prog s ->
    match faire_un_pas prog s with
    | Final s_fin -> s_fin
    | Inter (prog_suiv, s_suiv) -> aux prog_suiv s_suiv
  in
  aux p State.init

(* 3.5 : Instrumentation avec compteur de pas *)

(* Renvoie l'état final et le nombre total de transitions SOS effectuées *)
let executer_compteur : winstr -> State.t * int = fun p ->
  let rec aux : winstr -> State.t -> int -> State.t * int = fun prog s nb_pas ->
    match faire_un_pas prog s with
    | Final s_fin -> (s_fin, nb_pas + 1)
    | Inter (prog_suiv, s_suiv) -> aux prog_suiv s_suiv (nb_pas + 1)
  in
  aux p State.init 0

(* Exécute le programme et affiche le nombre de pas ainsi que l'état final *)
let executer_et_afficher : winstr -> State.t = fun p ->
  let (s_fin, nb_pas) = executer_compteur p in
  Printf.printf "Exécution SOS terminée en %d pas. État final : %s\n"
    nb_pas (State.to_string s_fin);
  s_fin

(* 3.5 : Mode interactif pas à pas *)

let executer_interactif : winstr -> State.t = fun p ->
  let rec boucle : winstr -> State.t -> int -> bool -> State.t = fun prog s pas continu ->
    Printf.printf "\nPas %d\n" pas;
    Printf.printf "État      : %s\n" (State.to_string s);
    Printf.printf "Programme : %s\n" (string_of_winstr prog);
    let action =
      if continu then Some true
      else begin
        print_string "[Entrée = pas suivant | c = finir sans pause | q = quitter] > ";
        flush stdout;
        match String.trim (read_line ()) with
        | "q" | "Q" -> None
        | "c" | "C" -> Some true
        | _ -> Some false
      end
    in
    match action with
    | None ->
      print_endline "\nExécution interrompue par l'utilisateur.";
      s
    | Some mode_continu ->
      (match faire_un_pas prog s with
       | Final s_fin ->
         Printf.printf "\nExécution terminée en %d pas\n" (pas + 1);
         Printf.printf "État final : %s\n" (State.to_string s_fin);
         s_fin
       | Inter (prog_suiv, s_suiv) ->
         boucle prog_suiv s_suiv (pas + 1) mode_continu)
  in
  boucle p State.init 0 false