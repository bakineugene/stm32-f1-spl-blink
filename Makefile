# ============================
#  Toolchain
# ============================
CC       = arm-none-eabi-gcc
OBJCOPY  = arm-none-eabi-objcopy
SIZE     = arm-none-eabi-size

# ============================
#  Device & Flags
# ============================
CFLAGS = -mcpu=cortex-m3 -mthumb -O2 \
         -DUSE_STDPERIPH_DRIVER -DSTM32F10X_LD \
         -I. \
         -I./STM32F10x/Libraries/CMSIS/CM3/CoreSupport \
         -I./STM32F10x/Libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x \
         -I./STM32F10x/Libraries/STM32F10x_StdPeriph_Driver/inc

LDFLAGS = -Tstm32f103c6_flash.ld -nostdlib -Wl,--gc-sections

# ============================
#  Sources
# ============================
SRCS = \
    main.c \
    STM32F10x/Libraries/STM32F10x_StdPeriph_Driver/src/stm32f10x_gpio.c \
    STM32F10x/Libraries/STM32F10x_StdPeriph_Driver/src/stm32f10x_rcc.c \
    STM32F10x/Libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x/system_stm32f10x.c

ASM_SRCS = STM32F10x/Libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x/startup/gcc_ride7/startup_stm32f10x_ld.s

OBJS = $(SRCS:%.c=build/%.o) $(ASM_SRCS:%.s=build/%.o)
DEPS = $(OBJS:.o=.d)

TARGET = firmware

# ============================
#  Targets
# ============================
all: $(TARGET).bin $(TARGET).hex

$(TARGET).elf: $(OBJS) stm32f103c6_flash.ld
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(OBJS) -lgcc
	$(SIZE) $@

$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary $< $@

$(TARGET).hex: $(TARGET).elf
	$(OBJCOPY) -O ihex $< $@

# ============================
#  Build Rules
# ============================
build/%.o: %.c Makefile
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -MMD -c -o $@ $<

build/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -c -o $@ $<

-include $(DEPS)

# ============================
#  Flash via OpenOCD
# ============================
flash: $(TARGET).bin
	openocd -f interface/stlink-v2.cfg -f target/stm32f1x.cfg \
		-c "program $(TARGET).bin verify reset exit 0x08000000"

# ============================
#  Clean
# ============================
clean:
	rm -rf build *.elf *.bin *.hex

.PHONY: all flash clean
