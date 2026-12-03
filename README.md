# Wishlist

Create and share wishlists, and let friends secretly reserve gifts.

This is a personal playground for learning Rails 8 and Hotwire.

## Stack

- Ruby 4.0 / Rails 8.1
- PostgreSQL 17 (with Solid Cache, Solid Queue, Solid Cable)
- Hotwire: Turbo + Stimulus, via importmap (no Node build step)
- Propshaft for assets
- Docker image for deployment (planned: Render + Neon)

## Getting started

Requirements: Ruby (version in `.ruby-version`) and Docker.

Start PostgreSQL in Docker, then set up the app:

```sh
docker compose up -d   # Postgres on localhost:5432 (user/password: postgres)
bin/setup
```

Stop the database with `docker compose down`. Data is kept in the `pgdata`
volume; `docker compose down -v` wipes it.

The connection defaults live in `config/database.yml` and can be overridden
with the `DB_HOST`, `DB_USER` and `DB_PASSWORD` environment variables.

This installs gems, prepares the database, and starts the dev server at
http://localhost:3000. Run `bin/setup --skip-server` to set up without starting
the server, and `bin/dev` to start it later.

## Tests and checks

```sh
bin/rails test   # run the test suite
bin/ci           # run everything CI runs: rubocop, security audits, tests
```

Tests need the Postgres container running. GitHub Actions starts its own
Postgres service for the test job (see `.github/workflows/ci.yml`).

## Roadmap

- [x] Wishlists (CRUD)
- [x] Items in a wishlist (name, link, price, notes)
- [ ] User accounts (Rails 8 authentication)
- [ ] Deploy to Render + Neon
- [ ] Continuous deployment: pushes to `main` deploy automatically once CI passes
- [ ] Item categories (tech, tops, bottoms, shoes, …) with a size for clothes and shoes
- [ ] User preferences: clothing and shoe sizes
- [ ] Prefill item sizes from the owner's preferences
- [ ] Friends can reserve items (hidden from the owner)
- [ ] Shareable public links
- [ ] Live updates with Turbo
- [ ] JSON API (`Api::V1`) for a React client
