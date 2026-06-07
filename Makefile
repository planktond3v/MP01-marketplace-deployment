.PHONY: up down build logs ps restart clean test backend-test frontend-test

# Root orchestration for the full stack (frontend + backend + mysql).

up:
	docker compose up -d --build

down:
	docker compose down

build:
	docker compose build

logs:
	docker compose logs -f

ps:
	docker compose ps

restart:
	docker compose restart

clean:
	docker compose down -v

# Run both test suites locally (requires Go + Node).
test: backend-test frontend-test

backend-test:
	$(MAKE) -C marketplace-backend coverage

frontend-test:
	$(MAKE) -C marketplace-frontend coverage
