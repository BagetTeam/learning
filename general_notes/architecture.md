## System bus

### Address bus

**Where** to read/write data
ex. 0x1000

### Data bus

What **value** to transfer
ex. 42

### Control bus

What **operations** to perform and how to coordinate it
ex. READ, WRITE, IRQ

## Arbitration


## Protocol

### Synchronous

Shared clock cycle

Reading
1. Clock cycle 1: master puts address on address bus and sets the control lines (ex. Read = 1).
2. All device decode and compare address to their address range -> If match, device fetch data and puts it on data bus (turns on tri-state buffer)
3. On a predetermined clock edge (say, the end of cycle 2), the master latches whatever is on the data bus.
4. The device releases the data bus, and the next transfer can start.

Writing = Same thing but instead master puts data in data bus, and device reads it.

Benefit: 1 round trip, simple, fast
Cost: Clock must slow down for slower hardware

### Asynchronous

Master-ready + Slave-ready

Master raises MR -> Slave puts Data and raises SR ->
Master latches (gets data) and drops MR ->
Slave drops data and SR

Benefit: Works with devices of different speeds, tolerant to long wires since each can take as much time as they need
Cost: 2 round trips (1) MR -> SR + Data; (2) Drop MR -> Drop SR + Stop data; more control logic


### Parallel

Many wires on bus (one per bit). If 32 bit, all of them move in 1 transfer.

Simple, fast for short distance
but, need many wires + skew (bit can arrive at slightly different time -> limits clk rate)

### Serial

One wire.

How it works. 
1. With master, confirm a clk frequency. -> Then do x16 freq
2. Data is now    start bit (1) + Data (specific length) + end bit (0)
3. Stream will look like 0000001.....0000000000 -> 1 is start bit
4. Reads the 1, check after 8 clk cycles (middle of other clk cycle) if its still 1 -> Confirms this is a true start
5. Read every 16 clk cycles (makes sure we are at middle of other clk cycle all along reading) -> Then confirm its 0 after specified length
6. Finish

