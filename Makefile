.PHONY: up down logs ps backup
up:
	docker compose up -d
down:
	docker compose down
logs:
	docker compose logs -f
ps:
	docker compose ps
