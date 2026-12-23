# Apuntes de la verificación del axi-lite-regs

## Module summary
- Slave AXI4-Lite de 64 bits with aresetn reset
- Clock: 100 MHz (10 ns)
- Registers:
    - `0x00` -> reg_ctrl[63:0]
    - `0x08` -> reg_status[63:0]
    - `0x10` -> reg_src_addr[63:0]
    - `0x18` -> reg_dest_data[63:0]

## Tasks
- **axi_write(addr, data, strb, bready_delay)**
- **axi_read_check(addr, expected, rready_delay)**
- it is also checked at all times that  AWREADY=1 and BVALID=1 doesnt happen

## Simulation results
**Messages on the console**:

    ---TEST 1: Reset---
    [CORRECT] Reading from addr 0x00: got 0x0000000000000000
    [CORRECT] Reading from addr 0x08: got 0x0000000000000000
    [CORRECT] Reading from addr 0x10: got 0x0000000000000000
    [CORRECT] Reading from addr 0x18: got 0x0000000000000000
    ---TEST 2: 64-bit write and read---
    [CORRECT] Reading from addr 0x00: got 0x0123456789abcdef
    [CORRECT] Reading from addr 0x08: got 0xffffffffffffffff
    [CORRECT] Reading from addr 0x10: got 0xaaaaaaaaaaaaaaaa
    [CORRECT] Reading from addr 0x18: got 0x5555555555555555
    ---TEST 3: Partial WSTRB mask and WSTRB=0---
    [CORRECT] Reading from addr 0x00: got 0xaaaabbbb89abcdef
    [CORRECT] Reading from addr 0x00: got 0xaaaabbbb89abcdef
    ---TEST 4: AWVALID and WVALID out of sync---
    [CORRECT] Reading from addr 0x10: got 0x0123456789abcdef
    ---TEST 5: Backpressure simulation---
    [CORRECT] Reading from addr 0x18: got 0xffffffffffffffff
    ---TEST 6: Read and write in the same cycle---
    [CORRECT] Reading from addr 0x00: got 0xffffffffffffffff
    [TESTBENCH PASSED] All tests passed successfully

**Waveform**:
![Waveform](img/00_vista_general.png)

## Tests

### Test 1: Reset
- We hold aresetn=0 for 5 cycles and check for BVALID = 0 and RVALID = 0
- After releasing the reset we check that all the registers store 0x0

### Test 2: Writing and reading (64-bits)
Different pattern for each pattern to verify complete width and dicard possible errors:
- `0x00`: *0x0123456789ABCDEF*
- `0x08`: *0xFFFFFFFFFFFFFFFF*
- `0x10`: *0xAAAAAAAAAAAAAAAA*
- `0x18`: *0x5555555555555555*

### Test 3: Partial and empty mask
- Write with WSTRB = 8'hF0 in `0x00` (only writes in the 4 upper bytes)
- Write with WSTRB = 8'h00 (no byte should be changed)

As shown in the waveform, in reg_ctrl (`0x00`) only *aaaabbbb* is written over the previous value at 475ns:
![Waveform test 3](img/01_test3_wstrb.png)

### Test 4: `AWVALID` and `WVALID` out of sync
- AWVALID=1 arrives 2 cycles earlier than WVALID=1 at `0x10`
- Verifies that `AWREADY` and `WREADY` stay at *0* until both valid channels match

As shown in the waveform:
![Waveform test 4](img/02_test4_desfase.png)

### Test 5: Backpressure in channels B and R
- Delay of 3 cycles in `BREADY`and `RREADY` over `0x18`
- While at the delay, `RREADY` stays at *0* and `ARADDR` changes to `~5'h18` (`5'h07`)

![Waveform test 5](img/03_test5_backpressure.png)

### Test 6: Write and read at the same time
- All handshakes are 1 at the same time
- The read returns the old data while the register now holds the new value. This is due to the non-blocking assignments

![Waveform test 6](img/04_test6_collision.png)
