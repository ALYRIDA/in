NAME		= inception

DATA_DIR	= /home/aareslan/data
WP_DATA		= $(DATA_DIR)/wordpress
DB_DATA		= $(DATA_DIR)/mariadb

COMPOSE		= docker compose -f srcs/docker-compose.yml --env-file srcs/.env

all: setup $(NAME)

setup:
	@mkdir -p $(WP_DATA) $(DB_DATA)

$(NAME):
	@$(COMPOSE) up -d --build

down:
	@$(COMPOSE) down

stop:
	@$(COMPOSE) stop

start:
	@$(COMPOSE) start

re: fclean all

clean: down
	@docker system prune -af
	@docker volume rm $$(docker volume ls -q) 2>/dev/null || true

fclean: clean
	@sudo rm -rf $(DATA_DIR)

logs:
	@$(COMPOSE) logs -f

ps:
	@$(COMPOSE) ps

.PHONY: all setup down stop start re clean fclean logs ps
