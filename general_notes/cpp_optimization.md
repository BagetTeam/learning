### Cache warming (S) -- 90%

### Constexpr (S) -- 90%

### SIMD  (S) -- 50%

When one instructions works for several values at the same time (ex. adding a bunch of floats together).
-> Parallel standard library algorithms
- Seq (one thread)
- Par (Many threads: no data race)
- Par_unseq (Threads + SIMD: no locks, no allocation)
- Unseq - C++20 (SIMD, one thread)
EX. 




### Prefetching  (A) 

Preload data 
Depends on how we model the access pattern of data -> If we iterate in wrong order (linked list vs array), becomes kinda useless 

### Lock-free programming  (A) -- 63%

Compare and swap ops, memory ordering specifications, atomics -> No mutex, no sleeping (context switching, cache eviction -> bad)

**HARD TO GET RIGHT**

### Branch Prediction/Reduction  (A) --  

Give compiler fewer branches to actually deal within path of execution (hot path)
Find [[ likely ]] branch and try predicting that



### Static Polymorphism (Compile Time Dispatch)   (B) -- 26%

### Short Circuit Evaluation (B)

-> In if statement, put cheap check first -> very easy to use.

### Slow Path Removal (C)

Remove slow code from hot path (why is this not already the case?? should be a habit to do that not some optimization)

### Signed vs Unsigned comparison  (D) -- 12%

Unsigned overflow = defined behavior -> so compiler has to emit code to handle it
Signed overflow = undefined behavior -> can assume it will never happen, so compiler can optimize it aggressively

However, while not that good as speedup, mixing signed + unsigned comparison can cause bug far worse than speedup bug


## Compiler handled, only use in absolutely necessary cases

### Inlining  (B) -- 20%

Makes it so it doesn't call subroutine and just runs it directly, no push popping 
-> Compiler can handle that
NOT `inline` keyword from c++

Cost: Increase compile time, instruction cache = larger -> More instr cache miss, more bloat


### Loop unrolling  (C) -- 72%

i++? -> Vectorize loop
Compiler can do it already, so kinda not worth doing by hand