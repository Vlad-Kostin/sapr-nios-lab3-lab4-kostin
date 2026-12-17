#!/bin/bash
set -e
export CYGWIN=nodosfilewarning
cd /cygdrive/q
rm -rf software/bsp software/app/obj software/app/Makefile
nios2-bsp hal software/bsp nios_system.sopcinfo \
  --set hal.enable_small_c_library true \
  --set hal.enable_reduced_device_drivers true \
  --set hal.enable_lightweight_device_driver_api true \
  --set hal.max_file_descriptors 4 \
  --set hal.enable_exit false \
  --set hal.sys_clk_timer none \
  --set hal.timestamp_timer none \
  --set hal.make.bsp_cflags_optimization -Os
nios2-app-generate-makefile --bsp-dir software/bsp --app-dir software/app \
  --src-files apb_demo.c --elf-name apb_demo.elf --set APP_CFLAGS_OPTIMIZATION -Os \
  --set DISABLE_STACKREPORT 1
make -C software/bsp
make -C software/app
make -C software/app mem_init_generate
cp software/app/mem_init/nios_system_onchip_ram.hex nios_system/synthesis/submodules/nios_system_onchip_ram.hex
