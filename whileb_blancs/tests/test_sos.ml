(* Ajout des chemins de recherche (depuis la racine, whileb_blancs/ ou tests/) *)
#directory "lib";;
#directory "../lib";;
#directory "../../lib";;
#directory "whileb_blancs/src";;
#directory "src";;
#directory "../src";;

(* Chargement des dépendances *)
#use "anacomb.ml";;
#use "ast.ml";;
#use "parser.ml";;
#use "interp.ml";;
#use "sos.ml";;

(* Parse une chaîne WHILEb en AST *)
let parse (code : string) : winstr =
  let (ast, reste) = pr_S (list_of_string code) in
  assert (reste = []);
  ast

(* Compare un état SOS (abstrait) et un état SN (liste) sur toutes les variables *)
let meme_etat (s_sos : State.t) (s_sn : state) : bool =
  State.get A s_sos = get A s_sn
  && State.get B s_sos = get B s_sn
  && State.get C s_sos = get C s_sn
  && State.get D s_sos = get D s_sn

(* 1. Tests du module State (3.4.1)                                           *)

let () =
  let s0 = State.init in
  assert (State.get A s0 = false);
  assert (State.get B s0 = false);
  assert (State.get C s0 = false);
  assert (State.get D s0 = false);

  let s1 = State.update A true s0 in
  let s2 = State.affecter B (Bor (Ava A, Aco false)) s1 in
  (* Vérifie l'immuabilité : s0 et s1 ne doivent pas être modifiés *)
  assert (State.get A s0 = false);
  assert (State.get B s1 = false);
  assert (State.get A s2 = true);
  assert (State.get B s2 = true);

  print_endline "[OK] Tests du module State (3.4.1) réussis !"
;;

(* 2. Tests unitaires de faire_un_pas (3.4.2)                                 *)

let () =
  let s0 = State.init in

  (* Skip mène directement à Final *)
  (match faire_un_pas Skip s0 with
   | Final s -> assert (State.get A s = false)
   | Inter _ -> assert false);

  (* Affectation : 1 pas et termine *)
  (match faire_un_pas (Assign (A, Aco true)) s0 with
   | Final s -> assert (State.get A s = true)
   | Inter _ -> assert false);

  (* Séquence dont la première instruction termine en 1 pas : a:=1; b:=0 *)
  let seq_simple = Seq (Assign (A, Aco true), Assign (B, Aco false)) in
  (match faire_un_pas seq_simple s0 with
   | Inter (p_reste, s1) ->
     assert (p_reste = Assign (B, Aco false));
     assert (State.get A s1 = true)
   | Final _ -> assert false);

  (* Séquence imbriquée : (a:=1; c:=1); b:=0 *)
  let seq_imbriquee =
    Seq (Seq (Assign (A, Aco true), Assign (C, Aco true)), Assign (B, Aco false))
  in
  (match faire_un_pas seq_imbriquee s0 with
   | Inter (p_reste, s1) ->
     assert (p_reste = Seq (Assign (C, Aco true), Assign (B, Aco false)));
     assert (State.get A s1 = true);
     assert (State.get C s1 = false)
   | Final _ -> assert false);

  (* Conditionnelle : choisit la branche sans encore l'exécuter *)
  let cond_p = If (Aco true, Assign (A, Aco true), Assign (B, Aco true)) in
  (match faire_un_pas cond_p s0 with
   | Inter (p_reste, s1) ->
     assert (p_reste = Assign (A, Aco true));
     assert (State.get A s1 = false)
   | Final _ -> assert false);

  (* Boucle while fausse : dépliage en If *)
  let corps = Assign (A, Aco true) in
  let boucle = While (Aco false, corps) in
  (match faire_un_pas boucle s0 with
  | Inter (p_reste, s1) ->
      assert (p_reste = If (Aco false, Seq (corps, boucle), Skip));
      assert (State.get A s1 = false)
  | Final _ -> assert false);

  (* Boucle while vraie : dépliage en If *)
  let corps = Assign (A, Aco true) in
  let boucle = While (Bnot (Ava A), corps) in
  (match faire_un_pas boucle s0 with
  | Inter (p_reste, s1) ->
      assert (p_reste = If (Bnot (Ava A), Seq (corps, boucle), Skip));
      assert (State.get A s1 = false)
  | Final _ -> assert false);

  print_endline "[OK] Tests unitaires de faire_un_pas (3.4.2) réussis !"
;;

(* 3. Tests d'exécution complète et équivalence SOS / SN (3.4.3 & 3.5 *)

let () =
  (* Vérification du nombre exact de pas sur des cas simples *)
  let (_, pas_skip) = executer_compteur (parse "") in
  assert (pas_skip = 1);

  let (s_seq, pas_seq) = executer_compteur (parse "a := 1 ; b := a") in
  assert (pas_seq = 2);
  assert (State.get A s_seq = true && State.get B s_seq = true);

  (* w(!a){a:=1} : 6 transitions SOS *)
  let (s_w, pas_w) = executer_compteur (parse "w(!a){ a := 1 }") in
  assert (pas_w = 6);
  assert (State.get A s_w = true);

  (* Vérification d'équivalence entre l'interpréteur SOS et l'interpréteur SN *)
  let programmes = [
    "";
    "a := 1 + 0.0 ; b := (1 + 0).0 ; c := !0.0 ; d := !(0.0)";
    "a := 1 ; b := 0 ; i(!(a.b)){ c := 1 }{ c := 0 }";
    "a := 0 ; b := 0 ; c := 0 ; w(!(a.b)){ c := !c ; i(b){ a := 1 ; b := 0 }{ b := 1 } }";
    "
      a := 1 ;
      b := 1 ;
      c := 1 ;
      w (a) {
        i (c) {
          c := 0 ;
          a := b
        } {
          b := 0 ;
          c := a
        }
      }
    ";
  ] in
  List.iter (fun code ->
    let ast = parse code in
    let etat_sn = exec_ast ast [] in
    let etat_sos = executer ast in
    assert (meme_etat etat_sos etat_sn)
  ) programmes;

  (* Affichage de la trace compteur sur le programme complet du sujet *)
  let ast_sujet = parse "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}" in
  let _ = executer_et_afficher ast_sujet in

  print_endline "[OK] Tous les tests SOS et compteur de pas (3.4 & 3.5) ont réussi !"
;;