cmake_minimum_required(VERSION 3.15)
project(OrionOS LANGUAGES C ASM)

# include headers directory
include_directories(${CMAKE_SOURCE_DIR}/include)

# Compiler settings
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_FLAGS "-ffreestanding -nostdlib -m32 -fno-pic -fno-stack-protector -Wall")

# Find required tools
find_program(NASM_EXECUTABLE nasm REQUIRED)
find_program(GCC_EXECUTABLE i686-linux-gnu-gcc REQUIRED)
find_program(LD_EXECUTABLE i686-linux-gnu-ld REQUIRED)
find_program(OBJCOPY_EXECUTABLE i686-linux-gnu-objcopy REQUIRED)

# Source files
set(BOOT_SRC ${CMAKE_SOURCE_DIR}/src/boot.asm)
set(KERNEL_SRC
    ${CMAKE_SOURCE_DIR}/src/kernel.c
    ${CMAKE_SOURCE_DIR}/src/text.c
    ${CMAKE_SOURCE_DIR}/src/keyboard.c
    ${CMAKE_SOURCE_DIR}/src/string.c
)

# Linker script
set(LINKER_SCRIPT ${CMAKE_SOURCE_DIR}/src/linker.ld)

# Output files
set(BOOT_BIN ${CMAKE_BINARY_DIR}/boot.bin)
set(KERNEL_O ${CMAKE_BINARY_DIR}/kernel.o)
set(KERNEL_ELF ${CMAKE_BINARY_DIR}/kernel.elf)
set(KERNEL_BIN ${CMAKE_BINARY_DIR}/kernel.bin)
set(ORION_BIN ${CMAKE_BINARY_DIR}/orion.bin)

# Assemble bootloader
add_custom_command(
    OUTPUT ${BOOT_BIN}
    COMMAND ${NASM_EXECUTABLE} -f bin ${BOOT_SRC} -o ${BOOT_BIN}
    DEPENDS ${BOOT_SRC}
    COMMENT "Assembling bootloader"
)

# Compile kernel object
add_custom_command(
    OUTPUT ${KERNEL_O}
    COMMAND ${GCC_EXECUTABLE} -ffreestanding -nostdlib -m32 -fno-pic -fno-stack-protector -Wall -c ${KERNEL_SRC} -o ${KERNEL_O}
    DEPENDS ${KERNEL_SRC}
    COMMENT "Compiling kernel"
)

# Link kernel ELF
add_custom_command(
    OUTPUT ${KERNEL_ELF}
    COMMAND ${LD_EXECUTABLE} -T ${LINKER_SCRIPT} -o ${KERNEL_ELF} ${KERNEL_O}
    DEPENDS ${KERNEL_O} ${LINKER_SCRIPT}
    COMMENT "Linking kernel ELF"
)

# Extract raw binary from ELF
add_custom_command(
    OUTPUT ${KERNEL_BIN}
    COMMAND ${OBJCOPY_EXECUTABLE} -O binary ${KERNEL_ELF} ${KERNEL_BIN}
    DEPENDS ${KERNEL_ELF}
    COMMENT "Generating kernel binary"
)

# Create final disk image
add_custom_command(
    OUTPUT ${ORION_BIN}
    COMMAND ${CMAKE_COMMAND} -E cat ${BOOT_BIN} ${KERNEL_BIN} > ${ORION_BIN}
    DEPENDS ${BOOT_BIN} ${KERNEL_BIN}
    COMMENT "Creating orion.bin image"
)

# Top-level target
add_custom_target(orion ALL DEPENDS ${ORION_BIN})

# Run target
add_custom_target(run
    COMMAND qemu-system-x86_64 -drive format=raw,file=${ORION_BIN}
    DEPENDS orion
    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
)

# IDE indexing target for source editor features
add_executable(ide_indexing ${BOOT_SRC} ${KERNEL_SRC})
set_target_properties(ide_indexing PROPERTIES EXCLUDE_FROM_ALL TRUE)

# IDE-friendly targets for CLion
add_executable(kernel_dummy ${KERNEL_SRC})
set_target_properties(kernel_dummy PROPERTIES EXCLUDE_FROM_ALL TRUE)

add_custom_target(bootloader_dummy SOURCES ${BOOT_SRC})
set_target_properties(bootloader_dummy PROPERTIES EXCLUDE_FROM_ALL TRUE)
