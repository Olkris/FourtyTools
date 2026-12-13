VERSION		:= 2026-12-12 color errrrrr

SHELL		:= /bin/bash

SELF 		:= $(firstword $(MAKEFILE_LIST))
WATCH_TASKS	?= compile clear norminette
NAME		:= 42l

DIR 		?= .
FILE		?= $(DIR)/
SRCS 		?= $(wildcard $(DIR)/*.c)
TEST_DIR	?=

define PROMPT_TEST_DIR
TEST_DIR="$(TEST_DIR)"; \
[ -z "$$TEST_DIR" ] && printf "Testing suite directory: " && read -r TEST_DIR; \
[ -n "$$TEST_DIR" ]
endef

CFLAGS 		?= -Wall -Wextra -Werror -g -Wpointer-arith
NO_COMP 	:= -fsyntax-only
NULL_COMP 	:= -c -o /dev/null
MODE 		?= full


default: auto 


#############
### TASKS ###
#############

clear: FORCE
	@clear

c: compile
compile:
	@$(if $(wildcard $(DIR)/Makefile), \
		printf "\033[1;92m$(NAME): Using project's own Makefile:\033[0m\n" && \
		$(MAKE) --no-print-directory -C $(DIR), \
		printf "\033[1;33m$(NAME): No Makefile found, dry compiling single file:\033[0m\n" && \
		$(CC) $(CFLAGS) $(if $(filter fast,$(MODE)),$(NO_COMP),$(NULL_COMP)) $(SRCS) \
		)

n: norminette
norminette:
	@norminette $(FILE)
	@if ! OUTPUT=$$(norminette $(DIR) 2>&1); then \
		printf "\033[1;33mWarning: Other files still aren't respecting the norm:\033[0m\n"; \
		printf "%s\n" "$$OUTPUT" | grep -v ": OK!"; \
		exit 1; \
	fi

t: test
test:
	@$(PROMPT_TEST_DIR) && \
	make -C "$$TEST_DIR" $(patsubst ft_%.c,%,$(notdir $(FILE)))



#############
### MODES ###
#############

a: auto
auto:
	@inotifywait . -mr -e close_write -e moved_to --include '\.(c|h)$$' | while read -r DIR EVENT FILE; do \
		clear && make -f $(SELF) --no-print-directory $(WATCH_TASKS) DIR="$$DIR" FILE="$$DIR$$FILE"; \
	done

## Grand Test Auto
at: auto_test
auto_test:
	@$(PROMPT_TEST_DIR) && \
	$(MAKE) -f $(SELF) --no-print-directory WATCH_TASKS="compile clear norminette test" TEST_DIR="$$TEST_DIR"

r: review
review:
	@printf "\033[1;33m$(NAME): '$@' not implemented yet.\033[0m\n"



#############
### EXTRA ###
#############

REPO_URL 	:= https://raw.githubusercontent.com/Olkris/FourtyTools/refs/heads/main
SHARE_DIR	:= "$(HOME)/.local/share/42l"
BIN_DIR		:= "$(HOME)/.local/bin"

u: update
update:
	@printf "Current 42l version: $(VERSION)\n"
	@printf "\033[1;34mFetching latest 42l files from GitHub...\033[0m\n"
	@curl -fsSL -H "Cache-Control: no-cache" "$(REPO_URL)/42l.mk?t=$(date +%s)" -o "$(SHARE_DIR)/42l.mk"
	@curl -fsSL -H "Cache-Control: no-cache" "$(REPO_URL)/42l.sh?t=$(date +%s)" -o "$(BIN_DIR)/42l"
	@curl -fsSL -H "Cache-Control: no-cache" "$(REPO_URL)/42l.sh?t=$(date +%s)" -o "$(BIN_DIR)/ftl"
	@chmod +x "$(HOME)/.local/bin/42l"
	@chmod +x "$(HOME)/.local/bin/ftl"
	@printf "\033[1;32mDone!\033[0m\n"
	@printf "You are now running on version: " && make -f $(SELF) --no-print-directory version && printf "\n"

h: help
help:
	@printf "\033[1;33mAvailable targets:\033[0m\n"
	@echo
	@printf "    $(NAME) [a | auto]         : Launches watcher with compile + norminette. (DEFAULT)\n"
	@printf "    $(NAME) (at| auto_test)    : Launches watcher with compile + morminette + tests.\n"
	@echo
	@printf "    $(NAME) (c | compile)      : Compiles with local Makefile if available, dry compile if not.\n"
	@printf "    $(NAME) (n | norminette)   : Runs norminette.\n"
	@printf "    $(NAME) (t | test)         : Runs test suite.\n"
	@echo
	@printf "    $(NAME) (u | update)       : Fetches the latest version of 42l from GitHub.\n"
	@printf "    $(NAME) (h | help)         : Prints this help screen.\n"
	@printf "    $(NAME) (v | version)      : Prints version number.\n"
	@echo
	@printf "    $(NAME) colors             : Prints cool color ref sheet. 'colors_wide' variant available.\n"
	
v: version
version:
	@printf "$(VERSION)"



#############
###  FUN  ###
#############

colors:
	@for i in {0..255}; do printf "\e[48;5;%sm %03d \e[0m" "$$i" "$$i"; if ((i<16)); then (((i+1)%8==0)) && echo; elif ((i<232)); then (((i-15)%6==0)) && echo; else (((i-231)%8==0)) && echo; fi; ((i==15 || i==231)) && echo; done; true

colors_wide:
	@for i in {0..255}; do printf "\e[48;5;%sm %03d \e[0m" "$$i" "$$i"; if ((i<16)); then (((i+1)%8==0)) && echo; elif ((i<232)); then (((i-15)%36==0)) && echo; else (((i-231)%36==0)) && echo; fi; ((i==15 || i==231)) && echo; done; true



.PHONY: default  clear  c compile  n norminette  t test  a auto  at auto_test  r review  u update  h help  colors_wide colors_tall  FORCE
