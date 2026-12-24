# Makefile of the examples of Scheme+ for Sagittarius
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ (the files *-sweet+.scm ,
#        written in sweet-expressions (SRFI 110) , with sweet-infix2prefix4sagittarius , the other ones with
#        curly-infix2prefix4sagittarius) : the programs in <name>+.sps , the library (matrix-by-vectors) of
#        matrix-by-vectors+.scm in matrix-by-vectors.sls
# make sssdyna : runs SssDyna (the subset sum problem)
# make sweet   : runs example-sweet (written in sweet-expressions , SRFI 110)
# make retro   : runs the back propagation v3 (by vectors , translated from Scheme+ for Racket by the way of Guile and Chez ,
#                the library of matrices (matrix-by-vectors) , a record , a fixed seed) : the networks NOT , XOR and SINE
#                (SINE : 50000 iterations of a network 1-70-70-1) : several minutes
# Scheme+ for Sagittarius is in the directory SCHEME_PLUS_FOR_SAGITTARIUS (make there first : it writes the sagittarius to use
# in .sagittarius) :
#   make SCHEME_PLUS_FOR_SAGITTARIUS=/path/to/Scheme+/for/Sagittarius
# The benchmarks are in benchmarks/ (benchmarks/run-benchmarks.sh , benchmarks/r7rs/run-r7rs.sh).

SHELL := /bin/bash

# the directory of Scheme+ for Sagittarius
SCHEME_PLUS_FOR_SAGITTARIUS = ..
SP := $(abspath $(SCHEME_PLUS_FOR_SAGITTARIUS))

# the Sagittarius of the make of Scheme+ for Sagittarius (written in .sagittarius)
SAGITTARIUS ?= $(or $(shell cat $(SP)/.sagittarius 2>/dev/null),sagittarius)
export SAGITTARIUS

PARSER = $(SP)/curly-infix2prefix4sagittarius
SWEET_PARSER = $(SP)/sweet-infix2prefix4sagittarius
RUN = $(SP)/tools/run-program.sh

# sub directory where the converted files are written
MODULE_DIRECTORY = output_files_directory

# the libraries of the directory (found by Sagittarius in the file of their name) ; those of Scheme+ are given by the scripts
export SAGITTARIUS_LOADPATH = $(abspath $(MODULE_DIRECTORY))

# the programs (the other Scheme+ files of the directory are libraries)
RETRO = exo_retropropagationNhidden_layers_matrix_v3_by_vectors4sagittarius+
PROGRAMS = SssDyna+ example-sweet+ $(RETRO)
LIBRARY = $(MODULE_DIRECTORY)/matrix-by-vectors.sls

all: $(addprefix $(MODULE_DIRECTORY)/,$(addsuffix .sps,$(PROGRAMS))) $(LIBRARY)

$(MODULE_DIRECTORY):
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

# the library of the matrices : (matrix-by-vectors) in the file of its name
$(LIBRARY): matrix-by-vectors+.scm | $(MODULE_DIRECTORY)
	$(PARSER) $< > $@

# a file in sweet-expressions (the rule with the shorter stem is chosen by make)
$(MODULE_DIRECTORY)/%-sweet+.sps: %-sweet+.scm | $(MODULE_DIRECTORY)
	$(SWEET_PARSER) $< > $@

$(MODULE_DIRECTORY)/%+.sps: %+.scm | $(MODULE_DIRECTORY)
	$(PARSER) $< > $@

sssdyna: $(MODULE_DIRECTORY)/SssDyna+.sps
	$(RUN) $<

sweet: $(MODULE_DIRECTORY)/example-sweet+.sps
	$(RUN) $<

retro: $(MODULE_DIRECTORY)/$(RETRO).sps $(LIBRARY)
	$(RUN) $<

.PHONY: all sssdyna sweet retro
