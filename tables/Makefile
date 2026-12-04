#
# entries48g.o -- Saturn symbol table of the HP48G ROM.
#
# sLoad resolves the "=EntryName" references of the RPL code against this
# table. entries48g.a is the assembler source of the table; sasm turns it into
# the relocatable object that sLoad expects.
#
# The default target of the parent Makefile depends on entries48g.o, so a plain
# "make" in the project root builds it on demand.
#

SASM ?= ../../build/sasm

ENTRIES := entries48g.o

.PHONY: all clean

all: $(ENTRIES)

$(ENTRIES): entries48g.a
	$(SASM) -q $<

clean:
	rm -f entries48g.o entries48g.l
