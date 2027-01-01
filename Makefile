.PHONY: up down restart logs ps build backup
up:
	docker compose up -d --build
down:
	docker compose down
restart:
	docker compose restart
build:
	docker compose build --no-cache
logs:
	docker compose logs -f --tail=150
ps:
	docker compose ps
backup:
	@mkdir -p backups
	docker compose exec -T db sh -c 'mariadb-dump -uroot -p"$$MARIADB_ROOT_PASSWORD" "$$MARIADB_DATABASE"' > backups/shahnameh-$$(date +%Y%m%d-%H%M%S).sql
