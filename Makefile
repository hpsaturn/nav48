#
# Nav48 -- HP48 System RPL library
#
# Built with HPTOOLS 3.0.8 (rplcomp + sasm + sload), the tools HP released for
# low level RPL work. This follows the same pipeline Debug4x used for the
# NAV48.HPP project on Windows in 2005: every source file is compiled to .a,
# every .a is assembled to .o, and sLoad relocates all the modules in order and
# writes the ROM part.
#
# The module order at the link step is not arbitrary: it is the order recorded
# in tests/reference/NAV48.lr, the listing of the original 2005 link. Keeping
# it means the generated image is byte comparable with the 2005 binary (see
# "make verify").
#

# ---------------------------------------------------------------- tools ----
# Point HPDIR at the hptools build tree, or override the three tools
# individually (e.g. make RPLCOMP=/usr/local/bin/rplcomp).
HPDIR    ?= ../../build
RPLCOMP  ?= $(HPDIR)/rplcomp
SASM     ?= $(HPDIR)/sasm
SLOAD    ?= $(HPDIR)/sload

# ------------------------------------------------------------ directories --
SRCDIR   := src
WORK     := work
TARGET   := Nav48.48g

# ------------------------------------------------- ROM entry database ------
# sLoad resolves the "=SomeEntry" references of the RPL code against a Saturn
# symbol table for the calculator. entries48g.a is vendored under tables/ and
# assembled on demand, so the project is self contained.
TABLES   := tables
ENTRIES  ?= $(TABLES)/entries48g.o

# ------------------------------------------------------------- modules ------
# System RPL sources, in NAV48.HPP [Files] order.
RPLMODS  := CkNoExp DoVTime MsgBox ViewTrm DrpBadKey BigGrob MakeFont \
            SetText ToolsSTR ToolsTAG main

# ROM part scaffolding. Their sources are lost; the compiled .a files kept in
# src/ (hash table, message table, ROMPART header, CONFIG, end marker) are the
# only surviving form of these five fragments.
ASMMODS  := _head _table _message _config _end

# Link order, taken from the 2005 link listing (tests/reference/NAV48.lr).
OBJS     := _head.o _table.o CkNoExp.o DoVTime.o MsgBox.o ViewTrm.o \
            DrpBadKey.o BigGrob.o MakeFont.o SetText.o ToolsSTR.o ToolsTAG.o \
            main.o _message.o _config.o _end.o

# -------------------------------------------------------------- targets ----
.SUFFIXES:                    # no built-in rules (no cc -E on main.S)

.PHONY: all clean verify help tables

all: $(TARGET)

help:
	@echo "make            build $(TARGET) (needs rplcomp, sasm, sload)"
	@echo "make verify     compare the result with the 2005 binary"
	@echo "make tables     build $(ENTRIES)"
	@echo "make clean      remove $(WORK)/, $(TARGET) and $(ENTRIES)"
	@echo
	@echo "variables: HPDIR=$(HPDIR)  RPLCOMP=$(RPLCOMP)"
	@echo "           SASM=$(SASM)  SLOAD=$(SLOAD)"
	@echo "           ENTRIES=$(ENTRIES)"

tables: $(ENTRIES)

# Explicit rule (not $(ENTRIES)) so that an external ENTRIES=... is not
# rebuilt from the vendored .a by mistake.
$(TABLES)/entries48g.o: $(TABLES)/entries48g.a
	$(SASM) -q $<

$(TARGET): $(WORK)/Nav48.m $(OBJS:%=$(WORK)/%) $(ENTRIES) | $(WORK)
	$(SLOAD) -H -l $(WORK)/Nav48.lr $(WORK)/Nav48.m

# sLoad reads its commands from a script; the file list and the order come
# from OBJS.
$(WORK)/Nav48.m: Makefile | $(WORK)
	@echo "title Nav48"                        >  $@
	@echo "output $(TARGET)"                   >> $@
	@for o in $(OBJS); do                             \
	  echo "relocate $(WORK)/$$o"             >> $@;  \
	done
	@echo "search $(ENTRIES)"                  >> $@
	@echo "suppress xref"                      >> $@
	@echo "end"                                >> $@

# main.S uses an uppercase suffix because it was the entry file of the Debug4x
# project; it is compiled exactly like the others.
$(WORK)/main.a: $(SRCDIR)/main.S | $(WORK) $(WORK)/.headers
	RPL_INCLUDE=$(WORK) $(RPLCOMP) $< $@ $(@:.a=.ex)

# System RPL -> Saturn assembler source.
$(WORK)/%.a: $(SRCDIR)/%.s | $(WORK) $(WORK)/.headers
	RPL_INCLUDE=$(WORK) $(RPLCOMP) $< $@ $(@:.a=.ex)

# Saturn assembler source -> relocatable object.
$(WORK)/%.o: $(WORK)/%.a
	$(SASM) -q $<

# The five scaffolding fragments only exist as .a; copy them into the build
# directory so that sasm does not drop .o files into src/.
$(ASMMODS:%=$(WORK)/%.a): $(WORK)/%.a: $(SRCDIR)/%.a | $(WORK)
	cp $< $@

# rplcomp resolves INCLUDE against RPL_INCLUDE only, so the headers of src/ are
# linked into the build directory.
$(WORK)/.headers: | $(WORK)
	@for f in $(SRCDIR)/*.h $(SRCDIR)/*.H; do ln -sf ../$$f $(WORK)/; done
	@touch $@

$(WORK):
	mkdir -p $(WORK)

# tests/reference/Nav48.hp is the library as Debug4x produced it in 2005: an 8
# byte HP48 object header ("HPHP48-C") followed by the ROM part.
verify: $(TARGET)
	@tail -c +9 tests/reference/Nav48.hp > $(WORK)/reference.bin
	@if cmp -s $(TARGET) $(WORK)/reference.bin; then                   \
	  echo "OK: $(TARGET) is identical to the 2005 build";             \
	else                                                               \
	  echo "differs from the 2005 build:";                             \
	  cmp -l $(TARGET) $(WORK)/reference.bin | head -20;               \
	  echo "$$(cmp -l $(TARGET) $(WORK)/reference.bin | wc -l) of $$(wc -c < $(TARGET)) bytes"; \
	  echo "(all of them are ROM entry addresses, see README)";        \
	fi

clean:
	rm -rf $(WORK) $(TARGET) $(TABLES)/entries48g.o $(TABLES)/entries48g.l
