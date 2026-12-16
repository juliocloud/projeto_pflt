(** 1.1.1 **)

type var = A | B | C | D
           
type bexp = 
| Btrue | Bfalse
| Bnot of bexp
| Band of bexp * bexp
| Bor of bexp * bexp
| Beq of bexp * bexp
| Bvar of var;;


type winstr =
  | Skip                          (* ne rien faire *)
  | Assign of var * bexp          (* v := e *)
  | Seq    of winstr * winstr         (* P ; Q *)
  | If     of bexp * winstr * winstr   (* i(v){P}{Q} *)
  | While  of bexp * winstr          (* w(v){P} *)

let exemple =
  Seq (Assign (A, Btrue),
  Seq (Assign (B, Btrue),
  Seq (Assign (C, Btrue),
       While (Bvar A,
         If (Bvar C, Seq (Assign (C, Bfalse), Assign (A, Bvar B)),
                Seq (Assign (B, Bfalse), Assign (C, Bvar A)))))));;

#use "anacomb.ml";;

(*
# 1.1.2 - Gramática Natural
V ::= 'a' | 'b' | 'c' | 'd'
C ::= '0' | '1'
E ::= V | C
I ::= 
	V ':' '=' E |
	'i' '(' V ')' '{' P '}' '{' P '}' |
	'w' '(' V ')' '{' P '}' |
	epsilon
P ::= P ';' I | I 

# 1.1.3 - Eliminação da recursão à esquerda
Identificando alfa e beta
	alfa = ';' I 
	beta = I 
Fazendo a transformação:
	P ::= beta P' 
	P' ::= alfa P' | epsilon
Substituindo, então:
	P ::= I P'
	P' ::= ';' I P' | epsilon

# 1.1.1 - Tipos OCaml

type var = A | B | C | D
type bexp = Btrue | Bfalse 
type exp = Var of var | Cst of bexp

(* I e P juntos num só*)
(*
Os tipos em OCaml vem da gramática natural, 
então não nos preocupamos com recursão à esquerda
*)
type winstr = 
| Skip 
| Assign of var * exp
| Seq of winstr * winstr
| If of exp * winstr * winstr 
| While of exp * winstr
*)

let est_var : char -> bool = fun c ->
  c = 'a' || c = 'b' || c = 'c' || c = 'd'

let est_cst : char -> bool = fun c ->
  c = '0' || c = '1'
  
let pa_V : char analist = fun l -> l |>  terminal_cond est_var

let pa_C : char analist = fun l -> l |> terminal_cond est_cst

let pa_E : char analist = fun l -> l |> pa_V -| pa_C

let rec pa_P' : char analist = fun l ->
  l |> (terminal ';' --> pa_I --> pa_P') -| epsilon
and pa_P : char analist = fun l -> 
  l |> pa_I --> pa_P'
and pa_I : char analist = fun l ->
  l |> (pa_V --> terminal ':' --> terminal '=' --> pa_E) -|
       (terminal 'i' --> terminal '(' --> pa_V --> terminal ')'
       --> terminal '{' --> pa_P --> terminal '}' --> terminal '{' --> pa_P --> terminal '}') -|
       (terminal 'w' --> terminal '(' --> pa_V --> terminal ')'--> terminal '{' --> pa_P--> terminal '}') -|
       epsilon
  
let _ = pa_P (list_of_string "a:=1")
let _ = pa_P (list_of_string "a:=1;b:=0;i(a){c:=b}{}")
let _ = pa_P (list_of_string "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}");;

let pr_V : (var, char) ranalist = fun l ->
  l |>
  (terminal 'a' -+> epsilon_res A) +|
  (terminal 'b' -+> epsilon_res B) +|
  (terminal 'c' -+> epsilon_res C) +|
  (terminal 'd' -+> epsilon_res D)

let pr_C : (bexp, char) ranalist = fun l ->
  l |>
  (terminal '0' -+> epsilon_res Bfalse) +|
  (terminal '1' -+> epsilon_res Btrue)

let pr_E : (bexp, char) ranalist = fun l ->
  l |>
  (pr_V ++> (fun v -> epsilon_res (Bvar v))) +|
  pr_C

let rec pr_P : (winstr, char) ranalist = fun l ->
  l |>
  pr_I ++> (fun i -> pr_P' i)
and pr_P' (acc: winstr) : (winstr, char) ranalist = fun l ->
  l |>
  (terminal ';' -+> pr_I ++> (fun i -> pr_P' (Seq (acc, i)))) +|
  epsilon_res acc
and pr_I : (winstr, char) ranalist = fun l ->
  l |>
  (*Assign*)
  (pr_V ++> (fun v -> terminal ':' --> terminal '=' -+> pr_E ++> (fun e -> epsilon_res (Assign (v, e))))) +|
  (*If*)
  (terminal 'i' --> terminal '(' -+> pr_E ++> (fun v ->
       terminal ')' --> terminal '{' -+> pr_P ++> (fun p1 ->
           terminal '}' --> terminal '{' -+> pr_P ++> (fun p2 ->
               terminal '}' -+> epsilon_res (If (v, p1, p2)))))) +|
  (*While*)
  (terminal 'w' --> terminal '(' -+> pr_E ++> (fun v ->
       terminal ')' --> terminal '{' -+> pr_P ++> (fun p ->
         terminal '}' -+> epsilon_res (While (v, p))))) +|
  epsilon_res Skip

let parse_P s = pr_P (list_of_string s)

let () =
  (* 1. Instruções isoladas *)
  assert (parse_P ""      = (Skip, []));
  assert (parse_P "a:=1"  = (Assign (A, Btrue), []));
  assert (parse_P "b:=a"  = (Assign (B, Bvar A), []));

  (* 2. Sequência associada à esquerda *)
  assert (
    parse_P "a:=1;b:=0;c:=a"
    = (Seq (Seq (Assign (A, Btrue), Assign (B, Bfalse)), Assign (C, Bvar A)), [])
  );

  (* 3. If com bloco else vazio (Skip) *)
  assert (
    parse_P "i(a){c:=b}{}"
    = (If (Bvar A, Assign (C, Bvar B), Skip), [])
  );

  (* 4. Programa completo do enunciado *)
  assert (
    parse_P "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}"
    = (
      Seq (
        Seq (
          Seq (Assign (A, Btrue), Assign (B, Btrue)),
          Assign (C, Btrue)
        ),
        While (
          Bvar A,
          If (
            Bvar C,
            Seq (Assign (C, Bfalse), Assign (A, Bvar B)),
            Seq (Assign (B, Bfalse), Assign (C, Bvar A))
          )
        )
      ),
      []
    )
  );

  print_endline "WHILEb-- ranalist 100% aprovado!"
;;
