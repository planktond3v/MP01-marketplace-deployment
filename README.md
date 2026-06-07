# Marketplace Application

A simplified marketplace (Shopee/Tokopedia-style) split into **two independently deployable repositories**:

| Repository                                  | Stack                                   |
|---------------------------------------------|-----------------------------------------|
| [`marketplace-frontend`](./marketplace-frontend) | Vue 3 · Vite · Pinia · Vue Router · Axios · TailwindCSS |
| [`marketplace-backend`](./marketplace-backend)   | Go · Gin · GORM · MySQL · JWT (Clean Architecture)      |

> Each folder is its own repo (own `.github/workflows`, `Dockerfile`,
> `sonar-project.properties`, `Makefile`, `README`). This root directory only
> provides cross-cutting orchestration (`docker-compose.yml`, root `Makefile`,
> the Postman collection) for running everything together.

## Features

**Customer:** product catalog, search, product detail, add to cart, cart
management, checkout, QRIS payment page, payment success, order history.

**Admin:** login, dashboard, product CRUD, order management, order status updates.

## Architecture

```
┌──────────────┐      HTTP/JSON      ┌──────────────┐      GORM       ┌─────────┐
│   Frontend   │  ───────────────▶   │   Backend    │  ───────────▶   │  MySQL  │
│  Vue 3 SPA   │   /api (JWT auth)   │  Gin + Clean │                 │   8.0   │
│  Nginx :80   │                     │   Arch :8080 │                 │  :3306  │
└──────────────┘                     └──────────────┘                 └─────────┘
```

Backend layering (Clean Architecture):
`delivery/http → usecase → domain ← repository`, with `config`, `middleware`
and `utils` as supporting packages.

## Quick Start (Docker Compose)

The fastest way to run the whole stack:

```bash
cp .env.example .env        # optional: customize secrets
make up                     # or: docker compose up -d --build
```

| Service   | URL                        |
|-----------|----------------------------|
| Frontend  | http://localhost:8081      |
| Backend   | http://localhost:8080      |
| MySQL     | localhost:3306             |

The MySQL container auto-loads `marketplace-backend/migrations/*.sql`
(schema + seed). Stop with `make down` (or `make clean` to drop volumes).

### Seed accounts

| Role     | Email                        | Password     |
|----------|------------------------------|--------------|
| Admin    | admin@marketplace.local      | Admin123!    |
| Customer | customer1@marketplace.local  | Customer123! |
| Customer | customer2@marketplace.local  | Customer123! |

Demo data (3 users + 20 products) is auto-seeded on first backend boot. To also
generate dummy orders run the seeder: `make -C marketplace-backend seed`.

Admin panel: http://localhost:8081/admin/login

## Local Development (without Docker)

**Backend** (needs Go 1.22 + MySQL):
```bash
cd marketplace-backend
cp .env.example .env
make run        # :8080
```

**Frontend** (needs Node 20):
```bash
cd marketplace-frontend
npm install
npm run dev     # :5173 (proxies /api to :8080)
```

## Testing & Coverage

Both suites enforce **≥ 80%** coverage.

```bash
make test                 # runs both suites
# or individually:
make -C marketplace-backend coverage     # Go: ~82%
make -C marketplace-frontend coverage    # Vue: ~97%
```

| Suite              | Tooling                         | Coverage report          |
|--------------------|---------------------------------|--------------------------|
| Backend unit       | `testing` + `testify`           | `coverage.out` / `.html` |
| Backend integration| `httptest` (full router)        | included above           |
| Frontend           | Vitest + Vue Test Utils         | `coverage/lcov.info`     |

## API

- Full reference: [`marketplace-backend/API.md`](./marketplace-backend/API.md)
- Postman collection: [`Marketplace.postman_collection.json`](./Marketplace.postman_collection.json)
  (import, set `base_url`, run *Login (Admin)* to auto-capture the token).

## CI/CD

Each repo ships a GitHub Actions pipeline:

- **Frontend** `.github/workflows/frontend-ci.yml`: checkout → node → install → lint → test → coverage → build → SonarQube.
- **Backend** `.github/workflows/backend-ci.yml`: checkout → go → mod tidy → golangci-lint → test → coverage (80% gate) → build → SonarQube.

## SonarQube Quality Gate

Each repo has a `sonar-project.properties`. Target gate:

- Coverage > 80%
- Bugs = 0
- Vulnerabilities = 0
- Code Smells < 5

## Security

- JWT authentication with role-based access (admin/customer)
- Passwords hashed with bcrypt
- Request validation via `go-playground/validator`
- CORS middleware (origin configurable per environment)
- SQL-injection-safe access (GORM parameterized queries only)
- Secrets via environment variables / `.env` (never committed)

## Repository Layout

```
01-marketplace/
├── docker-compose.yml                 # frontend + backend + mysql
├── Makefile                           # root orchestration
├── Marketplace.postman_collection.json
├── .env.example
├── marketplace-frontend/              # → repo 1
└── marketplace-backend/               # → repo 2
```
# MP01-marketplace-deployment
