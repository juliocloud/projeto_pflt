(* Ajout des chemins de recherche (depuis la racine, le sous-projet ou tests/) *)
#directory "lib";;
#directory "../lib";;
#directory "../../lib";;
#directory "whileb--/src";;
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

(* ========================================================================== *)
(* 1. Tests de l'analyseur syntaxique pur (analist)                           *)
(* ========================================================================== *)

let () =
  (* Tests unitaires des non-terminaux de base (V, B, T) *)
  assert (test_analist p_V "a" = []);
  assert (test_analist p_V "d" = []);
  assert (test_analist p_B "0" = []);
  assert (test_analist p_B "1" = []);
  assert (test_analist p_T "c" = []);
  assert (test_analist p_T "1" = []);

  (* Tests unitaires des instructions isolées (A, I, W) *)
  assert (test_analist p_A "a:=1" = []);
  assert (test_analist p_A "b:=c" = []);
  assert (test_analist p_I "i(a){b:=1}{b:=0}" = []);
  assert (test_analist p_I "i(a){}{}" = []);
  assert (test_analist p_W "w(a){a:=0}" = []);
  assert (test_analist p_W "w(b){}" = []);

  (* Tests de programmes complets (S) *)
  assert (test_analist p_S "" = []);
  assert (test_analist p_S "a:=1" = []);
  assert (test_analist p_S "a:=0;b:=0;i(a){b:=1}{b:=0}" = []);
  assert (test_analist p_S "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}" = []);

  (* Tests de rejet pour programmes mal formés *)
  assert (est_invalide_analist "e:=1");             (* variable inconnue *)
  assert (est_invalide_analist "a:=2");             (* constante invalide *)
  assert (est_invalide_analist "a=1");              (* opérateur := incomplet *)
  assert (est_invalide_analist "i(1){a:=0}{a:=1}"); (* constante au lieu de variable dans if *)
  assert (est_invalide_analist "w(0){a:=1}");       (* constante au lieu de variable dans while *)
  assert (est_invalide_analist "i(a){b:=1}");       (* branche else manquante *)
  assert (est_invalide_analist "w(a){b:=1");        (* accolade fermante manquante *)
  assert (est_invalide_analist "a:=1 b:=0");        (* point-virgule manquant *)

  (* Tests des separateurs *)
  assert (est_invalide_analist "a:=1;");
  assert (est_invalide_analist ";a:=1");
  assert (est_invalide_analist "a:=1;;b:=0");
  assert (est_invalide_analist ";");
  assert (est_invalide_analist "w(a){b:=1;}");
  assert (est_invalide_analist "i(a){;}{}");
  assert (test_analist p_S "" = []);

  print_endline "[OK] Tous les tests analist ont réussi !"
;;

(* ========================================================================== *)
(* 2. Tests de la construction de l'AST (ranalist)                            *)
(* ========================================================================== *)

let () =
  (* Tests unitaires des feuilles (pr_V, pr_B, pr_T) *)
  assert (test_ranalist pr_V "a" = (A, []));
  assert (test_ranalist pr_V "d" = (D, []));
  assert (test_ranalist pr_B "0" = (Aco false, []));
  assert (test_ranalist pr_B "1" = (Aco true, []));
  assert (test_ranalist pr_T "b" = (Ava B, []));
  assert (test_ranalist pr_T "1" = (Aco true, []));

  (* Tests d'instructions élémentaires *)
  assert (test_ranalist pr_S "" = (Skip, []));
  assert (test_ranalist pr_S "a:=1" = (Assign (A, Aco true), []));
  assert (test_ranalist pr_S "b:=a" = (Assign (B, Ava A), []));

  (* Vérification de l'associativité à gauche pour la séquence (Seq) *)
  assert (
    test_ranalist pr_S "a:=1;b:=0;c:=a"
    = (Seq (Seq (Assign (A, Aco true), Assign (B, Aco false)), Assign (C, Ava A)), [])
  );

  (* Test d'une conditionnelle avec branche else vide (Skip) *)
  assert (
    test_ranalist pr_S "i(a){c:=b}{}"
    = (If (A, Assign (C, Ava B), Skip), [])
  );

  (* Test d'une boucle while simple *)
  assert (
    test_ranalist pr_S "w(d){d:=0}"
    = (While (D, Assign (D, Aco false)), [])
  );

  (* Test du programme intermédiaire *)
  assert (
    test_ranalist pr_S "a:=0;b:=0;i(a){b:=1}{b:=0}"
    = (
      Seq (
        Seq (Assign (A, Aco false), Assign (B, Aco false)),
        If (A, Assign (B, Aco true), Assign (B, Aco false))
      ),
      []
    )
  );

  (* Test du programme complet issu du sujet *)
  assert (
    test_ranalist pr_S "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}"
    = (
      Seq (
        Seq (
          Seq (Assign (A, Aco true), Assign (B, Aco true)),
          Assign (C, Aco true)
        ),
        While (
          A,
          If (
            C,
            Seq (Assign (C, Aco false), Assign (A, Ava B)),
            Seq (Assign (B, Aco false), Assign (C, Ava A))
          )
        )
      ),
      []
    )
  );

  (* Tests de rejet sur ranalist *)
  assert (est_invalide_ranalist "e:=1");
  assert (est_invalide_ranalist "a:=2");
  assert (est_invalide_ranalist "i(1){a:=0}{a:=1}");
  assert (est_invalide_ranalist "w(a){b:=1");

  (* Tests des separateurs *)
  assert (est_invalide_ranalist "a:=1;");
  assert (est_invalide_ranalist ";a:=1");
  assert (est_invalide_ranalist "a:=1;;b:=0");
  assert (est_invalide_ranalist ";");
  assert (est_invalide_ranalist "w(a){b:=1;}");
  assert (est_invalide_ranalist "i(a){;}{}");
  assert (test_ranalist pr_S "" = (Skip, []));

  (* 2.1.4 Tests - Gestion des blancs *)
  assert (parse " a := 1 " = parse "a:=1");
  assert (parse "a := 1;\n\tb := a" = parse "a:=1;b:=a");
  assert (parse "w (a) {\n a := 0\n}" = parse "w(a){a:=0}");
  assert (parse "i (a) { } { }" = parse "i(a){}{}");
  assert (parse " \n\t " = Skip);

  print_endline "[OK] Tous les tests ranalist (AST) ont réussi !";;
