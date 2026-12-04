# Nav48

Rally computer for amateur and professional rally teams. Using a Hp48 calculator, the rally team enter the race variables (navegation route challange) and the software give the next information:

 - `Current position`, from odometer interfaced from car to hardware device with a switch sensor or hall effect sensor.
 - `Target position`, calculated for keep car synced.
 - `Distance offset`, calculated from current position and race data.
 - `Current track`, from race information.
 - `Multiple time mode`, track time, race time, start and end time, etc.

This README was imported from: https://hpsaturn.com/terratrip/

## TODO

- [x] Restore lost Hp48 source from old backup (RPLSysPC untested project)
- [ ] Restore Hp48 source from Emu48 file project backup
- [ ] Search HC908 microcontroller lost source (missing for now)
- [ ] Build a fuctional Nav48 version for 2026 (Hp48gx, Hp49g, Hp49g+)
- [ ] ESP32 migration or recreation of Nav48 hardware on it

## Technologies

The original version from 2005 has the next technologies:

* `Motorola 68HC908`: Firmware developed in assembler on a Motorola `MC68HC908GP32` with a few code on `C`.<br/>
* `CodeWarrior`: IDE, compiler, debugger and in-circuit programming.
* `Hp48`: Navigation software using a `Hewlett Packard Hp48` interfaced via Serial connection.<br/>
* `Jazz library`: Low level IDE, compiler and debugger for `SysRPL` and `Hp48 Saturn CPU assembler`.


## Nav48 Source Code

![Nav48 Hp48 screenshots](images/nav48_screenshots.jpg)

The original source code was lost but I found and old backup (20050830) of a RplSysPC (Saturn and RPL compiler) project for Windows that I tried to migrate to PC in these years. The idea is try to restore the original source from some emulator files. For now this repo is the working progress code that I have. 

If you want try to compile this code, you need this tool:

[HP 48 Software Development Tools](https://www.hpcalc.org/details/3819?6duPAbJ=PIUIvhc)

## Nav48 Hardware

[![Hardware Nav48 Photos](images/hardware_photos.jpg)](https://hpsaturn.com/terratrip/)

## Awards

With this hardware and software, my team won around 8 trophies and two championship on Bogotá on three years in two modalities, 4x4 and regularity.

![Nav48 Photos Awards](images/photos_collage.jpg)

## Credits

- Alberto Solano: First pilot and sponsor to make the original idea of try to implement this software and hardare
- Alejandro Pilonieta: Pilot and sponsor of this project
## Building Nav48 with HPTOOLS (Linux/BSD/macOS)

The 2005 project was built with `Debug4x` on Windows. The same pipeline can be
reproduced on a modern machine with the HP tools (`rplcomp`, `sasm`, `sload`),
released by HP as *HPTOOLS 3.0.8* and patched by pdo to compile on 64 bit Unix
systems: see <https://pdo.github.io/> and the `hptools` source tree this
directory lives in.

### Requirements

```
cmake --build <hptools-build>/ --target rplcomp sasm sload   # or: make, in the CMake tree
```

`entries48g.o` is needed as well: it is the Saturn symbol table of the HP48 ROM
that `sload` uses to resolve the `=EntryName` references of the RPL code. It is
generated from the `tables/` directory of
<https://github.com/pdo/rpl-fragments>:

```
(cd ../rpl-fragments/tables && make)       # produces entries48g.o
```

### Build

```
make                 # -> Nav48.48g  (ROM part 200, 5976 bytes)
make verify          # compares the result with the 2005 binary src/Nav48.hp
make clean
```

Override the tool locations if they are not in `../../build`:

```
make HPDIR=/usr/local/bin
make RPLCOMP=/usr/local/bin/rplcomp SASM=... SLOAD=... ENTRIES=/path/entries48g.o
```

Intermediates (`*.a`, `*.o`, listing, sLoad script) are written to `work/`.

### How it works

`Makefile` reproduces what `NAV48.HPP` did on Windows:

1. every `src/*.s` (and `src/main.S`) is compiled with `rplcomp` to `.a`;
2. every `.a` is assembled with `sasm` to a relocatable `.o`;
3. `sload` relocates the 16 modules **in the order recorded in
   `src/NAV48.lr`** (the listing of the original 2005 link) and writes the ROM
   part, resolving the ROM entry points against `entries48g.o`.

The order matters: `_head` (ROMPART 200 header) comes first, the RPL modules in
`NAV48.HPP` order, then `_message`, `_config` and `_end`.

### State of the sources / known gaps

* `prueba.h` was not in the 2005 backup. It has been reconstructed verbatim
  from the compiled output that survived in the `.a` files: it only declares the
  ROM id and the `EXTERNAL` entries of the project. Recompiling every module
  with it reproduces the 2005 `.a` files byte for byte (comments aside).
* `main.S` still says `INCLUDE NAV48.H`, `INCLUDE GUI.h` and `INCLUDE Key.h`,
  written on a case insensitive filesystem. The Makefile creates those three
  aliases in `work/` instead of renaming the files.
* The sources of the five scaffolding fragments are lost; only the compiled
  `src/_head.a`, `_table.a`, `_message.a`, `_config.a` and `_end.a` survive.
  They are assembled as they are (hash table, message table, ROMPART header,
  library CONFIG block, end marker).
* The public HP48 entry database is missing five entries used by this code:
  `DOGROB` (MsgBox), `TPG`, `TRCL`, `TSTO` (ToolsTAG) and `SREPL` (main). Those
  seven references end up as `0` in the linked image, so the code paths that
  use them would not work on a real calculator. Everything else resolves.
* `src/Sort.h`, `src/Sort.a`, `src/Sort2.s` are dead code: they are not listed
  in `NAV48.HPP`, are not in the ROM part hash table and nothing references
  them. Kept for reference, not built.
* `Nav48.hp`, `NAV48_A48.*`, `NAV48_A482.*` are older/auxiliary build products
  of Debug4x, not inputs of this build.

`make verify` reports 23 differing bytes out of 5976; all of them are the ROM
entry addresses mentioned above (and `SEMI`, whose address in the public entry
database differs by two nibbles from the one used in 2005).
