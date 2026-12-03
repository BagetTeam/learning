(* Question 1: Manhattan Distance *)
(* TODO: Write a good set of tests for distance. *)
let test2 f tests =
  List.for_all (fun ((arg1, arg2), expected) ->
      f arg1 arg2 = expected
    ) tests
               
let test1 f tests = 
  List.for_all (fun (arg, expected) -> 
      f arg = expected
    ) tests
               
let distance_tests = [
  (
    ((0, 0), (0, 0)), 
    0
  );
  (
    ((-1,4),(3,2)),
    (6)
  );
  (
    ((3,2),(-1,4)),
    (6)
  );
  (
    ((-1, -2), (-3, -4)),
    4
  );
]
;;

(* TODO: Correct this implementation so that it compiles and returns
         the correct answers.
*)
let distance (x1, y1) (x2, y2) = 
  abs (x1 - x2) + abs (y1 - y2)
;;

(* Question 2: Binomial *)
(* TODO: Write your own tests for the binomial function.
         See the provided test for how to write test cases.
         Remember that we assume that  n >= k >= 0; you should not write test cases where this assumption is violated.
*)
let binomial_tests = [
  (* Your test cases go here. Correct this incorrect test case for the function. *)
  ((0, 0), 1);
  ((1, 0), 1);
  ((4, 2), 6);
  ((11, 10), 11);
]

(* TODO: Correct this implementation so that it compiles and returns
         the correct answers.
*)
let binomial n k =
  if n < k then 0 else
    let rec fac cur n = 
      if n < 1 then cur
      else fac (cur * n) (n-1)
    in
  
    fac 1 n / (fac 1 k * fac 1 (n-k))

let bin = binomial 25 11
(* Question 3: Lucas Numbers *)

(*2, 1, 3, 4, 7, 11, 18*)
(* TODO: Write a good set of tests for lucas_tests. *)
let lucas_tests = [
  (5, 11);
  (0, 2);
  (1, 1);
  (2, 3);
]

(* TODO: Implement a tail-recursive helper lucas_helper. *)
let rec lucas_helper n prev cur =
  if n = 0 then cur else lucas_helper (n-1) (cur) (prev + cur)


(* TODO: Implement lucas by calling lucas_helper. *)
let lucas n = 
  match n with
  | 0 -> 2
  | 1 -> 1
  | _ -> lucas_helper (n-1) 2 1 
           
           
           
