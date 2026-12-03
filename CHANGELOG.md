# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-02

### Added

- Search filters for `recalls_by` and `each_recall_from`: `from`/`to` recall
  date ranges, `published_from`/`published_to`, `recall_id`, `recall_number`,
  `title`, `product_name`, `product_type`, `manufacturer`, `retailer`,
  `importer`, `distributor` and `upc`.
- `CPSC::HTTPError` (with `#status` and `#body`) is raised for non-2xx
  responses, and `CPSC::ParseError` for malformed JSON.
- `each_recall_from` returns an `Enumerator` when called without a block.
- Connection timeouts (10s open, 60s read), configurable by injecting a
  `CPSC::Network::Client` into `CPSC::API.new(client:)`.
- Requests send `Accept: application/json` and a `cpsc-ruby/<version>`
  User-Agent.
- Test suite (Minitest, WebMock and VCR) with 100% line and branch coverage.
- RBS signatures for the public API.
- GitHub Actions CI for Ruby 3.3, 3.4 and 4.0, plus Dependabot for Bundler and
  GitHub Actions.

### Changed

- **Breaking:** requires Ruby 3.3 or newer.
- **Breaking:** unknown filter keywords raise `ArgumentError`. The API ignores
  unknown parameters and returns every recall, which previously masked typos.
- **Breaking:** an empty response body returns `[]` (was `{}`), and a malformed
  body raises `CPSC::ParseError` (was `nil`).
- Dates are sent to the API in ISO 8601 (`YYYY-MM-DD`) format.
- Development dependencies moved from the gemspec to the `Gemfile`.
- Gem metadata now points to https://github.com/3zcurdia/cpsc.

### Removed

- The `CPSC::Serializable` refinement, which overrode `String#to_json` and
  `NilClass#to_json` to *parse* JSON.

### Fixed

- HTTP errors were parsed as if they were successful responses.
- `each_recall_from` crashed with `NoMethodError` when the body was not JSON.
- The RBS signature declared a `Cpsc` module instead of `CPSC`.

## [0.1.1] - 2023-03-14

- Gem metadata and dependency updates.

## [0.1.0] - 2022-04-26

- Initial release.
