(* Question 1 *)

(* TODO: Write a good set of tests for {!q1a_nat_of_int}. *)
let q1a_nat_of_int_tests : (int * nat) list = [
  (0, Z);
  (1, S Z);
  (4, S (S (S (S Z))));
]

(* TODO:  Implement {!q1a_nat_of_int} using a tail-recursive helper. *)
let rec q1a_nat_of_int (n : int) : nat = 
  let rec loop (m: int) (num: nat) = 
    if m >= n then num else
      loop (m+1) (S num) 
  in
  loop 0 Z

(* TODO: Write a good set of tests for {!q1b_int_of_nat}. *)
let q1b_int_of_nat_tests : (nat * int) list = [
  (Z, 0);
  (S Z, 1);
  (S (S (S (S Z))), 4);
]

(* TODO:  Implement {!q1b_int_of_nat} using a tail-recursive helper. *)
let rec q1b_int_of_nat (n : nat) : int = 
  let rec loop (n: nat) (m: int) =
    match n with 
    | Z -> m
    | S (a) -> loop a (m + 1) 
  in
  loop n 0

(* TODO: Write a good set of tests for {!q1c_add}. *)
let q1c_add_tests : ((nat * nat) * nat) list = [
  ((Z, Z), Z);
  ((Z, S Z), S Z);
  ((S Z, Z), S Z);
  ((S (S Z), S (S (S Z))), S (S (S (S (S Z)))));
]

(* TODO: Implement {!q1c_add}. *)
let rec q1c_add (n : nat) (m : nat) : nat = 
  match n with 
  | Z -> m
  | S (a) -> q1c_add a (S m)
               


(* Question 2 *)

(* TODO: Implement {!q2a_neg}. *)
let q2a_neg (e : exp) : exp =  
  Times (Const (-1.0), e)

(* TODO: Implement {!q2b_minus}. *)
let q2b_minus (e1 : exp) (e2 : exp) : exp = 
  Plus (e1, q2a_neg e2)

(* TODO: Implement {!q2c_pow}. *)
let q2c_pow (e1 : exp) (p : nat) : exp = 
  let rec multiply_itself (p: nat) =
    match p with 
    | Z -> (Const 1.0)
    | S a -> Times (e1, multiply_itself a)
  in
  multiply_itself p

(* Question 3 *)

(* TODO: Write a good set of tests for {!eval}. *)
let eval_tests : ((exp * float) * float) list = [
  ((Const (-5.0), 100.0), -5.0);
  ((Var, -5.0), -5.0);
  ((Plus (Const (-5.0), Const 6.0), 0.0), 1.0);
  ((Times (Const (-1.0), Var), 5.0), -5.0);
  ((Div (Const (-5.0), Const 2.0), 0.0), -2.5); 

  ((Plus (
       Plus (
         Times (
           Const 2.0,
           Var
         ),
         Times (Const (-1.0), Div (Var, Const 3.0))
       ),
       Const 10.0
     ), 3.0), 15.0);
]

(* TODO: Implement {!eval}. *)
let rec eval (e : exp) (a : float) : float = 
  let rec calc (e: exp): float = 
    match e with 
    | Const c -> c
    | Var -> a
    | Plus (e1, e2) -> calc e1 +. calc e2
    | Times (e1, e2) -> calc e1 *. calc e2
    | Div (e1, e2) -> calc e1 /. calc e2
  in
  calc e

(* Question 4 *)

(* TODO: Write a good set of tests for {!diff_tests}. *)
let diff_tests : (exp * exp) list = [
  (Const (-3.0), Const 0.0);
  (Var, Const 1.0);

  (Plus (Const 5.0, Var),
   Plus (Const 0.0, Const 1.0));
  
  (Times (Const 0.0, Var),
   Plus (
     Times (Const 0.0, Var),
     Times (Const 0.0, Const 1.0)
   ));
  
  (Div (Const 5.0, Var),
   Div (
     Plus (
       Times (Const 0.0, Var),
       Times (Const (-1.0), Times (Const 1.0, Const 5.0))
     ),
     Times (Var, Var)
   ));
]

(* TODO: Implement {!diff}. *)
let rec diff (e : exp) : exp = 
  match e with 
  | Const c -> Const 0.0
  | Var -> Const 1.0
  | Plus (e1, e2) -> Plus (diff e1, diff e2)
  | Times (e1, e2) -> Plus (Times(diff e1, e2), Times(diff e2, e1))
  | Div (e1, e2) -> Div(
      (q2b_minus (Times(diff e1, e2)) (Times(diff e2, e1))), 
      (Times (e2, e2))
    )
                                                        
                                                        
