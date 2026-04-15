# RV Marketplace API

A RESTful API built in Ruby on Rails (API mode) for a two-sided RV rental marketplace. RV owners can list their vehicles; hirers can browse listings and request bookings.

## Tech stack

- Ruby 3.3 / Rails 8
- PostgreSQL
- jsonapi-serializer
- RSpec + FactoryBot + Shoulda-Matchers
- Rswag (OpenAPI docs)
- Docker + docker-compose

## Getting started with Docker

The easiest way to run the app. The database is created, migrated, and seeded automatically on startup.

```bash
cp .env.example .env
docker-compose build
docker-compose up
```

The app will be available at http://localhost:3000.

Seed data includes four users (alice, bob, cara, dan — all `@example.com`), seven RV listings, bookings in all three statuses, and a sample message thread.

> **Note:** The Docker setup runs in development mode. For production, set `RAILS_MASTER_KEY` in `.env`.

## Getting started locally

**Prerequisites:** Ruby 3.3, Bundler 2+, PostgreSQL

```bash
bundle install
rails db:create db:migrate db:seed
rails server
```

## Running the test suite

With Docker:
```bash
docker compose exec -e RAILS_ENV=test app bundle exec rspec
```

Locally:
```bash
bundle exec rspec
```

To regenerate the OpenAPI documentation after changing integration specs:

```bash
bundle exec rails rswag:specs:swaggerize
```

## Frontend

A single-page frontend is available at http://localhost:3000 — it fetches the listings on load and renders them as a responsive card grid.

## API documentation

Once the app is running, the Swagger UI is available at:

http://localhost:3000/api-docs
