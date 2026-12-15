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
#use "interp.ml";;

(* Exécute un programme sous forme de chaîne depuis une mémoire vide *)
let run (code : string) : state =
  exec_str code []

let () =
  (* 1. Programme vide et affectations simples *)
  assert (run "" = []);
  let s1 = run "a:=1;b:=a;a:=0" in
  assert (get A s1 = false);
  assert (get B s1 = true);

  (* 2. Branchements conditionnels (iftrue et iffalse) *)
  let s2 = run "a:=1;i(a){b:=1}{c:=1}" in
  assert (get B s2 = true && get C s2 = false);

  let s3 = run "a:=0;i(a){b:=1}{c:=1}" in
  assert (get B s3 = false && get C s3 = true);

  (* 3. Boucle while à plusieurs itérations (détecte un while qui ne boucle pas) *)
  let s4 = run "a:=1;b:=1;c:=0;w(a){i(b){b:=0}{a:=0;c:=1}}" in
  assert (get A s4 = false);
  assert (get B s4 = false);
  assert (get C s4 = true);

  (* 4. Programme complet du sujet (3 itérations de la boucle) *)
  let s5 = run "a:=1;b:=1;c:=1;w(a){i(c){c:=0;a:=b}{b:=0;c:=a}}" in
  assert (get A s5 = false);
  assert (get B s5 = false);
  assert (get C s5 = false);
  assert (get D s5 = false);

  assert (run "" = []);
  assert (run "a:=1" = [(A, true)]);
  assert (run "a:=1;b:=a" = [(A, true); (B, true)]);

  (* Tests avec un état initial non vide *)
  assert (exec_str "b:=a" [(A, true)] = [(A, true); (B, true)]);
  assert (exec_str "a:=0" [(A, true)] = [(A, false)]);
  assert (exec_str "" [(A, true)] = [(A, true)]);
  assert (run " a := 1;\n b := a " = [(A, true); (B, true)]);
  
  print_endline "[OK] Tous les tests de l'interpréteur ont réussi !"
;;
