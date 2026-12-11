這是矽材料計算的範例。
超胞是 2x2x2 的常規單位格子。
VASP 計算是用來計算力常數，計算條件為 300 eV、2x2x2 的 off-Gamma 中心 k 點採樣網格，以及 PBE 方法。
矽晶體是 FCC，因此有從常規單位格子到原始單位格子的轉換矩陣。

To use this phono3py, entering this environment 

conda activate phonopy (內建在phonopy)

################################################################################

1.phono3py_disp.yaml 是通過以下命令生成的：

-phono3py -d --dim 1 1 1 -c POSCAR --pa auto

or 
-phono3py -d --dim 1 1 1 --pa F -c POSCAR

-phono3py --dim="2 2 2" --fc3 --fc2 --disp(生成2X2X2的超胞,並同時計算二階和三階力常數)---->推薦

這會創建 phono3py_disp.yaml 和 POSCAR-xxxxx 文件。

如果你想對於第二階力常數（fc2）計算使用比第三階力常數（fc3）計算更大的超單胞：

-phono3py -d --dim-fc2 4 4 4 --dim 2 2 2 --pa F -c POSCAR(有問題)

-phono3py -d --dim-fc2 4 4 4 --dim 2 2 2 -c POSCAR

在這種情況下，還會創建 POSCAR_FC2-xxxxx 文件。

*僅生成所需的超胞:如果你只需要某些特定範圍的超胞，請使用 --dim-fc2 或 --dim-fc3 來分別指定不同的超胞尺寸
-phono3py -d --dim-fc2 2 2 2 --dim 2 2 1 -c POSCAR-unitcell

################################################################################

2.運行 VASP 進行超胞力計算

要計算超單胞中原子的力，可以將 POSCAR-xxxxx（如果存在的話，還有 POSCAR_FC2-xxxxx）用作 VASP計算。

準備 INCAR KPOINTS POTCAR vasp_pbspro.sh run-all.sh 放進生成了POSCAR-xxxxx 文件的資料夾中.

-sh run-all.sh

-sh run_all_fc2_fc3.sh (同時計算fc3 和 fc2 )

################################################################################

3.使用 VASP 作為力計算器時，計算 fc3 和 fc2 所需的力集可以按照以下方式創建：

-phono3py --cf3 disp-{00001..00013}/vasprun.xml(計算fc3)

-phono3py --cf2 disp-{00001..00013}/vasprun.xml --cf3 disp-{00001..00013}/vasprun.xml(同時計算fc3 和 fc2 )-有問題

這裡的 00016 是最後一個位移超單胞的索引。
例如，為了執行這個收集操作，需要在步驟 1 中創建的 phono3py_disp.yaml 文件。
然後會創建 FORCES_FC3。

對 fc2 計算使用更大的超單胞時：

-phono3py --cf2 disp_fc2-{00001..00002}/vasprun.xml

在這種情況下需要 phono3py_displ.yaml 文件，並且會創建 FORCES_FC2。

################################################################################

4.創建 fc2.hdf 和 fc3.hdf 文件:

-phono3py --fc-symmetry

--fc-symmetry 會對 fc3 和 fc2 進行對稱化。
fc2.hdf5 和 fc3.hdf5 會從 FORCES_FC3（以及可選的 FORCES_FC2）和 phono3py_disp.yaml 創建。
這步驟不是強制性的，但通過使用 --fc3 和 --fc2 選項從這些文件中讀取力常數時，你可以避免每次運行時都重新計算 fc2 和 fc3。

################################################################################

5.熱導率計算:

-phono3py --mesh 11 11 11 --br

or 

-qsub phono3py_thermal_conductivity.sh

這個計算可能會花費很長時間。

畫圖:用thermal_conductivity.m

################################################################################

6.附錄:

--thm 會啟用一個四面體方法來進行布里渊區積分，並計算聲子壽命，這是默認選項。
你也可以使用 --sigma 選項來設置平滑寬度。

在這個命令中，會依次計算多個格點處的聲子壽命。
由於每個格點處的聲子壽命計算是獨立的，並且計算過程中不需要進行通信，所以這些計算可以分開進行。
步驟如下:

首先，運行相同的命令並添加 --wgp 選項：

-phono3py --fc3 --fc2 --mesh 11 11 11 --br --wgp

這樣會得到 ir_grid_points.yaml 文件，裡面包含了不可約 q 點。
可以通過以下命令來列出這些不可約 q 點的格點索引：

-grep grid_point: ir_grid_points.yaml | awk '{printf("%d ", $3)}'

然後計算並存儲前十個不可約格點的聲子壽命，使用 --write-gamma 選項：

-phono3py --mesh 11 11 11 --br --write-gamma --gp 0 1 2 3 4 5 12 13 14 15

-完成所有不可約格點（0, 1, ..., 310）上的分佈式計算後，使用 --read-gamma 選項運行：

-phono3py --fc3 --fc2 --mesh 11 11 11 --br --read-gamma

一旦這個計算成功運行，分開計算的 hdf5 文件將不再需要，並且可以刪除。

################################################################################


