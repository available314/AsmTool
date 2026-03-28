#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

show_help() {
    echo "Использование: ./build.sh [опции] <файл>"
    echo ""
    echo "Опции:"
    echo "  -o <файл>      Выходной файл (по умолчанию: a.out)"
    echo "  -c             Только компиляция (без линковки)"
    echo "  -O[0-3]       Уровень оптимизации"
    echo "  -g             Добавить отладочную информацию"
    echo "  -static        Статическая линковка"
    echo "  -asm           Компилировать как ассемблер (NASM)"
    echo "  -help          Показать эту справку"
    echo ""
    echo "Примеры:"
    echo "  ./build.sh main.cpp"
    echo "  ./build.sh -o program -O2 main.cpp"
    echo "  ./build.sh -asm hello.asm"
}

OUTPUT="a.out"
OPTIONS=""
LANG="cpp"
ONLY_COMPILE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -o)
            OUTPUT="$2"
            shift 2
            ;;
        -c)
            ONLY_COMPILE=true
            shift
            ;;
        -O*)
            OPTIONS="$OPTIONS $1"
            shift
            ;;
        -g)
            OPTIONS="$OPTIONS -g"
            shift
            ;;
        -static)
            OPTIONS="$OPTIONS -static"
            shift
            ;;
        -asm)
            LANG="asm"
            shift
            ;;
        -help)
            show_help
            exit 0
            ;;
        *)
            INPUT="$1"
            shift
            ;;
    esac
done

if [ -z "$INPUT" ]; then
    echo -e "${RED}Ошибка: не указан входной файл${NC}"
    show_help
    exit 1
fi

if [ ! -f "$INPUT" ]; then
    echo -e "${RED}Ошибка: файл '$INPUT' не найден${NC}"
    exit 1
fi

mkdir -p build

echo -e "${GREEN}Компиляция $INPUT...${NC}"

if [ "$LANG" = "asm" ]; then
    if [ "$ONLY_COMPILE" = true ]; then
        nasm -f elf64 "$INPUT" -o "build/${INPUT%.asm}.o"
        echo -e "${GREEN}Создан объектный файл: build/${INPUT%.asm}.o${NC}"
    else
        nasm -f elf64 "$INPUT" -o "build/${INPUT%.asm}.o"
        gcc "build/${INPUT%.asm}.o" -no-pie -o "$OUTPUT"
        echo -e "${GREEN}Создан исполняемый файл: $OUTPUT${NC}"
    fi
else
    if [ "$ONLY_COMPILE" = true ]; then
        g++ $OPTIONS -c "$INPUT" -o "build/$(basename "$INPUT").o"
        echo -e "${GREEN}Создан объектный файл: build/$(basename "$INPUT").o${NC}"
    else
        g++ $OPTIONS "$INPUT" -o "$OUTPUT"
        echo -e "${GREEN}Создан исполняемый файл: $OUTPUT${NC}"
    fi
fi

if [ "$ONLY_COMPILE" = false ] && [ -f "$OUTPUT" ]; then
    chmod +x "$OUTPUT"
    echo -e "${YELLOW}Запустите: ./$OUTPUT${NC}"
fi
