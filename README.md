# RV Marketplace API

A RESTful API built in Ruby on Rails (API mode) for a two-sided RV rental marketplace. RV owners can list their vehicles; hirers can browse listings and request bookings.

## Tech stack

- Ruby 3.2 / Rails 8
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

> **Note:** The Docker setup runs in development mode for simplicity, which means no `RAILS_MASTER_KEY` or `SECRET_KEY_BASE` is required. Switching to production mode would require one of those to be set.

## Getting started locally

**Prerequisites:** Ruby 3.2, PostgreSQL

```bash
bundle install
rails db:create db:migrate db:seed
rails server
```

## Running the test suite

```bash
bundle exec rspec
```

To regenerate the OpenAPI documentation after changing integration specs:

```bash
bundle exec rails rswag:specs:swaggerize
```

## API documentation

Once the app is running, the Swagger UI is available at:

http://localhost:3000/api-docs
