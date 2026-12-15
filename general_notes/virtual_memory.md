# Virtual memory

## What is it

Memory management technique, to make it look like we have more RAM than it physically has.

It works by moving some of the physical RAM to SSD when running low on space.


## Memory paging

Physical Memory -> Seperate into frames.
Virtual Memory -> Seperate into virtual pages (same size as frames)

Virtual address = VPN (virtual page number -- idx of table) + Offset (idx of frame)
ex. offset = 12 bits. VPN = 20 bits. Virtual address = 32 bits
    virtual address = 0x00002010 -> table idx = 0x00002 = 2;   offset = 0x010

Page table: One entry per virtual page 
    - Valid bit (is page in RAM) -> Valid = 0 and reading it causes page fault
    - Frame number (PPN) -> Maps to frame (0x00400 => frame is at address 0x00400XXX where XXX is offset)

Physical Memory = PPN + Offset

Programs only use virtual addresses. The MMU (hardware) translates onevery access; the OS manages the page table.

## Memory Management Unit (MMU)

Hardware dedicated for converting virtual address -> physical address 

So we have
- Virtual Address
  - Virtual page number (20 bits) + Offset (12 bits)

becomes
- Physical Address
  - Physical frame number (20 bits) + Offset (12 bits)

Simply uses the table to map Virtual Page to Physical Frame


**Issue**: This requires 2 memory accesses every time (access memory for page table entry + access actual memory) 
-> Kinda bad. Even more than that for multilevel page tables.

It's why we need caching -> TLB

### Translation Lookaside Buffer (TLB)

Small and very fast hardware cache (LRU usually). Part of MMU

If hit -> Goes to physical address directly
If miss -> Read page table -> Update TLB -> Go to physical address

then after physical going to physical address, it may access Cache (CPU Cache) / RAM.

So together

[ CPU ]
   │
   ▼
[ MMU ] -> [ TLB ] ----
   │                   │
   ▼                   │  
[ CPU Cache ]          │ (TLB Miss -> Page table lookup)
   │                   │
   ▼                   │
[ RAM ]  <-------------


## Swap Space

## Page faults

CPU wants a virtual address, but MMU can't handle it, because of current page table or permissions.

When does it happen
1. Valid bit = 0 (page is not mapped to a physical frame) -> If we read from here, throw `page fault exception`

How it is handled
- OS: Sees exception, loads page from disk -> RAM, update page table, rerun the instruction
  - If no free frames, evict another page (write to disk if necessary), then put requested page to RAM
- Disk transfer is handled by `DMA`


Note: This does not only happen when RAM is at 100%, 
1. if page was previously evicted, then it stays valid = 0. 
2. Write to protected read-only page
3. Write on a copy-on-write page
4. Invalid address -> `Segmentation fault`
5. Program access newly allocated memory for first time
6. Program access portion of executable that isn't loaded yet

## Tradeoffs

Thrashing: RAM is thousands of times faster than a hard drive or SSD. So massive speed penalty. If system runs out of RAM completely and is forced to constantly swap data from drive to RAM, the computer will grind to a halt, which is known as thrashing.

If your system runs out of physical RAM completely and is constantly forced to swap data back and forth between the drive and RAM, your computer will grind to a halt. This state of sluggishness is known as thrashing.

For example:
Program needs page A -> Evicts page B
Program needs page B -> Evicts page C
Program needs page C -> Evicts page A
Program needs page A again -> repeat

All of these are page fault where OS needs to get from disk instead of reading from RAM