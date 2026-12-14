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

## Swap Space

## Page faults


## Tradeoffs

Thrashing: RAM is thousands of times faster than a hard drive or SSD. So massive speed penalty. If system runs out of RAM completely and is forced to constantly swap data from drive to RAM, the computer will grind to a halt, which is known as thrashing.

If your system runs out of physical RAM completely and is constantly forced to swap data back and forth between the drive and RAM, your computer will grind to a halt. This state of sluggishness is known as thrashing.