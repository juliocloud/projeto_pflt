#use "anacomb.ml";;
#use "analist.ml";;
(* Gramática (recursão mútua):
   B ::= '(' B ')' | C
   C ::= 'x' | 'y' C | 'z' B C | e
*)

type boite = Emb of boite | Cont of contenu
and contenu = X | Y of contenu | Z of boite * contenu | Quedalle

let rec p_B: char analist = fun l -> l |>
  (terminal '(' --> p_B --> terminal ')')
  -| p_C
and
  p_C : char analist = fun l -> l |>
    terminal 'x'
    -| (terminal 'y' --> p_C)
    -| (terminal 'z' --> p_B --> p_C)
    -| epsilon

let test = list_of_string "((yz(yyx)yx))a"
let test_B = p_B test


(*
U ::= '0' | '1' | '2' | ...
A ::= U C
C ::= A | epsilon
*)

let est_chiffre c = '0' <= c && c <= '9'

let p_U =  terminal_cond est_chiffre

let rec p_C = fun l ->
  try p_A l with Echec -> epsilon
and p_A = fun l ->
  let l = p_U l in
  let l = p_C l in l

let val_chiffre:  char -> int option = fun c ->
  match c with
  | '0'..'9' -> Some ((int_of_char c) - (int_of_char '0'))
  | _ -> None

let p_U_res: (int, char) ranalist = terminal_res val_chiffre

let rec p_C_res: (int, char) ranalist = fun l ->
  l |> (p_A_res +| epsilon_res 0) 
and p_A_res: (int, char) ranalist = fun l ->
  l |> (
  (* p_U_res ++> fun u -> ... é igual a let (u,l) = p_U_res l in *)
  p_U_res ++> (fun u ->
  p_C_res ++> (fun c ->
  epsilon_res (u+c)))) 
  
(* fun u -> ... recebe o resultado de p_U_res*)
let test = p_C_res (list_of_string "123");;

let _ = p_ficha (list_of_string "gabc")      (* esperado: (50, ['a'; 'b'; 'c']) *)
let _ = p_bau (list_of_string "[p,g]xyz")    (* esperado: (60, ['x'; 'y'; 'z']) *)
let _ = p_sequencia (list_of_string "ppgp!") (* esperado: (80, ['!']) *)
let _ = p_sequencia (list_of_string "abc")   (* esperado: (0, ['a'; 'b'; 'c']) *)
