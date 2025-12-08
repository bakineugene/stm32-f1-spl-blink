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
         -DUSE_STDPERIPH_DRIVER -DSTM32F10X_MD \
         -I. \
         -I./STM32F10x/Libraries/CMSIS/CM3/CoreSupport \
         -I./STM32F10x/Libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x \
         -I./STM32F10x/Libraries/STM32F10x_StdPeriph_Driver/inc

LDFLAGS = -Tstm32f103c6_flash.ld -nostartfiles -Wl,--gc-sections

# ============================
#  Sources
# ============================
SRCS = \
    main.c \
    STM32F10x/Libraries/STM32F10x_StdPeriph_Driver/src/stm32f10x_gpio.c \
    STM32F10x/Libraries/STM32F10x_StdPeriph_Driver/src/stm32f10x_rcc.c \
    STM32F10x/Libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x/system_stm32f10x.c

ASM_SRCS = STM32F10x/Libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x/startup/gcc_ride7/startup_stm32f10x_md.s

BUILD_DIRS = \
    build \
    build/STM32F10x/Libraries/STM32F10x_StdPeriph_Driver/src \
    build/STM32F10x/Libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x \
    build/STM32F10x/Libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x/startup/gcc_ride7


OBJS = $(SRCS:%.c=build/%.o) $(ASM_SRCS:%.s=build/%.o)
DEPS = $(OBJS:.o=.d)

TARGET = firmware

# ============================
#  Targets
# ============================
all: $(BUILD_DIRS) $(TARGET).bin $(TARGET).hex

$(BUILD_DIRS):
	@mkdir -p $@

$(TARGET).elf: $(OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^
	$(SIZE) $@

$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary $< $@

$(TARGET).hex: $(TARGET).elf
	$(OBJCOPY) -O ihex $< $@

# ============================
#  Build Rules
# ============================
build/%.o: %.c
	$(CC) $(CFLAGS) -MMD -c -o $@ $<

build/%.o: %.s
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
