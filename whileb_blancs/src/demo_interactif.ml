(* Ajout des chemins de recherche *)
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
#use "sos.ml";;

(* Programme d'exemple indenté issu du sujet (combine 2.1.4, 3.4 et 3.5) *)
let programme_exemple = "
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
"

let () =
  print_endline "=== Mode interactif SOS pour WHILEb ===";
  print_endline "Appuyez sur Entrée pour lancer l'exemple du sujet, ou saisissez un programme WHILEb :";
  print_string "> ";
  flush stdout;
  let saisie = String.trim (read_line ()) in
  let code = if saisie = "" then programme_exemple else saisie in
  try
    let (ast, reste) = pr_S (list_of_string code) in
    if reste <> [] then
      print_endline "Erreur syntaxique : caractères inattendus en fin de programme."
    else
      ignore (executer_interactif ast)
  with Echec ->
    print_endline "Erreur syntaxique : programme WHILEb invalide."
;;