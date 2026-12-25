(* Question 1 *)
(*----------------------------------------*)

(* TODO: Implement the function. *)
let find_sat_assignment_exc (formula : formula) : truth_assignment =
  let vars = collect_variables formula in
  let rec brute_force l t = 
    match l with 
    | [] -> if eval t formula then t else raise Unsatisfiable_formula
    | x::xs -> (
        try 
          brute_force xs (t |> Variable_map.add x true)
        with
        | Unsatisfiable_formula -> brute_force xs (t |> Variable_map.add x false)
      )
  in
  brute_force vars Variable_map.empty
    

(* Question 2 *)
(*----------------------------------------*)

(* TODO: Implement the function. *)
let rec find_sat_assignment_cps (formula : formula)
    (return : truth_assignment -> 'r) (fail : unit -> 'r) : 'r =
  let vars = collect_variables formula in
  let rec brute_force l t f = 
    match l with 
    | [] -> if eval t formula then return t else f ()
    | x::xs -> (
        brute_force xs (t |> Variable_map.add x true)
        (fun () -> brute_force xs (t |> Variable_map.add x false) f)
      )
  in
  brute_force vars Variable_map.empty fail
  

let satisfying_assignment_of formula =
  find_sat_assignment_cps formula (fun x -> Some x) (fun () -> None)
let is_satisfiable formula =
  find_sat_assignment_cps formula (fun _ -> true) (fun _ -> false)
    
    




let parser f is_exc =
  if is_exc then find_sat_assignment_exc f 
  else 
    find_sat_assignment_cps f (fun x -> x) (fun () -> raise Unsatisfiable_formula)
    
(* Test that a formula is successfully solved and evaluates to true *)
let check_sat (s : string) (is_exc : bool) =
  let f = parse_formula s in 
  let asgn = parser f is_exc in
  let result = eval asgn f in
  Printf.printf "Test SAT \"%s\": %b\n" s result;
  assert result;
  (* check if truth assignment is sharp (has all vars) *)
  let vars = collect_variables f in
  List.iter (fun v -> ignore (Variable_map.find v asgn)) vars

(* Test that an unsatisfiable formula correctly raises Unsatisfiable_formula *)
let check_unsat (s : string) (is_exc : bool) =
  let f = parse_formula s in
  try
    let _ = parser f is_exc in
    Printf.printf "Test UNSAT \"%s\": FAILED (did not raise exception)\n" s;
    assert false
  with Unsatisfiable_formula ->
    Printf.printf "Test UNSAT \"%s\": PASSED (correctly raised exception)\n" s
      
      

let run_all_tests_exc () =
  (* --- Satisfiable Cases --- *)
  check_sat "x" true;
  check_sat "~x" true;
  check_sat "x & ~y" true;
  check_sat "x | y" true; 
  check_sat "(x | y)" true;
  check_sat "(x | y) & (~x | z)" true;
  check_sat "x & y & z" true;

  (* --- Unsatisfiable Cases (Should raise Unsatisfiable_formula) --- *)
  check_unsat "x & ~x" true;
  check_unsat "(x & y) & (~x | ~y)" true;
  check_unsat "(x | y) & ~x & ~y" true;

  print_endline "All tests passed successfully!"
;;
run_all_tests_exc ();;


let run_all_tests_cps () =
  (* --- Satisfiable Cases --- *)
  check_sat "x" false;
  check_sat "~x" false;
  check_sat "x & ~y" false;
  check_sat "x | y" false; 
  check_sat "(x | y)" false;
  check_sat "(x | y) & (~x | z)" false;
  check_sat "x & y & z" false;

  (* --- Unsatisfiable Cases (Should raise Unsatisfiable_formula) --- *)
  check_unsat "x & ~x" false;
  check_unsat "(x & y) & (~x | ~y)" false;
  check_unsat "(x | y) & ~x & ~y" false;

  print_endline "All tests passed successfully!"
;;
run_all_tests_cps ();;

    



