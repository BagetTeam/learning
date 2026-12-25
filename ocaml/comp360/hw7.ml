(* SECTION 1 *)

(*  Question 1.1 *)
let rec repeat (x : 'a) : 'a stream = 
  {
    head = x;
    tail = Susp (fun () -> repeat x)
  }

let test_repeat = take 5 (repeat 2)
    
    
(* Question 1.2 *)
let rec filter (f : 'a -> bool) (s : 'a stream) : 'a stream =
  if not (f s.head) then filter f (force s.tail) else
    {
      head = s.head;
      tail = Susp (fun () -> filter f (force (s.tail)))
    }
    
    
let test_stream = iterate (fun x -> x + 1) 1
let test_no_filter = take 5 test_stream
let test_filter = take 5 (filter (fun x -> x mod 2 = 0) test_stream)
    
    
(* Question 1.3 *)
let rec lucas1 =
  {
    (* You should fix these *)
    head = 2;
    tail = Susp (fun () -> lucas2);
  }

and lucas2 =
  {
    (* You should fix these *)
    head = 1;
    tail = Susp (fun () -> zip_with (fun x y -> x + y) lucas1 lucas2);
  }

let test_lucas = take 7 lucas1  

(* Question 1.4 *)
let unfold (f : 'a -> 'b * 'a) (seed : 'a) : 'b stream =
  map fst 
    (iterate (fun (b, a) -> f a) (f seed))

    

(* Question 1.5 *)
let unfold_lucas : int stream = 
  unfold (fun (a, b) -> (a, (b, a + b))) (2, 1)

(* SECTION 2 *)

(* Question 2.1 *)
let rec scale (s1 : int stream) (n : int) : int stream = 
  map (fun x -> x * n) s1

(* Question 2.2 *)
let rec s : int stream = 
  (*2 3 5 6 8 9 10 12 (14) 15 16 18 20 (21)  *) 
  {
    head = 1;
    tail = Susp (fun () -> merge (merge (scale s 2) (scale s 3)) (scale s 5)) 
  }
    
let test_s = take 12 s 
  
  
  
  
