cmake_minimum_required(VERSION 3.16)
project(AsmProjects)

# Если указан проект для сборки
if(NOT PROJECT_NAME)
    message(FATAL_ERROR "Please specify PROJECT_NAME")
endif()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Настройки для ассемблера
enable_language(ASM)
set(CMAKE_ASM_COMPILER nasm)
set(CMAKE_ASM_FLAGS "-f elf64")

# Тип сборки
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE "Debug" CACHE STRING "Build type" FORCE)
endif()

# Настройки компилятора
if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    add_compile_options(-Wall -Wextra -Wpedantic)
    
    if(CMAKE_BUILD_TYPE STREQUAL "Debug")
        add_compile_options(-g -O0)
    elseif(CMAKE_BUILD_TYPE STREQUAL "Release")
        add_compile_options(-O3 -DNDEBUG)
    endif()
endif()

# Проверяем существование проекта
set(PROJECT_DIR ${CMAKE_SOURCE_DIR}/projects/${PROJECT_NAME})
if(NOT EXISTS ${PROJECT_DIR})
    message(FATAL_ERROR "Project '${PROJECT_NAME}' not found in projects/")
endif()

# Добавляем поддиректорию проекта
add_subdirectory(projects/${PROJECT_NAME} ${CMAKE_BINARY_DIR}/${PROJECT_NAME})

message(STATUS "========================================")
message(STATUS "Building project: ${PROJECT_NAME}")
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "Project directory: ${PROJECT_DIR}")
message(STATUS "========================================")
