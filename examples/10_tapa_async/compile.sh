#!/bin/bash

tapa \
  compile \
  --top VecAdd \
  --part-num xcv80-lsva4737-2MHP-e-S \
  --clock-period 3.33 \
  -f vadd-async.h \
  -o vecadd.xo

unzip -d vecadd vecadd.xo
mv vecadd/ip_repo/tapa_xrtl_VecAdd_1_0/src rtl/
cp ../patch_rtl/*.v rtl/
