


## Direct Memory Access Controller (DMA)

CPU read/write to memory (Disk/Ram/...) -> Wastes instructions, too long. Instead let DMA Controller handle it.

Hardware component for transfering data to or from main memory without requiring the CPU to handle every individual data transfers.

So instead of 

`Disk` --Read--> `CPU` --Write--> `RAM`

we have 

`CPU` -> Configure `DMA Controller`
`Disk` --> `DMA Controller` --> `RAM`
`DMA Controller` -> Interrupt CPU (notify its done)


Now an issue is, if `CPU` does access RAM and `DMA Controller` also wants to access it. 
-> They may share same bus, so compete for memory access
-> **Bus arbitration**


Another issue is:
- RAM at address 0x1000 contains 5.
- The CPU's cache also contains 5 for that address.
- The DMA controller writes 10 directly into RAM.
- The CPU reads from its cache and incorrectly obtains 5.

--> CPU Cache is now stale.
-> In cache-coherent DMA systems, hardware actually handles allat