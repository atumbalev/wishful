# Wishlist

Create and share wishlists, and let friends secretly reserve gifts.

This is a personal playground for learning Rails 8 and Hotwire.

## Stack

- Ruby 4.0 / Rails 8.1
- SQLite (with Solid Cache, Solid Queue, Solid Cable)
- Hotwire: Turbo + Stimulus, via importmap (no Node build step)
- Propshaft for assets
- Kamal + Docker for deployment

## Getting started

Requirements: Ruby (version in `.ruby-version`) and SQLite.

```sh
bin/setup
```

This installs gems, prepares the database, and starts the dev server at
http://localhost:3000. Run `bin/setup --skip-server` to set up without starting
the server, and `bin/dev` to start it later.

## Tests and checks

```sh
bin/rails test   # run the test suite
bin/ci           # run everything CI runs: rubocop, security audits, tests
```

## Roadmap

- [ ] Wishlists (CRUD)
- [ ] Items in a wishlist (name, link, price, notes)
- [ ] User accounts
- [ ] Shareable public links
- [ ] Friends can reserve items (hidden from the owner)
- [ ] Live updates with Turbo
