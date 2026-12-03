let invalid_amt = Msg "Invalid amount"

type counter = {
  add  : int -> unit;
  sub  : int -> unit;
  show : unit -> int;
  reset : unit -> unit;
}
let open_account (pass : password) : bank_account =
  (* TODO: create any helper variables and/or functions *)
  
  let counter () =
    let value = ref 0 in
    {
      add=(fun x -> value := !value + x);
      sub=(fun x ->  value := !value - x);
      show=(fun () -> !value);
      reset=(fun () -> value := 0)
    }
  in 
  
  let c = counter () in
  let pc = counter () in
  
  
  let check_password p : unit =
    if p = pass then
      pc.reset ()
    else if (pc.show ()) >= 3 then
      raise account_locked
    else (
      pc.add 1;
      raise wrong_pass
    )
  in
  
  (* TODO: Implement deposit to add money to the account *)
  let deposit p amt : unit = 
    check_password p;
    if amt < 0 then
      raise negative_amount 
    else 
      c.add amt 
  in
  
  (* TODO: Implement show_balance for the account *)
  let show_balance p = 
    check_password p;
    c.show ()
  in
  
  (* TODO: Implement withdraw money for the account *)
  let withdraw p amt = 
    check_password p;
    if amt < 0 then
      raise negative_amount 
    else if (c.show ()) < amt then
      raise not_enough_balance
    else
      c.sub amt 
  in
  
  {
    deposit;
    show_balance;
    withdraw;
  }