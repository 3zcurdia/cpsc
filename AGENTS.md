# AGENTS.md

## Project
- Ruby gem (`cpsc`) wrapping the U.S. CPSC recalls REST API (`https://www.saferproducts.gov/RestWebServices/Recall`).
- Entry point: `lib/cpsc.rb`; version in `lib/cpsc/version.rb`; RBS signatures in `sig/cpsc.rbs`.
- No runtime dependencies (stdlib `net/http`, `json`, `uri`, `date`). Tests: Minitest + WebMock + VCR.

## Commands
- Setup: `bin/setup` (runs `bundle install`).
- Tests and lint: `bundle exec rake` (default task runs `test` and `rubocop`).
- Single test file: `bundle exec rake test TEST=test/cpsc/api_test.rb`.
- Console: `bin/console` (IRB).

## Architecture
- `CPSC::API` builds the query (filter keyword → API parameter via `FILTERS`/`DATE_FILTERS`), checks the status and parses JSON with symbol keys.
- `CPSC::Network::Client` performs GET requests with timeouts; `CPSC::Network::UriBuilder` builds the URI.
- Errors live in `lib/cpsc/errors.rb` and inherit from `CPSC::Error`.

## Conventions & Gotchas
- Files are `# frozen_string_literal: true`; double-quoted strings (RuboCop enforced).
- CI (`.github/workflows/ruby.yml`) runs tests, RuboCop and `gem build` on Ruby 3.3, 3.4 and 4.0.
- SimpleCov enforces 100% line coverage; keep it there.
- The API ignores unknown parameters and returns every recall; always add new filters to `FILTERS` instead of passing raw parameters.
- Keep VCR cassettes small (narrow date ranges); use `stub_request` for error paths.
- Gem packaging is git-based (`git ls-files`); new files must be tracked to be included in the gem.
- Update `sig/cpsc.rbs` when the public API changes.
