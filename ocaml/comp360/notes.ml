type 'a gen = { next: unit -> 'a } 
exception EndIterator

let rec range b e s : int gen = 
  let x = ref b in
  {
    next=(fun () -> 
      let cur = !x in
      if cur < e then (x:=!x + s; cur)
      else raise EndIterator
    )
  }



type 'a thunk = Susp of (unit -> 'a)
type 'a stream = { hd: 'a; tl: 'a stream thunk}


let rec cycle (l : 'a list) : 'a stream = 
  let rec go it = 
    match it with 
    | [] -> cycle l
    | x::xs -> 
      {
        hd=x; 
        tl= Susp (fun () -> go xs)
      }
  in
  go l





type 'a seq = { hd: 'a; tl: 'a seq thunk}
exception EndIterator
let force (Susp x) = x ()

let lconcat (s: 'a seq seq) : 'a seq =
  let rec loop1 s1 : 'a seq= 
    let rec loop2 s2 : 'a seq = 
      {
      hd= s2.hd;
      tl= Susp (fun () -> 
        try 
          loop2 (force s2.tl)
        with
        | EndIterator -> loop1 (force s1.tl)
      )
    }
    in
    loop2 s1.hd
  in
  loop1 s



(* 
exception Fail
let x3c (x : 'a set) (l : 'a set list ) : 'a set list =
  let rec go l sample =
    match l with
    | [] -> if check_x3c x sample then sample else raise Fail
    | c :: cs ->
    try go cs (c :: sample ) with
    | Fail -> go cs sample
  in
  go l [] 
  *)
type 'a set = 'a list
let check_x3c x sample =
  List.for_all (fun s -> List.length s = 3) sample &&
  List.sort compare (List.concat sample) = List.sort compare x

let x3c_lazy (x : 'a set) (l : 'a set list ) : 'a set list seq = 
  let rec go l sample (fail: unit -> 'a set list seq) : 'a set list seq =
    match l with
    | [] -> if check_x3c x sample then 
      {
        hd=sample;
        tl=Susp (fail)
      }
      else fail ()
    | c :: cs -> go cs (c :: sample) (fun () -> go cs sample fail)    
  in
  go l [] (fun () -> raise EndIterator)






exception Change
type 'a option = Some of 'a | None
let rec change coins amt =
  match coins , amt with
  | _, 0 -> Some []
  | [], _ -> None
  | c::cs , amt ->
    if c > amt then change cs amt else
    match change (c:: cs) (amt - c) with
    | None -> change cs amt
    | Some l -> Some (c :: l)
    

  
  
  
  
exception Fail
let x3c (x : 'a set) (l : 'a set list ) : 'a set list option =
  let rec go l sample succ fail =
  match l with
    | [] -> if check_x3c x sample then succ sample else fail ()
    | c :: cs ->
     go cs (c :: sample ) succ (fun () -> go cs sample succ fail)
  in
  go l [] (fun x -> Some x) (fun () -> None)




type 'a trie = End | Trie of 'a * 'a dictionary
and 'a dictionary = 'a trie list
let rec exact (k : int) (t : 'a trie ) : 'a list option =
  match k, t with
  | 0, End -> Some []
  | 0, _ -> None
  | k, End -> None
  | k, Trie (_, []) -> None
  | k, Trie (c, t:: ts) ->
    match exact (k -1) t with
    | Some w -> Some (c::w)
    | None -> exact k ( Trie (c, ts ))


let rec exact (k : int) (t : 'a trie ) : 'a list option =
  let rec go k t succ fail = 
    match k, t with
    | 0, End -> succ []
    | 0, _ -> fail ()
    | k, End -> fail ()
    | k, Trie (_, []) -> fail ()
    | k, Trie (c, t:: ts) ->
      go (k -1) t (fun w -> succ (c::w)) (fun () -> go k ( Trie (c, ts )) succ fail)
  in
  go k t (fun x -> Some x) (fun () -> None)



  





let rec exact k t succ fail =
  match k, t with
  | 0, End -> succ []
  | 0, Trie (_, _) -> fail ()
  | k, End -> fail ()
  | k, Trie (c, d) ->
    exact_dict (k -1) d (fun w -> succ (c::w)) (fail)
and exact_dict k d succ fail =
  match d with
  | [] -> fail ()
  | t:: ts ->
    exact k t succ (fun () -> exact_dict k ts succ fail)



let rec exact k t succ fail =
    match k, t with
    | 0, End -> succ []
    | 0, Trie (_, _) -> fail ()
    | k, End -> fail ()
    | k, Trie (c, d) ->
      exact_dict (k -1) d (fun w -> succ (c::w)) (fun () -> None)

and exact_dict k d succ fail =
  match d with
  | [] -> fail ()
  | t:: ts ->
    exact k t (fun w -> succ w) (fun () -> exact_dict k ts succ fail)


let k = 5
let t = Trie (1, [])
let ans = exact k t (fun x -> Some x) (fun () -> None)









(* You can use this playground for your own notes or experiments in OCaml.
   Beware that playgrounds don't tend to save super well, so do save things locally
   using the download button! *)

exception TypeError of string
    
module Part1 = struct
  
  type tp = Int | Bool
            
  type exp = 
    | IntLit of int
    | BoolLit of bool
    | If of exp * exp * exp
    | Plus of exp * exp 
                        
  (* 
 ----------------------
     n: int
  
 --------------------
     b: bool

     
  e1 : int    e2 : int
 --------------------
     e1 + e2 : int
  
  
  e1 : bool    e2 : A     e3 : A
 ----------------------------------
     if e1 then e2 else e3 : A
 
 
*) 
  let rec infer (e : exp) : tp = match e with
    | IntLit _n -> Int  (* put _n since we don't use value to variable, so use _ to shut up compiler*)
    | BoolLit _b -> Bool
    | Plus (e1, e2) -> (
        match infer e1, infer e2 with
        | Int, Int -> Int
        | _, _ -> raise (TypeError "Plus operands must be ints")
      )
    | If (e1, e2, e3) -> (
        match infer e1 with 
        | Bool -> (
            let a = infer e2 in
            if infer e3 = a then a
            else raise (TypeError "condition branches disagree")
          )
        | _ -> raise (TypeError "condition must be bool")
      )
  
end



module Part2 = struct 
  
  type name = string 
    
  type tp = Int | Bool
            
  type exp = 
    | Var of name
    | Let of exp * (name * exp)
                   
    | IntLit of int
    | BoolLit of bool
    | If of exp * exp * exp
    | Plus of exp * exp 
              
              
  
  (* 
  
    x:A in G
  ---------------------
     G |- x: A        <- means in the environment or context of G
     
     
   G |- e1 : A      x:A,G |- e2 : B         <- in environment of x:A and G
  ---------------------
     G |- let x = e1 in e2 : 
     
  
 ----------------------
     G |- n: int
  
 --------------------
     G |- b: bool

     
  G |- e1 : int    G |- e2 : int
 ---------------------------------
     G |- e1 + e2 : int
  
  
  G|- e1 : bool    G |- e2 : A     G |- e3 : A
 -----------------------------------------------
     G |- if e1 then e2 else e3 : A
 
 
*) 
  type context = (name * tp) list
  
  let rec infer (ctx : context) (e : exp) : tp = match e with
    | IntLit _n -> Int  (* put _n since we don't use value to variable, so use _ to shut up compiler*)
    | BoolLit _b -> Bool
      
    | Var x -> (match List.assoc_opt x ctx with
        | Some tp -> tp
        | None -> raise (TypeError "var unbound")
      )
      
    | Let (def, (x, body)) -> (
        let a = infer ctx def in
        let ctx' = (x,a) :: ctx in
        infer ctx' body
      )
  
    | Plus (e1, e2) -> (
        match infer ctx e1, infer ctx e2 with
        | Int, Int -> Int
        | _, _ -> raise (TypeError "Plus operands must be ints")
      )
    | If (e1, e2, e3) -> (
        match infer ctx e1 with 
        | Bool -> (
            let a = infer ctx e2 in
            if infer ctx e3 = a then a
            else raise (TypeError "condition branches disagree")
          )
        | _ -> raise (TypeError "condition must be bool")
      )
  
            
end



module Part3 = struct
  
  type name = string 
    
  type tp = Int | Bool | Arrow of tp * tp (* functions: a -> b *)
            
  type exp = 
    | Var of name
    | Let of exp * (name * exp)
                   
    | Fn of name * tp * exp (* define tp to auto assign type to x *)
    | Apply of exp * exp
               
    | IntLit of int
    | BoolLit of bool
    | If of exp * exp * exp
    | Plus of exp * exp 
              
              
  
  (* 
  
  G |- e1 : A -> B        G |- e2 : A
  --------------------
  (Apply)  G |- e1 e2 : B
  
  
    x:??????       x:A,G |- e : B    (assume some type x:A)
  ---------------------------
      G |- fn x => e : ????? -> B    
      
      
      if we have 
        [] |- fn x => x + 1     how do we check it is   int -> int
      
      
      For now, we skip, we say programming tells us type
      
      x: A         x:A,G |- e : B
    ---------------------------------
       G |- fn x : A => e : A -> B    

                                                                            *) 
  type context = (name * tp) list
  
  let rec infer (ctx : context) (e : exp) : tp = match e with
    | IntLit _n -> Int  (* put _n since we don't use value to variable, so use _ to shut up compiler*)
    | BoolLit _b -> Bool
      
    | Var x -> (match List.assoc_opt x ctx with
        | Some tp -> tp
        | None -> raise (TypeError "var unbound")
      )
      
    | Let (def, (x, body)) -> (
        let a = infer ctx def in
        let ctx' = (x,a) :: ctx in
        infer ctx' body
      )
      
    | Fn (x, tp, e) -> (
        let ctx' = (x,tp) :: ctx in
        let b = infer ctx' e in
        Arrow (tp, b)
      )
      
    | Apply (e1, e2) -> (
        match infer ctx e1 with 
        | Arrow (a, b) -> (
            let a' = infer ctx e2 in
            if a <> a' then raise (TypeError "Function applied wrong")
            else b
          )
        | _ -> raise (TypeError "Applied non functions")
      )
  
    | Plus (e1, e2) -> (
        match infer ctx e1, infer ctx e2 with
        | Int, Int -> Int
        | _, _ -> raise (TypeError "Plus operands must be ints")
      )
    | If (e1, e2, e3) -> (
        match infer ctx e1 with 
        | Bool -> (
            let a = infer ctx e2 in
            if infer ctx e3 = a then a
            else raise (TypeError "condition branches disagree")
          )
        | _ -> raise (TypeError "condition must be bool")
      )
  
end






module Part4 = struct
  
  
  
  
  (* 
  
 ----------------------
     G |- n: int
  
 --------------------
     G |- b: bool

     
  G |- e1 : int    G |- e2 : int
 ---------------------------------
     G |- e1 + e2 : int
  
  
  G|- e1 : τ1 ~> ϕ1      G |- e2 : τ2 ~> ϕ2     G |- e3 : τ3 ~> ϕ3
 -----------------------------------------------
     G |- if e1 then e2 else e3 : τ2 ~> {τ1 = bool, τ2 = τ3} ∪ ϕ1 ∪ ϕ2 ∪ ϕ3
     
     
     G |- e1 : τ1 ~> ϕ1   G |- e2 : τ2 ~> ϕ2
  --------------------
  (Apply)  G |- e1 e2 : α ~> {τ1 = τ2 -> α} ∪ ϕ1 ∪ ϕ2
  
  
    G |- x: α      G,x:α |- e : τ ~> ϕ
  --------------------------------------------
      G |- fn x => e : α -> τ ~> ϕ
       
       
       
     x:A in G
  ---------------------
     G |- x: A        <- means in the environment or context of G
     
     
   G |- e1 : A      x:A,G |- e2 : B         <- in environment of x:A and G
  ---------------------
     G |- let x = e1 in e2 : 
 
 
*) 
  
end
