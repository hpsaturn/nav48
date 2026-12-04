* Nav48 -- project header.
*
* Declares the identity of the ROM part (library 200) and the entries that
* the modules of this library export. Every module includes this file, and
* so does main.S: rplcomp needs the EXTERNAL declarations to emit a DOROMP
* reference when a module calls an entry of another module, instead of a
* direct call.
*
* The module list below is NAV48.HPP [Files], the project file Debug4x used
* in 2005.
*
* History: this file was lost with the 2005 backup. It was reconstructed from
* the .a files that survived (as 'prueba.h') before the auto generated copy
* that Debug4x had written for main.S only was found. Both were the same set
* of directives, so they are now merged into this single hand maintained
* header.

ASSEMBLEM DC RomId 200 !RPL
xROMID 200

* entries of the file CkNoExp.s
EXTERNAL Ck<0

* entries of the file DoVTime.s
EXTERNAL DoVTIM

* entries of the file MsgBox.s
EXTERNAL Msg
EXTERNAL DBox
EXTERNAL DLine1
EXTERNAL DLine2
EXTERNAL DLine3
EXTERNAL DoERR
EXTERNAL 2LCD
EXTERNAL BlankGrob

* entries of the file ViewTrm.s
EXTERNAL ViewTr

* entries of the file DrpBadKey.s
EXTERNAL DBKey

* entries of the file BigGrob.s
EXTERNAL 2BGROB

* entries of the file MakeFont.s
EXTERNAL 2FNT1
EXTERNAL 2FNT2

* entries of the file SetText.s
EXTERNAL DFNT2
EXTERNAL DFNT1
EXTERNAL IFNT1
EXTERNAL IFNT2
EXTERNAL FillG

* entries of the file ToolsSTR.s
EXTERNAL STR>
EXTERNAL DelCR
EXTERNAL Expnd$

* entries of the file ToolsTAG.s
EXTERNAL SaveT
EXTERNAL TRCLF

* entries of the file main.S
EXTERNAL xNAV

