# HP48G ROM entry database

`entries48g.a` is the Saturn symbol table of the HP48G ROM: one
`=Name EQU #Address` line per ROM entry (4798 of them). `sload` needs it to
resolve the `=EntryName` references emitted by `rplcomp`.

It is vendored here, verbatim and unmodified, from the `tables/` directory of
<https://github.com/pdo/rpl-fragments> (Paul Onions), which is where the
`rpl-tools` project publishes the extracted tables:

    Created by Gnu Emacs rpl-tools on Sun Nov 25 09:24:33 2018

Copied 2026-12-04, size 98598 bytes, md5 2d71f6b85d9741f54ababfe81f2a5f53.

## Build

    make            # -> entries48g.o  (uses sasm)
    make clean      # -> removes entries48g.o and the .l listing

`entries48g.o` and `entries48g.l` are generated: they are not tracked.

## Missing entries

Five ROM entries used by the Nav48 sources are *not* in this public table:

    DOGROB   (MsgBox.s)
    TPG      (ToolsTAG.s)
    TRCL     (ToolsTAG.s)
    TSTO     (ToolsTAG.s)
    SREPL    (main.S)

They are not part of the public entry list because their addresses were never
published. `sload` therefore resolves those seven references to 0. Providing a
supplemental table with the right addresses is the only way to close that gap;
it would simply be prepended to the `search` list in the project Makefile.
