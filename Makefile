IMAGE_NAME   = asm_dev_env
PROJECTS_DIR = projects
PLATFORM     = --platform linux/amd64

DOCKER_RUN = docker run $(PLATFORM) --rm -i \
             -v "$(shell pwd):/workspace" \
             --cap-add=SYS_PTRACE --security-opt seccomp=unconfined \
             $(IMAGE_NAME)

.PHONY: list new run shell build-image dump help

help:
	@echo "Использование:"
	@echo "  make run PROJECT=name      - Собрать и запустить проект"
	@echo "  make dump PROJECT=name     - Посмотреть ассемблерный дамп бинарника"
	@echo "  make shell                 - Зайти в контейнер"
	@echo "  make new NAME=name - Создать новый проект"

build-image:
	docker build $(PLATFORM) -t $(IMAGE_NAME) .

list:
	@echo "Доступные проекты:"
	@ls -1 $(PROJECTS_DIR) 2>/dev/null

run: build-image
	@if [ -z "$(PROJECT)" ]; then echo "Ошибка: укажите PROJECT=..."; exit 1; fi
	@echo "--- Запуск $(PROJECT) [x86_64] ---"
	@$(DOCKER_RUN) bash -c "cd $(PROJECTS_DIR)/$(PROJECT) && \
		if [ -f Makefile ]; then \
			make $(if $(VERBOSE),VERBOSE=1) && (./$(PROJECT) || ./main); \
		elif [ -f CMakeLists.txt ]; then \
			mkdir -p build && cd build && \
			cmake .. -DCMAKE_BUILD_TYPE=Release && \
			make && \
			./program; \
		elif [ -f main.asm ]; then \
			nasm -f elf64 main.asm -o main.o && ld main.o -o main && ./main; \
		else \
			echo 'Ошибка: Не найден Makefile, CMakeLists.txt или main.asm'; \
		fi"

dump:
	@if [ -z "$(PROJECT)" ]; then echo "Ошибка: укажите PROJECT=..."; exit 1; fi
	@$(DOCKER_RUN) bash -c "cd $(PROJECTS_DIR)/$(PROJECT)/build 2>/dev/null || cd $(PROJECTS_DIR)/$(PROJECT); \
		TARGET=\$$(ls -S | grep -v '\.' | head -n 1); \
		if [ -f \"\$$TARGET\" ]; then \
			objdump -d -M intel \"\$$TARGET\" | less; \
		else \
			echo 'Бинарник не найден. Сначала запустите make run PROJECT=$(PROJECT)'; \
		fi"

shell: build-image
	@$(DOCKER_RUN) -t /bin/bash

new:
	@if [ -z "$(NAME)" ]; then \
		echo "Ошибка: укажите NAME=..."; \
		echo "Использование: make new NAME=<project_name> [TYPE=cpp|asm|mixed]"; \
		exit 1; \
	fi
	@./scripts/new_project.sh -n $(NAME) -t $(or $(TYPE),mixed)
