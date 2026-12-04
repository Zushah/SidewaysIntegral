PYTHON ?= python3

.PHONY: all lean-cache lean latex python clean

all: python latex lean

lean-cache:
	cd lean && lake exe cache get

lean:
	scripts/check_lean.sh

latex:
	cd latex && tectonic proof.tex

python:
	PYTHON=$(PYTHON) scripts/check_python.sh

clean:
	rm -rf lean/.lake/build python/__pycache__
	cd latex && rm -f *.aux *.log *.out *.xdv
