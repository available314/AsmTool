cmake_minimum_required(VERSION 3.16)
project(inline_asm_x64)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O0 -g")

file(GLOB CPP_SOURCES *.cpp)
file(GLOB ASM_SOURCES *.asm)

set(ASM_OBJECTS "")
foreach(ASM_FILE ${ASM_SOURCES})
    get_filename_component(ASM_NAME ${ASM_FILE} NAME_WE)
    set(ASM_OBJ "${CMAKE_BINARY_DIR}/${ASM_NAME}.o")
    
    add_custom_command(
        OUTPUT ${ASM_OBJ}
        COMMAND nasm -f elf64 ${ASM_FILE} -o ${ASM_OBJ}
        DEPENDS ${ASM_FILE}
        COMMENT "Assembling ${ASM_FILE}"
    )
    list(APPEND ASM_OBJECTS ${ASM_OBJ})
endforeach()

add_executable(program ${CPP_SOURCES} ${ASM_OBJECTS})
target_link_options(program PRIVATE -no-pie)
