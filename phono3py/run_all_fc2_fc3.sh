#!/bin/bash

# 迴圈遍歷 00001....00111
for i in $(seq -f "%05g" 1 2)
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

for i in $(seq -f "%05g" 1 1)
do
	mkdir disp_fc2-$i
	cp POTCAR INCAR KPOINTS POSCAR_FC2-$i vasp_pbspro.sh disp_fc2-$i
	cd disp_fc2-$i
	echo "i= disp_fc2-$i"
	mv POSCAR_FC2-$i POSCAR
	qsub vasp_pbspro.sh
	wait
	cd ..
done
