#!/bin/bash

# 迴圈遍歷 00001....00111
for i in $(seq -f "%05g" 1 13)
do
	mkdir disp-$i
	cp POTCAR INCAR KPOINTS POSCAR-$i vasp_pbspro.sh disp-$i
	cd disp-$i
	echo "i= disp-$i"
	mv POSCAR-$i POSCAR
	qsub vasp_pbspro.sh
	wait
	cd ..
done
