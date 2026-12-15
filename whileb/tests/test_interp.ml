(* Ajout des chemins de recherche (depuis la racine, whileb/ ou whileb/tests/) *)
#directory "lib";;
#directory "../lib";;
#directory "../../lib";;
#directory "whileb/src";;
#directory "src";;
#directory "../src";;

(* Chargement des dépendances *)
#use "anacomb.ml";;
#use "ast.ml";;
#use "parser.ml";;
#use "interp.ml";;

(* Exécute un programme WHILEb depuis une mémoire vide *)
let run (code : string) : state =
  exec_str code []

(* ========================================================================== *)
(* 1. Tests unitaires de la mémoire et de l'évaluation booléenne              *)
(* ========================================================================== *)

let () =
  let s0 = [] in
  assert (get A s0 = false);

  let s1 = update A true s0 in
  let s2 = update B false s1 in
  let s3 = update A false s2 in
  (* Vérifie la mise à jour sans doublons *)
  assert (get A s3 = false);
  assert (get B s3 = false);
  assert (List.length s3 = 2);

  (* Tables de vérité sur eval_bexp *)
  let st = [(A, true); (B, false)] in
  assert (eval_bexp (Bnot (Ava A)) st = false);
  assert (eval_bexp (Bnot (Ava B)) st = true);
  assert (eval_bexp (Band (Ava A, Ava B)) st = false);
  assert (eval_bexp (Band (Ava A, Bnot (Ava B))) st = true);
  assert (eval_bexp (Bor (Ava A, Ava B)) st = true);
  assert (eval_bexp (Bor (Bnot (Ava A), Ava B)) st = false);

  print_endline "[OK] Tests unitaires mémoire et eval_bexp réussis !"
;;

(* ========================================================================== *)
(* 2. Tests d'intégration : analyse syntaxique + exécution WHILEb             *)
(* ========================================================================== *)

let () =
  (* Programme vide *)
  assert (run "" = []);

  (* Priorité des opérateurs : '!' > '.' > '+' et parenthèses *)
  let s_prio = run "a:=1+0.0;b:=(1+0).0;c:=!0.0;d:=!(0.0)" in
  assert (get A s_prio = true);   (* 1 + (0 . 0) = 1 *)
  assert (get B s_prio = false);  (* (1 + 0) . 0 = 0 *)
  assert (get C s_prio = false);  (* (!0) . 0 = 0 *)
  assert (get D s_prio = true);   (* !(0 . 0) = 1 *)

  (* Négations successives et lois de De Morgan *)
  let s_neg = run "a:=!!1;b:=!(1+0);c:=!1.!0;d:=!(1.0)" in
  assert (get A s_neg = true);
  assert (get B s_neg = false);
  assert (get C s_neg = false);
  assert (get D s_neg = true);

  (* Conditionnelles avec constantes et expressions composées *)
  let s_if1 = run "a:=1;b:=0;i(!(a.b)){c:=1}{c:=0}" in
  assert (get C s_if1 = true);

  let s_if2 = run "a:=1;b:=1;i(!a+!b){c:=1}{c:=0}" in
  assert (get C s_if2 = false);

  let s_if3 = run "i(1){a:=1}{a:=0};i(0){b:=1}{b:=0}" in
  assert (get A s_if3 = true && get B s_if3 = false);

  (* Boucle while qui ne s'exécute jamais *)
  let s_w0 = run "w(0){a:=1}" in
  assert (get A s_w0 = false);

  (* Boucle while avec négation (1 itération) *)
  let s_w1 = run "w(!a){a:=1;b:=1}" in
  assert (get A s_w1 = true && get B s_w1 = true);

  (* Compteur binaire sur 2 bits (a, b) : exactement 3 itérations (00 -> 01 -> 10 -> 11) *)
  (* c bascule à chaque tour, donc vaut true après 3 tours *)
  let s_cnt = run "a:=0;b:=0;c:=0;w(!(a.b)){c:=!c;i(b){a:=1;b:=0}{b:=1}}" in
  assert (get A s_cnt = true);
  assert (get B s_cnt = true);
  assert (get C s_cnt = true);

  (* Rétrocompatibilité avec le programme complet WHILEb-- du sujet *)
  let s_sujet = run "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}" in
  assert (get A s_sujet = false);
  assert (get B s_sujet = false);
  assert (get C s_sujet = false);
  assert (get D s_sujet = false);

  assert (run "" = []);
  assert (run "a:=1" = [(A, true)]);
  assert (run "a:=1;b:=a" = [(A, true); (B, true)]);

  (* Tests avec un état initial non vide *)
  assert (exec_str "b:=a" [(A, true)] = [(A, true); (B, true)]);
  assert (exec_str "a:=0" [(A, true)] = [(A, false)]);
  assert (exec_str "" [(A, true)] = [(A, true)]);
  assert (run " a := 1;\n b := a " = [(A, true); (B, true)]);;

  print_endline "[OK] Tous les tests de l'interpréteur WHILEb ont réussi !"
;;
