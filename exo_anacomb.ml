#use "anacomb.ml";;

(* CONTEXTO:
   Um jogo dá pontos por fichas lidas de uma string:
   - 'p' (pequena) vale 10 pontos
   - 'g' (grande)  vale 50 pontos
*)

(* NÍVEL 1 — Entender (-+>) e (epsilon_res):
   Escreva [p_ficha : (int, char) ranalist] que lê UMA ficha ('p' ou 'g')
   e devolve seu valor em pontos (10 ou 50).
   Dica: use [terminal 'p' -+> epsilon_res 10] e [+|]. *)


(* NÍVEL 2 — Entender (++> fun x ->):
   Escreva [p_bau : (int, char) ranalist] que lê um baú no formato "[f1,f2]"
   (ex: "[p,g]") e devolve a SOMA dos pontos das duas fichas (ex: 60).
   Dica: os caracteres '[', ',' e ']' não geram valor (use -+>),
   enquanto [p_ficha] gera um int que você precisa capturar com [++> fun x ->]. *)


(* NÍVEL 3 — Entender recursão em ranalist (igual ao Ex 7.2):
   Escreva [p_sequencia : (int, char) ranalist] que lê ZERO ou MAIS fichas
   seguidas (ex: "ppgp") e devolve a soma total dos pontos (ex: 80).
   Dica: a regra é S ::= Ficha S | ε. Lembre-se de começar com [fun l -> l |>]
   e colocar [epsilon_res 0] por último. *)
                            
let p_ficha: (int, char) ranalist = fun l ->
  l |> (terminal 'p' -+> epsilon_res 10) +| (terminal 'g' -+> epsilon_res 50)
                                            
let _ = p_ficha (list_of_string "gabc")      (* esperado: (50, ['a'; 'b'; 'c']) *)

let rec p_sequencia: (int, char) ranalist = fun l ->
  l |> (p_resenha +| epsilon_res 0)
and p_resenha: (int, char) ranalist = fun l ->
    l |>
    (p_ficha ++> (fun a ->
     p_sequencia ++> (fun b ->
             epsilon_res (a+b) )))

let p_bau: (int, char) ranalist = fun l ->
  l |> (terminal '[' -+>
        p_ficha ++> (fun f1 ->
        terminal ',' -+> p_ficha ++> (fun f2 ->
        terminal ']' -+> epsilon_res (f1+f2) 
        )))
  
let _ = p_bau (list_of_string "[p,g]xyz")    (* esperado: (60, ['x'; 'y'; 'z']) *)
let _ = p_sequencia (list_of_string "ppgp!") (* esperado: (80, ['!']) *)
let _ = p_sequencia (list_of_string "abc")   (* esperado: (0, ['a'; 'b'; 'c']) *)

type bau = Bau of int * int

let p_bau_ast : (bau, char) ranalist = fun l ->
  l |> (terminal '[' -+>
        p_ficha ++> (fun f1 ->
        terminal ',' -+> p_ficha ++> (fun f2 ->
          terminal ']' -+> epsilon_res (Bau (f1, f2)))))

let rec horner (acc: int) : (int, char) ranalist = fun l ->
  l |> (p_U_res ++> (fun c -> horner (acc * 10 + c))) +| epsilon_res acc
         
let _ = horner 0 (list_of_string "123");;        (* esperado: (123, []) *)
let _ = horner 42 (list_of_string "123 1981");;  (* esperado: (42123, [' '; '1'; '9'; '8'; '1']) *)

