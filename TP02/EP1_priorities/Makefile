SRC_DIR = src
BUILD_DIR = build

CC = arm-none-eabi-gcc
AS = arm-none-eabi-as
LD = arm-none-eabi-ld
BIN = arm-none-eabi-objcopy

CFLAGS = -mthumb -mcpu=cortex-m3 -g

all: $(BUILD_DIR)/app.bin

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/crt.o: $(SRC_DIR)/crt.s | $(BUILD_DIR)
	$(AS) -o $(BUILD_DIR)/crt.o $(SRC_DIR)/crt.s

$(BUILD_DIR)/main.o: $(SRC_DIR)/main.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c -o $(BUILD_DIR)/main.o $(SRC_DIR)/main.c

$(BUILD_DIR)/app.elf: $(SRC_DIR)/linker.ld $(BUILD_DIR)/crt.o $(BUILD_DIR)/main.o
	$(LD) -T $(SRC_DIR)/linker.ld -o $(BUILD_DIR)/app.elf $(BUILD_DIR)/crt.o $(BUILD_DIR)/main.o

$(BUILD_DIR)/app.bin: $(BUILD_DIR)/app.elf
	$(BIN) -O binary $(BUILD_DIR)/app.elf $(BUILD_DIR)/app.bin

clean:
	rm -rf $(BUILD_DIR)

openocd-flash: $(BUILD_DIR)/app.bin
	openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
	-c "init" -c "reset halt" \
	-c "flash write_image erase $(BUILD_DIR)/app.bin 0x08000000" \
	-c "reset run" -c "exit"
