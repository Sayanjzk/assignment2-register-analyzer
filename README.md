# Assignment 2: Register and Memory Operations Analyzer

## A. Project overview

This NASM x86-64 program demonstrates registers, memory addressing, processor flags, and bitwise operations. I checked the results in the SASM debugger. The program stores results in memory instead of printing them.

## B. Environment and program structure

- Environment: Ubuntu, SASM IDE, NASM, x64 mode.
- `.data`: initial values. `.bss`: space for results. `.text`: executable instructions.
- `CMAIN`: entry point used by SASM.

### Registers

The program loads `100` into `RAX`, `250` into `RBX`, `500` into `RCX`, `0x3A` into `AL`, and `0x1234` into `DX`. `AL` changes only the lowest byte of `RAX`; `DX` changes only the lowest 16 bits of `RDX`.

`RAX` is 64 bits. `EAX` is its lower 32 bits, `AX` its lower 16 bits, and `AH` and `AL` are the two bytes of `AX`. The same pattern applies to `RBX`, `RCX`, and `RDX`.

| Instruction | RAX after it |
|---|---|
| `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` |
| `mov al, 0x55` | `0x123456789ABCDE55` |
| `mov ax, 0x1122` | `0x123456789ABC1122` |
| `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` |

At the start, `EAX = 0x9ABCDEF0`, `AX = 0xDEF0`, `AH = 0xDE`, and `AL = 0xF0`. Writing to `EAX` clears the upper 32 bits of `RAX`. I also learned this during our defense.

- ![RAX before changes](docs/screenshots/register-rax-initial.png)
- ![After AL](docs/screenshots/register-after-al.png)
- ![After AX](docs/screenshots/register-after-ax.png)
- ![After EAX](docs/screenshots/register-after-eax.png)

| Special register | Purpose |
|---|---|
| `RIP` | Address of the next instruction; changes as execution moves forward. |
| `RFLAGS` (`eflags` in SASM) | Contains status flags. |
| `RSP` | Points to the top of the stack. |
| `RBP` | Base pointer for the stack frame. |
| `CS`, `DS`, `SS`, `ES` | Code, data, stack, and extra segments. |

`RAX`, `RBX`, `RCX`, and `RDX` can be used for general calculations. I observed `RIP`, `RSP`, and `eflags` in SASM. The segment registers were not modified.

## C. Addressing modes

`mov rax, rbx` copies a value from `RBX` (source) to `RAX` (destination). `mov rcx, 100` and `mov rdx, 0x1234` use immediate numbers as sources. The debugger showed `RAX = 250`, `RCX = 100`, and `RDX = 0x1234`.

![Register and immediate addressing](docs/screenshots/register-immediate-addressing.png)

The array is `numbers dq 10, 20, 30, 40, 50`. Each element uses 8 bytes.

| Mode | Address expression | Stored result |
|---|---|---:|
| Direct | `![rel numbers]` | `direct_first = 10` |
| Register indirect | `lea rbx, ![rel numbers]`, then `![rbx]` | `indirect_first = 10` |
| Based-indexed | `![rbx + rcx*8]`, `RCX = 2` | `indexed_third = 30` |
| Displacement | `![rbx + 8]` | `second_value = 20` |
| Indexed | `![rbx + rcx*8]` | `third_value = 30` |
| Index and displacement | `![rbx + rcx*8 + 16]` | `fifth_value = 50` |

The address formula is **base + index × scale + displacement**. For the fifth element, the offset is `2 × 8 + 16 = 32` bytes. The scale is 8 because each `dq` is 8 bytes.

![Array results in memory](docs/screenshots/array-results.png)

## D. Processor flags

I stopped on the `nop` immediately after each arithmetic instruction so the flags still showed that operation. `MOV` does not change arithmetic flags.

| Operation | Result | ZF | CF | SF | OF |
|---|---:|---:|---:|---:|---:|
| `25 - 25` (64-bit) | `0` | 1 | 0 | 0 | 0 |
| `3 - 5` (16-bit) | `0xFFFE` | 0 | 1 | 1 | 0 |
| `127 + 1` (8-bit) | `0x80` | 0 | 0 | 1 | 1 |

`ZF` means zero result. `CF` means an unsigned carry or borrow, so it is set for `3 - 5`. `SF` copies the result's highest bit. `OF` means signed overflow: `127 + 1` becomes `0x80`, which is -128 as a signed byte. CF is 0 there because no bit carried out of the byte. In SASM, set flags appear by name in the `eflags` row.

- ![ZF after 25 - 25](docs/screenshots/flag-zf.png)
- ![Result of 3 - 5](docs/screenshots/flag-borrow-result.png)
- ![CF and SF after 3 - 5](docs/screenshots/flag-cf-sf.png)
- ![OF after 127 + 1](docs/screenshots/flag-of.png)

## E. Bitwise operations

The inputs are `0x3C = 00111100` and `0x0F = 00001111`. I used `AL` and stored each result in memory.

| Operation | A | B | Binary result | Hex |
|---|---|---|---|---:|
| `AND` | `00111100` | `00001111` | `00001100` | `0x0C` |
| `OR` | `00111100` | `00001111` | `00111111` | `0x3F` |
| `XOR` | `00111100` | `00001111` | `00110011` | `0x33` |
| `NOT` | `00111100` | — | `11000011` | `0xC3` |

`AND` keeps bits set in both inputs. `OR` keeps bits set in either input. `XOR` keeps bits where the inputs differ. `NOT` flips every bit and does not change flags. SASM showed `0xC3` as -61 in Smart mode because it interpreted the byte as signed; Hex mode shows `0xC3`.

![Bitwise results in memory](docs/screenshots/bitwise-results.png)

## F. How to assemble, run and inspect

1. Open `src/register_analyzer.asm` in SASM. Choose **NASM** and **x64** in **Settings → Build**.
2. Use **Build and Run** (`F9`). The program does not print output.
3. Click the line number of a `nop` to set a breakpoint, then press `F5` to debug. Press `F5` again for the next breakpoint.
4. Open **Registers** with `Ctrl+R` and **Memory** with `Ctrl+M`. Use size `q` for `dq`, `w` for `dw`, and `b` for `db`.
5. To see `eflags`, enable **Show all registers in debug** in **Settings → Common**.

## G. Reflection

Before this task, I knew that registers store values, but I didn’t understand how they are related to each other. Observing their changes in SASM helped. I also learned why array indices need to be multiplied by 8 for `dq` values.

 The most difficult part was the debugger. At first, I checked the values before the program reached the required line. I learned to follow the yellow line, stop after performing an operation, find `eflags`, and use the hexadecimal mode when the byte is displayed as a negative number. Now bitwise operations have become clearer to me as a way of working with individual bits.
