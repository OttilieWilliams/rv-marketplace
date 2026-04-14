# CLAUDE.md — RV Marketplace API

## Project overview

A RESTful API built in Ruby on Rails (API mode) for a two-sided RV rental
marketplace. RV owners can list their vehicles; hirers can browse listings,
send messages, and request bookings.

This is a technical test submission. The goal is clean, readable, idiomatic
Rails code. Do not add features, abstractions, or gems beyond what is
specified here.

---

## Tech stack

- Ruby on Rails 8, API mode
- PostgreSQL
- has_secure_token for authentication (no Devise, no JWT gems)
- jsonapi-serializer for response serialization
- RSpec + FactoryBot + Shoulda-Matchers for testing
- Rswag for API documentation (generated from request specs)
- Docker + docker-compose for containerisation
- A single index.html frontend (Tailwind CDN, no build step)

---

## Scope rules — read before writing any code

- Do not add pagination, soft deletes, or background jobs
- Do not add admin roles or role management beyond owner/hirer distinction
- Do not add file uploads, image handling, or Active Storage
- Do not add email sending or Action Mailer
- Do not add service objects unless a model method exceeds ~15 lines
- Do not write view specs, routing specs, or helper specs
- Keep controllers thin — no business logic in controllers
- One serializer per model, no nested serializer complexity

---

## Authentication

Use Rails' built-in `has_secure_token :api_token` on the User model.

### Endpoints

POST /auth/register  — create account, returns token
POST /auth/login     — authenticate, returns token

### Request format

All protected endpoints require:
  Authorization: Bearer <token>

### ApplicationController

```ruby
def authenticate_user!
  token = request.headers["Authorization"]&.split(" ")&.last
  @current_user = User.find_by(api_token: token)
  render json: { error: "Unauthorized" }, status: :unauthorized unless @current_user
end
```

Set `before_action :authenticate_user!` in ApplicationController and skip it
only for auth endpoints and the public listings endpoints (index, show).

---

## Rate limiting

Rails 8 ships with built-in rate limiting via `rate_limit`, backed by Solid
Cache which is enabled by default. No additional gems or config are needed.

Apply rate limiting to the login endpoint only:

```ruby
class AuthController < ApplicationController
  rate_limit to: 10, within: 1.minute, only: [:login]
end
```

Do not add rate limiting to any other endpoints.

---

## Models

### User
- name: string, presence validated
- email: string, presence + uniqueness validated
- api_token: string (via has_secure_token)
- has_many :rv_listings, foreign_key: :owner_id
- has_many :bookings, foreign_key: :hirer_id
- has_many :messages

### RVListing
- title: string, presence validated
- description: text, presence validated
- location: string, presence validated
- price_per_day: decimal, presence + numericality (> 0) validated
- belongs_to :owner, class_name: "User"
- has_many :bookings, dependent: :destroy
- has_many :messages, dependent: :destroy

### Booking
- start_date: date, presence validated
- end_date: date, presence validated
- status: string, default: "pending", inclusion in %w[pending confirmed rejected]
- Custom validation: end_date must be after start_date
- belongs_to :hirer, class_name: "User"
- belongs_to :rv_listing
- Scope: :for_user(user) — returns bookings where hirer or listing owner is user

### Message
- content: text, presence validated
- belongs_to :user
- belongs_to :rv_listing

---

## Seed data

Populate db/seeds.rb to give reviewers working data immediately on setup.

Use find_or_create_by on email so seeds can be run multiple times safely:

```ruby
alice = User.find_or_create_by(email: "alice@example.com") { |u| u.name = "Alice Nguyen" }
bob   = User.find_or_create_by(email: "bob@example.com")   { |u| u.name = "Bob Okafor" }
cara  = User.find_or_create_by(email: "cara@example.com")  { |u| u.name = "Cara Schmidt" }
dan   = User.find_or_create_by(email: "dan@example.com")   { |u| u.name = "Dan Reyes" }
```

Create 6–8 RV listings spread across alice and bob as owners, with varied
titles, locations, and price_per_day values.

Create bookings in all three statuses so the status logic is immediately
visible to a reviewer:
- One pending booking (cara hiring from alice)
- One confirmed booking (dan hiring from bob)
- One rejected booking (cara hiring from bob)

Create 2–3 messages on one listing, alternating between owner and hirer,
so the messaging thread is readable.

Do not use FactoryBot in seeds. Seeds use the model layer directly.

---

## API endpoints

All responses are JSON. All endpoints except auth and listings#index/show
require Bearer token.

### Auth
POST   /auth/register
POST   /auth/login

### Listings
GET    /listings            — public, no auth required
GET    /listings/:id        — public, no auth required
POST   /listings            — auth required; sets owner to current_user
PATCH  /listings/:id        — auth required; owner only
DELETE /listings/:id        — auth required; owner only

### Bookings
POST   /listings/:listing_id/bookings   — auth required; hirer must not be owner
GET    /bookings                        — auth required; returns bookings for current_user
PATCH  /bookings/:id/confirm            — auth required; listing owner only
PATCH  /bookings/:id/reject             — auth required; listing owner only

### Messages
POST   /listings/:listing_id/messages   — auth required
GET    /listings/:listing_id/messages   — auth required

---

## Query hygiene — avoid N+1 queries

Whenever an index action renders records with associations, use includes to
load those associations in a single additional query rather than one query
per record.

```ruby
# Correct — 2 queries total regardless of record count
RVListing.includes(:owner).all

# Wrong — 1 + N queries (one extra per listing to fetch each owner)
RVListing.all
```

Apply this rule consistently:

- ListingsController#index  → includes(:owner)
- BookingsController#index  → includes(:rv_listing, :hirer)
- MessagesController#index  → includes(:user)

Additionally, add HTTP cache headers to the public listings index endpoint
to signal caching awareness:

```ruby
def index
  @listings = RVListing.includes(:owner).all
  expires_in 5.minutes, public: true
  render ...
end
```

---

## Serializers

Use jsonapi-serializer. One serializer per model.

```ruby
class RVListingSerializer
  include JSONAPI::Serializer
  attributes :title, :description, :location, :price_per_day
  belongs_to :owner, serializer: UserSerializer
end
```

Serializers to create:
- UserSerializer — id, name, email (never expose api_token)
- RVListingSerializer — all fields, belongs_to owner
- BookingSerializer — all fields, belongs_to hirer, belongs_to rv_listing
- MessageSerializer — id, content, created_at, belongs_to user

---

## Authorization logic

Centralise guards in the relevant controller using before_action:

```ruby
def require_listing_owner!
  render json: { error: "Forbidden" }, status: :forbidden unless @listing.owner == @current_user
end

def require_not_owner!
  render json: { error: "Forbidden" }, status: :forbidden if @listing.owner == @current_user
end
```

Do not use a separate authorisation gem (no Pundit, no CanCanCan).

---

## Error responses

Use a consistent shape for all errors:

```json
{ "error": "Human readable message" }
```

HTTP status codes:
- 401 — unauthenticated
- 403 — authenticated but not authorised
- 404 — record not found
- 422 — validation failure (include model errors in response)

For 422, respond with:
```json
{ "errors": { "field": ["message"] } }
```

---

## Testing with RSpec

Install: rspec-rails, factory_bot_rails, shoulda-matchers, faker

### What to test

**Model specs** — validations and associations only. Use shoulda-matchers.

**Request specs** — one file per controller. Cover:
- Happy path (correct status + response shape)
- Missing/invalid auth (401)
- Wrong user attempting owner action (403)
- Invalid params (422)
- Record not found (404)

### FactoryBot factories

Create factories for all four models. Use Faker for realistic data.
The User factory should generate a unique email with `sequence`.

---

## API documentation with Rswag

Install: rswag-api, rswag-specs, rswag-ui

Configure swagger_helper.rb with a single OpenAPI 3.0 spec:
  title: "RV Marketplace API"
  version: "v1"
  security scheme: bearerAuth (HTTP Bearer)

Write Rswag request specs in spec/integration/ — keep these separate from
the plain request specs in spec/requests/.

Mount the Swagger UI at /api-docs in routes.rb.

After all tests pass, run:
  rails rswag:specs:swaggerize

Do not manually write openapi.yaml — let Rswag generate it from the specs.

---

## Docker

Create:
- Dockerfile (multi-stage: builder + runtime)
- docker-compose.yml with two services: app and db (postgres:16)

The app service should:
- Wait for the database to be ready before starting
- Run db:create, db:migrate, and db:seed on startup
- Expose port 3000

Use environment variables for database credentials. Do not hardcode them.
Provide a .env.example listing all required variables.

---

## Security

This is a public-facing API. Write it with that in mind:

- Never expose `api_token` in any serializer or response body
- Validate ownership before any mutation — don't rely on route structure alone
- Use strong parameters in all controllers
- Don't leak record existence through error messages (404 vs 403 is a judgement call per endpoint)
- Treat all user input as untrusted

---

## README

The README.md should be concise and practical. Cover:

1. One-paragraph project overview
2. Tech stack (bulleted list)
3. Getting started with Docker (primary path) — three commands to have
   the app running with seed data loaded
4. Getting started locally (alternative path) — prerequisites, setup
   steps including rails db:seed
5. Running the test suite
6. Accessing the Swagger docs (URL once running)

Do not add API endpoint tables, architecture explanations, or anything
covered by the Swagger docs. The README gets someone running; the Swagger
docs explain the API.

---

## Frontend (index.html)

A single static HTML file at public/index.html.

Features:
- Fetches GET /listings on load
- Renders a responsive grid of listing cards
- Each card shows: title, location, price per day
- Style with Tailwind CSS via CDN (no build step)
- Design inspiration: Airbnb listing grid — clean white cards, subtle
  shadow, rounded corners, price prominent

The page should work when served from the Rails app in development.
No framework. Plain JS fetch(). No authentication UI needed.

---

## Suggested build order

1.  rails new with --api --database=postgresql; Gemfile setup
2.  Models + migrations + validations
3.  db/seeds.rb
4.  FactoryBot factories
5. Auth controller (register + login, rate limit on login)
6. ApplicationController authentication + skip rules
7. Listings controller (CRUD + auth guards + includes + expires_in)
8. Bookings controller (includes on index)
9. Messages controller (includes on index)
10. Serializers wired up across all controllers
11. RSpec model specs
12. RSpec request specs (happy + sad paths)
13. Rswag integration specs + swaggerize
14. Dockerfile + docker-compose.yml + .env.example
15. README.md
16. public/index.html frontend