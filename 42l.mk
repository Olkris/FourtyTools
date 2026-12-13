VERSION		:= 2026-12-13

SELF 		:= $(firstword $(MAKEFILE_LIST))
WATCH_TASKS	?= compile clear norminette
NAME		:= 42l

DIR 		?= .
FILE		?= $(DIR)/
SRCS 		?= $(wildcard $(DIR)/*.c)
TEST_DIR	?=

CFLAGS 		?= -Wall -Wextra -Werror -g -Wpointer-arith
NO_COMP 	:= -fsyntax-only
NULL_COMP 	:= -c -o /dev/null
MODE 		?= full


default: sentinel 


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
	make -C $(TEST_DIR) $(patsubst ft_%.c,%,$(notdir $(FILE)))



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
	@printf "Testing suite directory: " && read -r TEST_DIR && \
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
	@curl -fsSL "$(REPO_URL)/42l.mk" -o "$(SHARE_DIR)/42l.mk"
	@curl -fsSL "$(REPO_URL)/42l.sh" -o "$(BIN_DIR)/42l"
	@curl -fsSL "$(REPO_URL)/42l.sh" -o "$(BIN_DIR)/ftl"
	@chmod +x "$(HOME)/.local/bin/42l"
	@chmod +x "$(HOME)/.local/bin/ftl"
	@printf "\033[1;32mDone!\033[0m\n"
	@printf "You are now running on version: " && make -f $(SELF) --no-print-directory version && printf "\n"

h: help
help:
	@printf "\033[1;33m$(NAME): '$@' not implemented yet.\033[0m\n"

v: version
version:
	@printf "$(VERSION)"

.PHONY: default  clear  c compile  n norminette  t test  a auto  at auto_test  r review  u update  h help  FORCE
