COMPOSE := docker compose --env-file srcs/.env -f srcs/docker-compose.yml
INCEPTION_DATA_DIR ?= $(HOME)/data
export INCEPTION_DATA_DIR

SECRET_FILES := db_password db_root_password wp_admin_password wp_user_password

all: prepare
	$(COMPOSE) up --build

prepare:
	@test -f srcs/.env || { echo "Copy srcs/.env.example to srcs/.env first."; exit 1; }
	@for secret in $(SECRET_FILES); do \
		test -s "secrets/$$secret.txt" || { echo "Create secrets/$$secret.txt before starting."; exit 1; }; \
	done
	mkdir -p "$(INCEPTION_DATA_DIR)/db" "$(INCEPTION_DATA_DIR)/wordpress"

check:
	$(COMPOSE) config --quiet
	$(COMPOSE) --profile "*" config --quiet

build:
	$(COMPOSE) build

up: prepare
	$(COMPOSE) up --build -d

down:
	$(COMPOSE) --profile "*" down

logs:
	$(COMPOSE) logs -f

restart:
	@test -n "$(SERVICE)" || { echo "Usage: make restart SERVICE=<service>"; exit 1; }
	$(COMPOSE) restart "$(SERVICE)"

clean: down

fclean:
	$(COMPOSE) --profile "*" down --rmi all

reset-volumes:
	$(COMPOSE) --profile "*" down --volumes

re: down
	$(MAKE) up

help:
	@echo "Targets: all up down check build logs restart clean fclean reset-volumes re"

.PHONY: all prepare check build up down logs restart clean fclean reset-volumes re help
