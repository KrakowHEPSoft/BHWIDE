#=============================================================================
#
#	make run      -> runs demo program
#	make plot     -> plots histograms in LaTeX and compares outputs
#	make clean    -> cleans up this directory
#	make Clean    -> cleans up all MC program directories
#       make tar      -> creates a program export-archive
#
#=============================================================================
####### Include common settings
include ./Makefile.inc
###############################################################################
#=============================================================================
#  Paths  to all subdirectories
PATHDE = ./demo
PATHBW = ./bhw
PATHEW = ./ewc
PATHIN = ./interface
PATHGL = ./glib
PATHBI = ./bin
PATHIP = ./input
PATHOP = ./output
#=============================================================================
.PHONY: run plot clean Clean tar
#=============================================================================
# Run a demo program for BHWIDE
run:
	(cd $(PATHDE); make run)
# Plot histograms and compare outputs
plot:
	(cd $(PATHDE); make plot)
#=============================================================================
clean:
	\rm -f *~
	cd $(PATHDE); make clean
	cd $(PATHBW); make clean
	cd $(PATHEW); make clean
	cd $(PATHIN); make clean
	cd $(PATHEW); make clean
	cd $(PATHGL); make clean
	cd $(PATHIP); make clean
	cd $(PATHOP); make clean
Clean:	clean
	cd $(PATHOP); make Clean
#-----------------------------------------------------------------------
#  Create a program tar archive  
MCALL = $(MCNAME)
tar: Clean
	(cd ../; cp -a $(MCALL)-export $(MCALL); \
	tar cvzf $(MCALL).tar.gz  $(MCALL); \
	rm -rf $(MCALL); chmod -w $(MCALL).tar.gz )
#-----------------------------------------------------------------------

