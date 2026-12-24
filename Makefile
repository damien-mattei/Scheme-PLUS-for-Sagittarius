# Scheme+ for Sagittarius
#
# make       : checks the version of Sagittarius and loads each library of Scheme+ : Sagittarius compiles a library when it is
#              loaded for the first time and keeps it in its cache (~/.sagittarius , or the directory SAGITTARIUS_CACHE_DIR) ; a
#              library that is changed is compiled again by itself. Nothing else has to be compiled.
# make test  : the tests (tests/run-tests.sh) : each test converted , then run ; then the test suite of the sweet-expression
#              reader ; the known differences of Sagittarius are counted apart (tests/sagittarius-differences.scm)
# make examples : converts and runs the short examples (examples/Makefile)
#
# A program in Scheme+ (curly infix) is converted by the parser (SRFI 105) , a script that runs sagittarius :
#   ./curly-infix2prefix4sagittarius program+.scm > program.sps
# and a program in sweet-expressions (SRFI 110) by ./sweet-infix2prefix4sagittarius program-sweet+.scm > program.sps
# A program in prefix Scheme+ is run by one of :
#   tools/run-program.sh program.sps
#   sagittarius -n -L /path/to/Scheme-PLUS-for-Sagittarius program.sps
#
# SAGITTARIUS is the Sagittarius to use , version 0.9.15 or later (make SAGITTARIUS=/path/to/sagittarius) : by default the one of
# the previous make (written in .sagittarius , where the scripts of the parsers , of the tests and of the examples find it) ,
# else sagittarius

SAGITTARIUS ?= $(or $(shell cat .sagittarius 2>/dev/null),sagittarius)

all: .sagittarius
	SAGITTARIUS=$(SAGITTARIUS) tools/check-libraries.sh

# the version checked , then the full path of SAGITTARIUS , for the next make and the scripts
.sagittarius: FORCE
	@tools/find-sagittarius.sh $(SAGITTARIUS)

test: .sagittarius
	SAGITTARIUS=$(SAGITTARIUS) tests/run-tests.sh

examples: .sagittarius
	$(MAKE) -C examples SAGITTARIUS=$(SAGITTARIUS)

FORCE:

.PHONY: all test examples FORCE
