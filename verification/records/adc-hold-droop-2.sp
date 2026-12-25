* Leakage of the ADC's floating top plate during a conversion (DR-0008).
* adc_hold_droop.sp, run to 3.8 s for the slow clocks (adc-hold-droop-2.md). Same
* circuit and corner; only the header note and the .control block differ.
* The off top-plate switch of one side of ADC_BLOCK, with the devices and sizes of
* layout/adc-top/adc_block.spice of gf180-sar-adc at 7a03c75 (M$146 and M$381): gate
* of the nfet at vss, of the pfet at vdd, far side at V_CM. Each c<n> is a held top
* plate, released at one voltage, with the CDAC then left still for the whole time.
* Run: sed "s|@MODELS@|<pdk>/libs.tech/ngspice|" adc_hold_droop_2.sp > /tmp/run.sp
*      ngspice -b /tmp/run.sp
.include "@MODELS@/design.ngspice"
.lib "@MODELS@/sm141064.ngspice" ff
.temp 125
.param vsup=3.6
vdd vdd 0 {vsup}
vcm vcm 0 {vsup/2}
* top plate released at 0 V, 512 units of 35.6528 fF
c0 t0 0 18.254p ic=0
xn0 vcm 0 t0 0 nfet_03v3 w=10u l=0.28u as=11p ad=11p ps=22.2u pd=22.2u
xp0 vcm vdd t0 vdd pfet_03v3 w=20u l=0.28u as=22p ad=22p ps=42.2u pd=42.2u
* top plate released at 0.1 V, 512 units of 35.6528 fF
c1 t1 0 18.254p ic=0.1
xn1 vcm 0 t1 0 nfet_03v3 w=10u l=0.28u as=11p ad=11p ps=22.2u pd=22.2u
xp1 vcm vdd t1 vdd pfet_03v3 w=20u l=0.28u as=22p ad=22p ps=42.2u pd=42.2u
* top plate released at 0.3 V, 512 units of 35.6528 fF
c2 t2 0 18.254p ic=0.3
xn2 vcm 0 t2 0 nfet_03v3 w=10u l=0.28u as=11p ad=11p ps=22.2u pd=22.2u
xp2 vcm vdd t2 vdd pfet_03v3 w=20u l=0.28u as=22p ad=22p ps=42.2u pd=42.2u
* top plate released at 1.8 V, 512 units of 35.6528 fF
c3 t3 0 18.254p ic=1.8
xn3 vcm 0 t3 0 nfet_03v3 w=10u l=0.28u as=11p ad=11p ps=22.2u pd=22.2u
xp3 vcm vdd t3 vdd pfet_03v3 w=20u l=0.28u as=22p ad=22p ps=42.2u pd=42.2u
* top plate released at 3.3 V, 512 units of 35.6528 fF
c4 t4 0 18.254p ic=3.3
xn4 vcm 0 t4 0 nfet_03v3 w=10u l=0.28u as=11p ad=11p ps=22.2u pd=22.2u
xp4 vcm vdd t4 vdd pfet_03v3 w=20u l=0.28u as=22p ad=22p ps=42.2u pd=42.2u
* top plate released at 3.5 V, 512 units of 35.6528 fF
c5 t5 0 18.254p ic=3.5
xn5 vcm 0 t5 0 nfet_03v3 w=10u l=0.28u as=11p ad=11p ps=22.2u pd=22.2u
xp5 vcm vdd t5 vdd pfet_03v3 w=20u l=0.28u as=22p ad=22p ps=42.2u pd=42.2u
* top plate released at 3.6 V, 512 units of 35.6528 fF
c6 t6 0 18.254p ic=3.6
xn6 vcm 0 t6 0 nfet_03v3 w=10u l=0.28u as=11p ad=11p ps=22.2u pd=22.2u
xp6 vcm vdd t6 vdd pfet_03v3 w=20u l=0.28u as=22p ad=22p ps=42.2u pd=42.2u
.options reltol=1e-6 vntol=1e-7 abstol=1e-15 chgtol=1e-17 method=gear
.control
set numdgt=8
save v(t0) v(t1) v(t2) v(t3) v(t4) v(t5) v(t6)
tran 1m 3.8 0 2m uic
meas tran v0_1u find v(t0) at=1u
meas tran v0_152u find v(t0) at=152u
meas tran v0_1_09m find v(t0) at=1.088m
meas tran v0_34_8m find v(t0) at=34.816m
meas tran v0_2_18 find v(t0) at=2.176
meas tran v0_3_71 find v(t0) at=3.71
meas tran v1_1u find v(t1) at=1u
meas tran v1_152u find v(t1) at=152u
meas tran v1_1_09m find v(t1) at=1.088m
meas tran v1_34_8m find v(t1) at=34.816m
meas tran v1_2_18 find v(t1) at=2.176
meas tran v1_3_71 find v(t1) at=3.71
meas tran v2_1u find v(t2) at=1u
meas tran v2_152u find v(t2) at=152u
meas tran v2_1_09m find v(t2) at=1.088m
meas tran v2_34_8m find v(t2) at=34.816m
meas tran v2_2_18 find v(t2) at=2.176
meas tran v2_3_71 find v(t2) at=3.71
meas tran v3_1u find v(t3) at=1u
meas tran v3_152u find v(t3) at=152u
meas tran v3_1_09m find v(t3) at=1.088m
meas tran v3_34_8m find v(t3) at=34.816m
meas tran v3_2_18 find v(t3) at=2.176
meas tran v3_3_71 find v(t3) at=3.71
meas tran v4_1u find v(t4) at=1u
meas tran v4_152u find v(t4) at=152u
meas tran v4_1_09m find v(t4) at=1.088m
meas tran v4_34_8m find v(t4) at=34.816m
meas tran v4_2_18 find v(t4) at=2.176
meas tran v4_3_71 find v(t4) at=3.71
meas tran v5_1u find v(t5) at=1u
meas tran v5_152u find v(t5) at=152u
meas tran v5_1_09m find v(t5) at=1.088m
meas tran v5_34_8m find v(t5) at=34.816m
meas tran v5_2_18 find v(t5) at=2.176
meas tran v5_3_71 find v(t5) at=3.71
meas tran v6_1u find v(t6) at=1u
meas tran v6_152u find v(t6) at=152u
meas tran v6_1_09m find v(t6) at=1.088m
meas tran v6_34_8m find v(t6) at=34.816m
meas tran v6_2_18 find v(t6) at=2.176
meas tran v6_3_71 find v(t6) at=3.71
.endc
.end
