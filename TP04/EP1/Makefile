PREFIX   = arm-none-eabi-
CC       = $(PREFIX)gcc
OBJCOPY  = $(PREFIX)objcopy

BUILD_DIR = build

CFLAGS = -mcpu=cortex-m3 -mthumb -g -Wall
CFLAGS += -Isrc -I. -ICMSIS
CFLAGS += -IFreeRTOS/include -IFreeRTOS/Source/include
CFLAGS += -IFreeRTOS/portable/GCC/ARM_CM3
CFLAGS += -DSTM32F103xB
CFLAGS += -ffunction-sections -fdata-sections

CFLAGS += -MMD -MP
LDFLAGS = -T ld/STM32F103XB_FLASH.ld -nostartfiles 
LDFLAGS+=  -Wl,--gc-sections -Wl,-Map=app.map
LDFLAGS += --specs=nano.specs --specs=nosys.specs

SRCS = 	CMSIS/startup_stm32f103xb.s \
	CMSIS/system_stm32f1xx.c \
	CMSIS/syscalls.c \
	src/main.c \
	FreeRTOS/list.c \
	FreeRTOS/queue.c \
	FreeRTOS/tasks.c \
	FreeRTOS/timers.c \
       	FreeRTOS/portable/MemMang/heap_4.c \
       	FreeRTOS/portable/GCC/ARM_CM3/port.c

# Cada src/foo.c -> build/src/foo.o   (preserva subdirectorios bajo build/)
OBJS  = $(addprefix $(BUILD_DIR)/,$(SRCS:.c=.o))
OBJS := $(OBJS:.s=.o)
DEPS  = $(OBJS:.o=.d)

ELF = $(BUILD_DIR)/app.elf
BIN = $(BUILD_DIR)/app.bin
HEX = $(BUILD_DIR)/app.hex

all: $(ELF) $(BIN) $(HEX)

# Regla para C
$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c -o $@ $<

# Regla para ensamblador
$(BUILD_DIR)/%.o: %.s
	@mkdir -p $(dir $@)
	$(CC) -c -mcpu=cortex-m3 -mthumb -o $@ $<

$(ELF): $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

$(BIN): $(ELF)
	$(OBJCOPY) -O binary $< $@

$(HEX): $(ELF)
	$(OBJCOPY) -O ihex $< $@

flash: $(ELF)
	openocd -f interface/stlink.cfg -f target/stm32f1x.cfg -c "program $(ELF) verify reset exit"

clean:
	rm -rf $(BUILD_DIR)

-include $(DEPS)

.PHONY: all clean flash