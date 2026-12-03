(* Tree Depth *)
(* TODO: Write a good set of tests for testing your tree depth function. *)
(* For the whole assignment, you only need to write tests for `int tree`s
   etc. However, your functions must still be suitably polymorphic, and the
   grader will check this. *)
let tree_depth_cps_test_cases : (int tree * int) list = [
  (Empty, 0);
  (Tree (Empty, 5, Empty), 1);
  (Tree (Tree (Empty, 3, Empty), 5, Empty), 2);
  (Tree (Empty, 5, Tree (Empty, 7, Empty)), 2);
  (Tree (
      Tree (Tree (Empty, 1, Empty), 2, Tree (Empty, 3, Empty)),
      4,
      Tree (Tree (Empty, 5, Empty), 6, Tree (Empty, 7, Empty))
    ), 3);
  (Tree (
      Tree (
        Tree (Empty, 1, Empty),
        2,
        Empty
      ),
      3,
      Empty
    ), 3);
  (Tree (
      Empty,
      3,
      Tree (
        Empty,
        4,
        Tree (Empty, 5, Empty)
      )
    ), 3); 
]

(* These are the test cases that will actually be graded, but
   you don't have to modify this. Remember that you only need
   to test with the `id` continuation. `insert_test_continuations`
   (defined in the prelude) adds the `id` continuation to each of
   your test cases. *)
let tree_depth_cps_tests : ((int tree * (int -> int)) * int) list =
  insert_test_continuations tree_depth_cps_test_cases

(* An example of Non-CPS function to find depth of a tree: *)
let rec tree_depth (t : 'a tree) =
  match t with
  | Empty -> 0
  | Tree (l, _, r) -> 1 + max (tree_depth l) (tree_depth r)

(* TODO: Implement a CPS style tree_depth_cps function.*)
let rec tree_depth_cps (t : 'a tree) (return : int -> 'r) : 'r =
  match t with
  | Empty -> return 0
  | Tree (l, _, r) -> tree_depth_cps l (fun lm -> tree_depth_cps r (fun rm -> maxk lm rm (fun m -> return (1+m))))

(* Question 2: Tree Traversal *)
(* TODO: Write a good set of tests for testing your tree traversal function. *)
let traverse_cps_test_cases : (int tree * int list) list = [
  (Empty, []);
  (Tree (Empty, 5, Empty), [5]);
  (Tree (Tree (Empty, 2, Empty), 5, Empty), [5; 2]); 
  (Tree (Empty, 5, Tree (Empty, 8, Empty)), [5; 8]); 
  (Tree (
      Tree (Tree (Empty, 1, Empty), 2, Tree (Empty, 3, Empty)),
      4,
      Tree (Tree (Empty, 5, Empty), 6, Tree (Empty, 7, Empty))
    ), [4; 2; 1; 3; 6; 5; 7]);
  (Tree (
      Tree (
        Tree (Empty, 1, Empty),
        2,
        Empty
      ),
      3,
      Empty
    ), [3; 2; 1]); 
  (Tree (
      Empty,
      1,
      Tree (
        Empty,
        2,
        Tree (Empty, 3, Empty)
      )
    ), [1; 2; 3]); 
];;
let traverse_cps_tests : ((int tree * (int list -> int list)) * int list) list =
  insert_test_continuations traverse_cps_test_cases

(* An example of non-CPS function to preorder traverse a tree *)
let rec tree_traverse (t : 'a tree) = 
  match t with
  | Empty -> []
  | Tree (l, x, r) -> x :: tree_traverse l @ tree_traverse r

(* TODO: Implement a CPS style preorder traversal function. *)
let rec traverse_cps (t : 'a tree) (return : 'a list -> 'r) : 'r =
  match t with 
  | Empty -> return []
  | Tree (l, x, r) -> traverse_cps l (fun ls -> traverse_cps r (fun rs -> return ([x] @ ls @ rs)))
