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
  | If of (var * winstr * winstr)
  | While of (var * winstr);;

  (* 1.1.2 Grammaire (probablement recursive, et oui, recursive) *)

(*

   une sequence de programmes peut être:
   soit un programme
   soit un sequence de programmes
   
   S = S' | epsilon
   S' = S' ';' S' | S1
   S1 =
   | A
   | I
   | W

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
  
  S = S1 S' | epsilon
  S' = ';' S1 S' | epsilon
  S1 =
  | A
  | I
  | W
  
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
