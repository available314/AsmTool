#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

PROJECTS_DIR="projects"
TEMPLATE_DIR="projects/template"

show_help() {
    echo -e "${CYAN}Создание нового проекта для x86_64 ASM разработки${NC}"
    echo ""
    echo "Использование: ./scripts/new_project.sh [опции]"
    echo ""
    echo "Опции:"
    echo "  -n, --name <name>       Имя проекта (обязательно)"
    echo "  -t, --type <type>       Тип проекта: cpp, asm, mixed (по умолчанию: mixed)"
    echo "  -i, --interactive       Интерактивный режим"
    echo "  -h, --help              Показать эту справку"
    echo ""
    echo "Примеры:"
    echo "  ./scripts/new_project.sh -n my_project"
    echo "  ./scripts/new_project.sh -n my_project -t asm"
    echo "  ./scripts/new_project.sh -i"
}

create_cpp_template() {
    local PROJECT_DIR=$1
    local PROJECT_NAME=$2
    
    cat > "$PROJECT_DIR/main.cpp" << 'EOF'
#include <iostream>

int main() {
    int a = 10, b = 20, result = 0;

    asm volatile (
        "addl %%ebx, %%eax"
        : "=a" (result)
        : "a" (a), "b" (b)
    );

    std::cout << "Result: " << a << " + " << b << " = " << result << std::endl;
    
    return 0;
}
EOF
}

create_asm_template() {
    local PROJECT_DIR=$1
    local PROJECT_NAME=$2
    
    cat > "$PROJECT_DIR/main.cpp" << 'EOF'
#include <iostream>

extern "C" {
    void asm_function();
    int asm_add(int a, int b);
}

int main() {
    std::cout << "=== ASM Project ===" << std::endl;
    
    int result = asm_add(10, 20);
    std::cout << "asm_add(10, 20) = " << result << std::endl;
    
    asm_function();
    
    return 0;
}
EOF

    cat > "$PROJECT_DIR/functions.asm" << 'EOF'
section .text
    global asm_function
    global asm_add

asm_function:
    push rbp
    mov rbp, rsp
    pop rbp
    ret

asm_add:
    push rbp
    mov rbp, rsp
    mov eax, edi
    add eax, esi
    pop rbp
    ret
EOF
}

create_mixed_template() {
    local PROJECT_DIR=$1
    local PROJECT_NAME=$2
    
    cat > "$PROJECT_DIR/main.cpp" << 'EOF'
#include <iostream>
#include <vector>

extern "C" {
    float dot_product(const float* a, const float* b, size_t size);
    void normalize_vector(float* vec, size_t size);
}

int main() {
    std::cout << "=== Mixed C++/ASM Project ===" << std::endl;
    
    const size_t SIZE = 4;
    std::vector<float> a = {1.0f, 2.0f, 3.0f, 4.0f};
    std::vector<float> b = {5.0f, 6.0f, 7.0f, 8.0f};
    
    float result = dot_product(a.data(), b.data(), SIZE);
    std::cout << "Dot product: " << result << std::endl;
    
    std::vector<float> vec = {3.0f, 4.0f, 0.0f};
    normalize_vector(vec.data(), vec.size());
    
    std::cout << "Normalized vector: ";
    for (float v : vec) std::cout << v << " ";
    std::cout << std::endl;
    
    return 0;
}
EOF

    cat > "$PROJECT_DIR/vector_ops.asm" << 'EOF'
section .text
    global dot_product
    global normalize_vector

dot_product:
    push rbp
    mov rbp, rsp
    push rbx
    
    xorps xmm0, xmm0
    xor rcx, rcx
    
.loop:
    cmp rcx, rdx
    jge .done
    
    movss xmm1, [rdi + rcx*4]
    mulss xmm1, [rsi + rcx*4]
    addss xmm0, xmm1
    
    inc rcx
    jmp .loop
    
.done:
    pop rbx
    pop rbp
    ret

normalize_vector:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    
    xorps xmm0, xmm0
    xor rcx, rcx
    
.len_loop:
    cmp rcx, rsi
    jge .len_done
    
    movss xmm1, [rdi + rcx*4]
    mulss xmm1, xmm1
    addss xmm0, xmm1
    
    inc rcx
    jmp .len_loop
    
.len_done:
    sqrtss xmm0, xmm0
    
    xor rcx, rcx
    
.norm_loop:
    cmp rcx, rsi
    jge .norm_done
    
    movss xmm1, [rdi + rcx*4]
    divss xmm1, xmm0
    movss [rdi + rcx*4], xmm1
    
    inc rcx
    jmp .norm_loop
    
.norm_done:
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
EOF
}

create_readme() {
    local PROJECT_DIR=$1
    local PROJECT_NAME=$2
    local PROJECT_TYPE=$3
    
    cat > "$PROJECT_DIR/README.md" << EOF
# $PROJECT_NAME

## Description
$PROJECT_TYPE project for x86_64 architecture.

## Build & Run

### Using Docker (recommended)
\`\`\`bash
make run PROJECT=$PROJECT_NAME
make dump PROJECT=$PROJECT_NAME
make shell
\`\`\`

### Using CMake directly (in Docker)
\`\`\`bash
cd build
cmake ..
make
./program
\`\`\`

## Files
EOF

    if [ "$PROJECT_TYPE" = "asm" ] || [ "$PROJECT_TYPE" = "mixed" ]; then
        echo "- main.cpp - C++ wrapper" >> "$PROJECT_DIR/README.md"
        echo "- *.asm - Assembly source files" >> "$PROJECT_DIR/README.md"
    else
        echo "- main.cpp - Main source file with inline assembly" >> "$PROJECT_DIR/README.md"
    fi
    
    echo "- CMakeLists.txt - Build configuration" >> "$PROJECT_DIR/README.md"
    echo "- README.md - This file" >> "$PROJECT_DIR/README.md"
}

create_project() {
    local PROJECT_NAME=$1
    local PROJECT_TYPE=$2
    local PROJECT_DIR="$PROJECTS_DIR/$PROJECT_NAME"
    
    if [ -d "$PROJECT_DIR" ]; then
        echo -e "${RED}Ошибка: Проект '$PROJECT_NAME' уже существует${NC}"
        exit 1
    fi
    
    echo -e "${BLUE}=== Создание проекта: $PROJECT_NAME ===${NC}"
    echo -e "${YELLOW}Тип: $PROJECT_TYPE${NC}"
    echo ""
    
    mkdir -p "$PROJECT_DIR"
    
    cp "$TEMPLATE_DIR/CMakeLists.txt" "$PROJECT_DIR/"
    sed -i '' "s/PROJECT_NAME/$PROJECT_NAME/g" "$PROJECT_DIR/CMakeLists.txt"
    
    case $PROJECT_TYPE in
        cpp)
            create_cpp_template "$PROJECT_DIR" "$PROJECT_NAME"
            ;;
        asm)
            create_asm_template "$PROJECT_DIR" "$PROJECT_NAME"
            ;;
        mixed)
            create_mixed_template "$PROJECT_DIR" "$PROJECT_NAME"
            ;;
        *)
            echo -e "${RED}Неизвестный тип: $PROJECT_TYPE${NC}"
            exit 1
            ;;
    esac
    
    create_readme "$PROJECT_DIR" "$PROJECT_NAME" "$PROJECT_TYPE"
    
    mkdir -p "$PROJECT_DIR/build"
    
    echo ""
    echo -e "${GREEN}✅ Проект создан успешно!${NC}"
    echo ""
    echo -e "${CYAN}Структура проекта:${NC}"
    tree "$PROJECT_DIR" 2>/dev/null || find "$PROJECT_DIR" -type f | head -20
    echo ""
    echo -e "${CYAN}Запуск проекта:${NC}"
    echo -e "  ${GREEN}make run PROJECT=$PROJECT_NAME${NC}"
    echo ""
    echo -e "${CYAN}Полезные команды:${NC}"
    echo -e "  ${GREEN}make shell${NC}              - Войти в Docker контейнер"
    echo -e "  ${GREEN}make dump PROJECT=$PROJECT_NAME${NC} - Посмотреть ASM дамп"
    echo -e "  ${GREEN}cd $PROJECT_DIR && ls${NC}   - Перейти в проект"
}

interactive_mode() {
    echo -e "${CYAN}=== Интерактивное создание проекта ===${NC}"
    echo ""
    
    echo -n "Введите имя проекта: "
    read PROJECT_NAME
    
    if [ -z "$PROJECT_NAME" ]; then
        echo -e "${RED}Ошибка: имя проекта не может быть пустым${NC}"
        exit 1
    fi
    
    echo ""
    echo -e "${YELLOW}Выберите тип проекта:${NC}"
    echo "  1) cpp    - Только C++ с inline assembly"
    echo "  2) asm    - C++ wrapper + отдельные .asm файлы"
    echo "  3) mixed  - C++ + ASM с векторными операциями"
    echo ""
    echo -n "Выбор [1-3]: "
    read TYPE_CHOICE
    
    case $TYPE_CHOICE in
        1) PROJECT_TYPE="cpp" ;;
        2) PROJECT_TYPE="asm" ;;
        3|*) PROJECT_TYPE="mixed" ;;
    esac
    
    echo ""
    echo -e "${YELLOW}Создать проект '$PROJECT_NAME' (тип: $PROJECT_TYPE)?${NC}"
    echo -n "Подтвердить [y/N]: "
    read CONFIRM
    
    if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
        create_project "$PROJECT_NAME" "$PROJECT_TYPE"
    else
        echo -e "${YELLOW}Отменено${NC}"
        exit 0
    fi
}

PROJECT_NAME=""
PROJECT_TYPE="mixed"
INTERACTIVE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--name)
            PROJECT_NAME="$2"
            shift 2
            ;;
        -t|--type)
            PROJECT_TYPE="$2"
            shift 2
            ;;
        -i|--interactive)
            INTERACTIVE=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}Неизвестная опция: $1${NC}"
            show_help
            exit 1
            ;;
    esac
done

if [ "$INTERACTIVE" = true ]; then
    interactive_mode
elif [ -n "$PROJECT_NAME" ]; then
    create_project "$PROJECT_NAME" "$PROJECT_TYPE"
else
    echo -e "${RED}Ошибка: не указано имя проекта${NC}"
    echo ""
    show_help
    exit 1
fi
