# Wishlist

[![CI](https://github.com/atumbalev/wishlist/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/atumbalev/wishlist/actions/workflows/ci.yml)

Keep track of the gifts you'd love to get. Next up: sharing lists with friends,
who can secretly reserve what they're buying.

**[Try it live →](https://wishlist-hy9z.onrender.com)** (runs on a free tier, so
the first load can take up to a minute)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/wishlist-dark.png">
  <img alt="A birthday wishlist showing six items with prices, sizes and shop links" src="docs/screenshots/wishlist-light.png">
</picture>

I'm building this to learn Rails 8 and Hotwire, one feature at a time.

## Features

- **Private accounts:** sign up and manage wishlists only you can see
- **Detailed items:** add a price, size, shop link and note to each one
- **Totals at a glance:** see how many items a list has and what they add up to
- **Works anywhere:** responsive layout, with light and dark mode

## Built with

| | |
|---|---|
| **Backend** | Ruby 4.0, Rails 8.1 |
| **Database** | PostgreSQL, also backing Solid Queue, Solid Cache and Solid Cable |
| **Frontend** | Hotwire (Turbo + Stimulus), Pico CSS, import maps; no Node build step |
| **Hosting** | Docker on Render, with Postgres on Neon |
| **CI** | GitHub Actions: tests, RuboCop, Brakeman, dependency audits |

## Run it locally

You need Docker and the Ruby version in [`.ruby-version`](.ruby-version).

```sh
git clone https://github.com/atumbalev/wishlist.git
cd wishlist
docker compose up -d   # start PostgreSQL
bin/setup              # install gems, prepare the database, start the server
```

Open <http://localhost:3000> and sign in with `test@example.com` / `password`
(a development-only account). After the first setup, start the server with
`bin/dev`.

To use a different PostgreSQL server, set `DB_HOST`, `DB_USER` and `DB_PASSWORD`.

## Tests

```sh
bin/rails test   # run the test suite
bin/ci           # also run linting and security checks
```

## Roadmap

- [x] Wishlists and items
- [x] User accounts
- [x] Deploy to Render and Neon
- [ ] Shareable public links
- [ ] Wishlist visibility and following friends
- [ ] Secret gift reservations, hidden from the list's owner
- [ ] Item categories and saved clothing and shoe sizes
- [ ] Live updates with Turbo
- [ ] JSON API and a React client

## License

[MIT](LICENSE)
