PYTHON ?= python3

.PHONY: all latex python clean

all: python latex

latex:
	cd latex && tectonic proof.tex

python:
	PYTHON=$(PYTHON) scripts/check_python.sh

clean:
	rm -rf python/__pycache__
	cd latex && rm -f *.aux *.log *.out *.xdv
