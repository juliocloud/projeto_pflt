(* 1.1.4 Grammaire Whileb  *)

type var = A | B | C | D

type bexp =
  | Ava of var
  | Aco of bool
  | Bnot of bexp
  | Band of bexp * bexp
  | Bor of bexp * bexp
 
type winstr =
  | Skip
  | Assign of (var * bexp)
  | Seq of (winstr * winstr)
  | If of (bexp * winstr * winstr)
  | While of (bexp * winstr)

(*
  S ::= S2 | epsilon
  S2 ::= S2 ';' S2 | S1
  S1 ::= A | I | W

  A = V ':=' E
  I = 'i' '(' E ')' '{' S '}' '{' S '}'
  W = 'w' '(' E ')' '{' S '}' 
   
  // V -> value
  // B -> boolean
  // T -> value or boolean

  V ::= 'a' | 'b' | 'c' | 'd'
  B ::= '0' | '1'
  X ::= V | B
   
  S ::= S1 S' |  epsilon
  S' ::= ';' S1 S' |  epsilon

  On rajoute les nouvelles règles,
  E ::= E '+' T | T
  T :: T '.' F | F
  F ::= '!' F | X | '(' E ')'

  On élimine la récursion à gauche
  E ::= T E'
  E' ::= '+' T E' | epsilon
  T ::= F T'
  T' ::= '.' F T' | epsilon
  F ::= '!' F | X | '(' E ')' 
*)
