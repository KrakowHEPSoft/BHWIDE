####### Include common settings
include ../Makefile.inc
#############################################################################
.PHONY: run plot clean Clean

MAINEX = bhwide
CFNAME = demo
OBJECTS = $(CFNAME).o
IPNAME = $(CFNAME).inp
#############################################################################
DIRNBW = bhw
DIRNEW = ewc
DIRNIN = interface
DIRNGL = glib
DIRNBI = bin
DIRNIP = input
DIRNOP = output
#############################################################################
PATHBW = ../$(DIRNBW)
PATHEW = ../$(DIRNEW)
PATHIN = ../$(DIRNIN)
PATHGL = ../$(DIRNGL)
PATHBI = ../$(DIRNBI)
PATHIP = ../$(DIRNIP)
PATHOP = ../$(DIRNOP)
#############################################################################
EXTER_LIB1  =  $(PATHBW)/$(DIRNBW).a
EXTER_LIB2  =  $(PATHGL)/$(DIRNGL).a
EXTER_LIB3  =  $(PATHIN)/$(DIRNIN).a
EXTER_LIB4  =  $(PATHEW)/$(DIRNEW).a
#############################################################################
COMMAND = $(PATHBI)/$(MAINEX)
INPUT ?= $(PATHIP)/$(IPNAME)
#############################################################################
all: $(COMMAND)
###############
%.o: %.f
	$(FFC) $(FFLAGS) -c $<
$(EXTER_LIB1): $(PATHBW)/*.f
	cd $(PATHBW); make
$(EXTER_LIB2): $(PATHGL)/*.f   
	cd $(PATHGL); make
$(EXTER_LIB3): $(PATHIN)/*.f
	cd $(PATHIN); make
$(EXTER_LIB4): $(PATHEW)/*.f   
	cd $(PATHEW); make
# Link procedure
$(COMMAND): $(OBJECTS) \
	$(EXTER_LIB1) $(EXTER_LIB2) $(EXTER_LIB3) $(EXTER_LIB4)
	$(LD) -o $@ $(LDFLAGS) $(OBJECTS) \
	$(EXTER_LIB1) $(EXTER_LIB2) $(EXTER_LIB3) $(EXTER_LIB4)
#---------------------------------------------------------------------------
#                            Demo run
#---------------------------------------------------------------------------
run: $(COMMAND)
	$< $(if $(INPUT),"$(INPUT)")
#---------------------------------------------------------------------------
# Plot histograms in LaTeX format and compare utput files
#---------------------------------------------------------------------------
plot: $(PATHOP)/$(CFNAME).tex
	pdflatex -output-directory=$(PATHOP) $< 
	gv $(PATHOP)/$(CFNAME).pdf
	diff -s $(PATHOP)/$(CFNAME).out $(PATHOP)/$(CFNAME)_100k.output
#---------------------------------------------------------------------------
#                   Cleaning
#---------------------------------------------------------------------------
clean:
	(rm -f  *.o  *.a  *~  *.exe  $(COMMAND)  *.aux  *.dvi  *.log  core  *.gz lmap)
Clean:  clean
	cd $(PATHBW); make clean
	cd $(PATHEW); make clean
	cd $(PATHIN); make clean
	cd $(PATHEW); make clean
	cd $(PATHGL); make clean
	cd $(PATHIP); make clean
	cd $(PATHOP); make Clean
#---------------------------------------------------------------------------
