# x86_64 ASM Development Environment

Окружение для разработки проектов на C/C++ с использованием ассемблерных вставок и отдельных ASM файлов для архитектуры x86_64.

## 🚀 Быстрый старт

### 1. Сборка Docker образа
```bash
make build-image
```

### 2. Запуск существующего проекта
```bash
make run PROJECT=test_asm
```

### 3. Создание нового проекта
```bash
# Интерактивный режим
./scripts/new_project.sh -i

# Быстрое создание
make new NAME=my_project TYPE=cpp
```

## 📋 Команды Makefile

| Команда | Описание |
|---------|----------|
| `make run PROJECT=<name>` | Собрать и запустить проект |
| `make new NAME=<name> [TYPE=cpp\|asm\|mixed]` | Создать новый проект |
| `make shell` | Войти в Docker контейнер |
| `make dump PROJECT=<name>` | Посмотреть ASM дамп бинарника |
| `make build-image` | Пересобрать Docker образ |
| `make list` | Показать список проектов |
| `make help` | Показать справку |

## 🛠️ Скрипты

### scripts/new_project.sh
Интерактивный скрипт для создания новых проектов.

**Опции:**
- `-n, --name <name>` — Имя проекта
- `-t, --type <type>` — Тип проекта: `cpp`, `asm`, `mixed` (по умолчанию: `mixed`)
- `-i, --interactive` — Интерактивный режим
- `-h, --help` — Показать справку

**Примеры:**
```bash
# Интерактивный режим
./scripts/new_project.sh -i

# Создать C++ проект с inline assembly
./scripts/new_project.sh -n myapp -t cpp

# Создать проект с отдельными ASM файлами
./scripts/new_project.sh -n vector_lib -t asm

# Создать смешанный проект (C++ + ASM)
./scripts/new_project.sh -n simd_ops -t mixed
```

## 📁 Структура проекта

```
test_asm/
├── Dockerfile              # Образ Docker с инструментами
├── docker-compose.yml      # Docker Compose конфигурация
├── Makefile                # Основной Makefile
├── CMakeLists.txt          # Корневой CMake
├── scripts/
│   ├── new_project.sh      # Скрипт создания проектов
│   ├── build.sh            # Скрипт сборки
│   └── run.sh              # Скрипт запуска
├── projects/
│   ├── template/           # Шаблон для новых проектов
│   ├── test_asm/           # Тестовый проект с векторными операциями
│   ├── example1/           # Пример с inline assembly
│   └── <новый проект>/     # Ваши проекты
└── build/                  # Кэш сборки
```

## 🔧 Типы проектов

### 1. C++ (cpp)
Только C++ с inline assembly вставками.

**Шаблон main.cpp:**
```cpp
#include <iostream>

int main() {
    int a = 10, b = 20, result = 0;
    
    asm volatile (
        "addl %%ebx, %%eax"
        : "=a" (result)
        : "a" (a), "b" (b)
    );
    
    std::cout << "Result: " << result << std::endl;
    return 0;
}
```

### 2. ASM (asm)
C++ wrapper + отдельные .asm файлы.

**Структура:**
- `main.cpp` — C++ код с объявлением extern "C" функций
- `functions.asm` — ASM реализации функций

### 3. Mixed (mixed)
C++ + ASM с векторными операциями (SSE/AVX).

**Структура:**
- `main.cpp` — C++ код с тестами
- `vector_ops.asm` — ASM функции для работы с векторами

## 🐳 Docker

### Образ включает:
- Ubuntu 22.04
- GCC/G++ 11
- CMake 3.22
- NASM (асемблер)
- GDB (отладчик)
- Valgrind (профилировщик)
- Vim, Nano, Tree

### Запуск в Docker
```bash
# Интерактивная оболочка
make shell

# Запуск конкретного проекта
make run PROJECT=my_project

# Просмотр ASM дампа
make dump PROJECT=my_project
```

## 🔍 Отладка

### GDB в Docker
```bash
make shell
cd projects/my_project/build
gdb ./program
```

### Просмотр ASM дампа
```bash
make dump PROJECT=my_project
```

### Valgrind
```bash
make shell
cd projects/my_project/build
valgrind --leak-check=full ./program
```

## 📝 Примеры использования

### Пример 1: Inline assembly
```cpp
int add(int a, int b) {
    int result;
    asm volatile (
        "addl %%ebx, %%eax"
        : "=a" (result)
        : "a" (a), "b" (b)
    );
    return result;
}
```

### Пример 2: Отдельная ASM функция
```asm
; functions.asm
section .text
global asm_add

asm_add:
    push rbp
    mov rbp, rsp
    mov eax, edi
    add eax, esi
    pop rbp
    ret
```

```cpp
// main.cpp
extern "C" int asm_add(int a, int b);

int main() {
    int result = asm_add(10, 20);
    std::cout << "Result: " << result << std::endl;
    return 0;
}
```

## ⚙️ CMakeLists.txt шаблон

Все проекты используют стандартный CMakeLists.txt:

```cmake
cmake_minimum_required(VERSION 3.16)
project(PROJECT_NAME)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O0 -g")

# Находим C++ и ASM файлы
file(GLOB CPP_SOURCES *.cpp)
file(GLOB ASM_SOURCES *.asm)

# Компилируем .asm файлы через NASM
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

# Создаем исполняемый файл
add_executable(program ${CPP_SOURCES} ${ASM_OBJECTS})
target_link_options(program PRIVATE -no-pie)
```

## 🎯 Соглашения

- **Именование проектов**: lowercase с подчеркиваниями (my_project)
- **ASM синтаксис**: Intel (NASM)
- **Вызов функций**: System V AMD64 ABI
- **Формат объектов**: ELF64

## 📚 Полезные ресурсы

- [System V AMD64 ABI](https://refspecs.linuxfoundation.org/elf/x86_64-abi-0.99.pdf)
- [NASM Documentation](https://www.nasm.us/doc/)
- [GCC Inline Assembly](https://www.ibiblio.org/gferg/ldp/GCC-Inline-Assembly-HOWTO.html)
- [Intel Intrinsics Guide](https://www.intel.com/content/www/us/en/docs/intrinsics-guide/)
