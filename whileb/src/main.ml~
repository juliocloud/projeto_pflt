#use "anacomb.ml";;

(* 1.1.1 Hierarchie de types *)

type var =
  | A
  | B
  | C
  | D;;

type aexp =
  | Ava of var
  | Aco of bool;;

type winstr =
  | Skip
  | Assign of (var * aexp)
  | Seq of (winstr * winstr)
  | If of (aexp * winstr * winstr)
  | While of (var * winstr);;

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

let p_B : char analist = p_0 -| p_1 

let p_V : char analist = p_a -| p_b -| p_c -| p_d;;
let p_T : char analist = p_V -| p_B;;

let p_A : char analist = p_V --> p_eq --> p_T;;

(* Circular definitions (requires and)*)
let rec p_S : char analist = fun l ->  (p_S1 --> p_S') l

and p_I : char analist = fun l -> l |> p_i --> p_parouv --> p_V --> p_parferm --> 
  p_accouv  --> p_S --> p_accoferm --> 
  p_accouv  --> p_S --> p_accoferm
  
and p_W : char analist = fun l -> l |> p_w --> p_parouv --> p_V --> p_parferm --> 
  p_accouv --> p_S --> p_accoferm

and p_S' : char analist = fun l -> l |> (p_pvir --> p_S1 --> p_S') -| epsilon 

and p_S1 : char analist = fun l -> l |> 
  p_A -|
  p_I -|
  p_W -|
  epsilon
;;
  
(* Quelques tests *)

let programme = "a:=0;b:=0;i(a){b:=1}{b:=0}";;
let programme_l = list_of_string programme;;
let () = assert (p_S programme_l = []);;
p_S programme_l;;

(* 1.1.2 Grammaire (probablement recursive, et oui, recursive) *)

(*

   une sequence de programmes peut être:
   soit un programme
   soit, uen sequence de 2 programmes
   
   S = S1
   S = S ';' S
   S1 =
   | A
   | I
   | W
   | epsilon

   A = V ':=' T
   I = 'i' '(' V ')' '{' S '}' '{' S '}'
   W = 'w' '(' V ')' '{' S '}' 
   
   // V -> value
   // B -> boolean
   // T -> value or boolean

   V = 'a' | 'b' | 'c' | 'd'
   B = '0' | '1'
   T = V | B

*)

(* 1.1.3 Grammaire sans recursion à gauche *)

(*  

  la règle original de s nous donne S1 ';' S1 ';' S1 ...
  on a besoin d'un type qui exprime: S1 suivi de ';' S1 n fois
  donc S = S1 S' (s1 suivi de s', qui va être notre recursion)

  s' va être ';' s1 suivi de SOIT epsilon, SOIT un aure ';' s1. voilà
  
  S = S1 S'
  S' = ';' S1 S'
  S' = epsilon
  
*)

(* 1.2.1 *)
(*

rule iftrue 
                            P  
[[expr]]s1 = true       s1  -->  s2
-----------------------------------
           if expr P Q
            s1 --> s2
            

rule iffalse
                             Q            
[[expr]]s1 = false      s1  --> s3
-----------------------------------
            if expr P Q
             s1 --> s3

             *)





