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

(* Fonctions utilitaires pour les tests *)
let test_analist p s = p (list_of_string s)
let test_ranalist p s = p (list_of_string s)

(* Vérifie qu'une chaîne est rejetée (exception Echec ou reste non vide) *)
let est_invalide_analist s =
  try p_S (list_of_string s) <> []
  with Echec -> true

let est_invalide_ranalist s =
  try
    let (_, reste) = pr_S (list_of_string s) in
    reste <> []
  with Echec -> true

(* 1. Tests de l'analyseur syntaxique pur (analist) pour WHILEb *)

let () =
  (* Expressions booléennes simples et composées (p_E) *)
  assert (test_analist p_E "a" = []);
  assert (test_analist p_E "0" = []);
  assert (test_analist p_E "!a" = []);
  assert (test_analist p_E "!!b" = []);
  assert (test_analist p_E "a+b" = []);
  assert (test_analist p_E "a.b" = []);
  assert (test_analist p_E "a+b.!c" = []);
  assert (test_analist p_E "!(a+b).c" = []);
  assert (test_analist p_E "((a+0).!(b+1))" = []);

  (* Instructions avec expressions booléennes (p_S) *)
  assert (test_analist p_S "" = []);
  assert (test_analist p_S "a:=!b+c.1" = []);
  assert (test_analist p_S "i(1){a:=0}{a:=1}" = []);
  assert (test_analist p_S "i(a.!b){c:=1}{c:=0}" = []);
  assert (test_analist p_S "w(!0){}" = []);
  assert (test_analist p_S "w(!(a+b).c){a:=!a;b:=b+c}" = []);

  (* Rétrocompatibilité avec le programme WHILEb-- du sujet *)
  assert (test_analist p_S "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}" = []);

  (* Tests de rejet pour programmes et expressions mal formés *)
  assert (est_invalide_analist "e:=1");            (* variable inconnue *)
  assert (est_invalide_analist "a:=2");            (* constante invalide *)
  assert (est_invalide_analist "a:=()");           (* parenthèses vides *)
  assert (est_invalide_analist "a:=!");            (* négation sans opérande *)
  assert (est_invalide_analist "a:=b+");           (* opérateur '+' incomplet *)
  assert (est_invalide_analist "a:=.b");           (* opérateur '.' sans opérande gauche *)
  assert (est_invalide_analist "a:=b++c");         (* double opérateur binaire *)
  assert (est_invalide_analist "a:=(b+c");         (* parenthèse fermante manquante *)
  assert (est_invalide_analist "i(a+b){c:=1}");    (* branche else manquante *)
  assert (est_invalide_analist "w(){a:=0}");       (* condition vide *)
  assert (est_invalide_analist "a:=1 b:=0");       (* point-virgule manquant *)

  print_endline "[OK] Tous les tests analist (WHILEb) ont réussi !"
;;

(* 2. Tests de la construction de l'AST (ranalist) pour WHILEb                *)

let () =
  (* Atomes et négations successives *)
  assert (test_ranalist pr_E "a" = (Ava A, []));
  assert (test_ranalist pr_E "0" = (Aco false, []));
  assert (test_ranalist pr_E "1" = (Aco true, []));
  assert (test_ranalist pr_E "!a" = (Bnot (Ava A), []));
  assert (test_ranalist pr_E "!!a" = (Bnot (Bnot (Ava A)), []));

  (* Priorité des opérateurs : '!' > '.' > '+' *)
  assert (
    test_ranalist pr_E "a+b.c"
    = (Bor (Ava A, Band (Ava B, Ava C)), [])
  );
  assert (
    test_ranalist pr_E "a.b+c"
    = (Bor (Band (Ava A, Ava B), Ava C), [])
  );
  assert (
    test_ranalist pr_E "!a.b"
    = (Band (Bnot (Ava A), Ava B), [])
  );
  assert (
    test_ranalist pr_E "!a+b"
    = (Bor (Bnot (Ava A), Ava B), [])
  );
  assert (
    test_ranalist pr_E "a+b.!c"
    = (Bor (Ava A, Band (Ava B, Bnot (Ava C))), [])
  );

  (* Modification de la priorité par les parenthèses *)
  assert (
    test_ranalist pr_E "(a+b).c"
    = (Band (Bor (Ava A, Ava B), Ava C), [])
  );
  assert (
    test_ranalist pr_E "!(a+b)"
    = (Bnot (Bor (Ava A, Ava B)), [])
  );
  assert (
    test_ranalist pr_E "!(a.b)+!c"
    = (Bor (Bnot (Band (Ava A, Ava B)), Bnot (Ava C)), [])
  );

  (* Associativité à gauche pour '+' et '.' *)
  assert (
    test_ranalist pr_E "a+b+c"
    = (Bor (Bor (Ava A, Ava B), Ava C), [])
  );
  assert (
    test_ranalist pr_E "a.b.c"
    = (Band (Band (Ava A, Ava B), Ava C), [])
  );
  assert (
    test_ranalist pr_E "a+b.c.d+1"
    = (Bor (Bor (Ava A, Band (Band (Ava B, Ava C), Ava D)), Aco true), [])
  );

  (* Instructions complètes avec expressions booléennes *)
  assert (
    test_ranalist pr_S "a:=!b+c.1"
    = (Assign (A, Bor (Bnot (Ava B), Band (Ava C, Aco true))), [])
  );
  assert (
    test_ranalist pr_S "i(a.!b){c:=1}{c:=0}"
    = (If (Band (Ava A, Bnot (Ava B)), Assign (C, Aco true), Assign (C, Aco false)), [])
  );
  assert (
    test_ranalist pr_S "w(!(a+b)){a:=1}"
    = (While (Bnot (Bor (Ava A, Ava B)), Assign (A, Aco true)), [])
  );

  (* Rétrocompatibilité avec le programme complet du sujet *)
  assert (
    test_ranalist pr_S "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}"
    = (
      Seq (
        Seq (
          Seq (Assign (A, Aco true), Assign (B, Aco true)),
          Assign (C, Aco true)
        ),
        While (
          Ava A,
          If (
            Ava C,
            Seq (Assign (C, Aco false), Assign (A, Ava B)),
            Seq (Assign (B, Aco false), Assign (C, Ava A))
          )
        )
      ),
      []
    )
  );

  (* Tests de rejet sur ranalist *)
  assert (est_invalide_ranalist "a:=()");
  assert (est_invalide_ranalist "a:=b+");
  assert (est_invalide_ranalist "a:=(b+c");
  assert (est_invalide_ranalist "i(a+b){c:=1}");
  assert (est_invalide_ranalist "w(){a:=0}");

  print_endline "[OK] Tous les tests ranalist (AST WHILEb) ont réussi !"
;;

(* 3. Tests de gestion des blancs, indentations et retours à la ligne (2.1.4) *)

let () =
  (* Programme composé uniquement de blancs *)
  assert (test_analist p_S "   \t\n  \r\n " = []);
  assert (test_ranalist pr_S "   \t\n  " = (Skip, []));

  (* Programme indenté sur plusieurs lignes (exemple du sujet) *)
  let prog_indente = "
    a := 1 ;
    b := 1 ;
    c := 1 ;
    w ( a ) {
      i ( c ) {
        c := 0 ;
        a := b
      } {
        b := 0 ;
        c := a
      }
    }
  " in
  let prog_compact = "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}" in
  assert (test_analist p_S prog_indente = []);
  assert (test_ranalist pr_S prog_indente = test_ranalist pr_S prog_compact);

  (* Espaces autour des opérateurs booléens et parenthèses *)
  assert (
    test_ranalist pr_E "  ! ( a + b ) . c  "
    = test_ranalist pr_E "!(a+b).c"
  );

  (* Rejet d'un espace à l'intérieur du symbole composé ':=' *)
  assert (est_invalide_analist "a : = 1");
  assert (est_invalide_ranalist "a : = 1");
  assert (est_invalide_analist "a:\n=1");

  print_endline "[OK] Tous les tests de blancs et indentations (2.1.4) ont réussi !"
;;

  (* Tests des séparateurs *)
let () =
  let invalides = [
    "a:=1;";
    ";a:=1";
    "a:=1;;b:=0";
    ";";
    "w(a){b:=1;}";
    "i(a){;}{}"
  ] in
  List.iter (fun s ->
    assert (est_invalide_analist s);
    assert (est_invalide_ranalist s)
  ) invalides;

  print_endline "[OK] Tests des séparateurs réussis !"
;;
