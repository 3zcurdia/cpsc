# CPSC

[![Ruby CI](https://github.com/3zcurdia/cpsc/actions/workflows/ruby.yml/badge.svg)](https://github.com/3zcurdia/cpsc/actions/workflows/ruby.yml)
[![Gem Version](https://badge.fury.io/rb/cpsc.svg)](https://rubygems.org/gems/cpsc)

A small, dependency-free Ruby client for the
[U.S. Consumer Product Safety Commission](https://www.cpsc.gov/) recalls API
([saferproducts.gov REST web services](https://www.saferproducts.gov/)).

## Requirements

Ruby 3.3 or newer (tested on 3.3, 3.4 and 4.0).

## Installation

Add this line to your application's Gemfile:

```ruby
gem "cpsc"
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install cpsc

## Usage

```ruby
require "cpsc"

# Every recall announced in a calendar year
CPSC.recalls_by(year: 2022)

# A custom recall date range (Date objects or "YYYY-MM-DD" strings)
CPSC.recalls_by(from: Date.new(2023, 1, 1), to: "2023-01-31")

# Recalls updated within a date range
CPSC.recalls_by(published_from: "2026-11-01", published_to: "2026-11-30")

# Search filters can be combined
CPSC.recalls_by(product_name: "stroller", manufacturer: "Graco")

# A single recall
CPSC.recalls_by(recall_number: "23090").first[:Title]
```

Recalls are returned as an `Array` of `Hash`es with the API's field names as
`Symbol` keys (`:RecallID`, `:RecallNumber`, `:RecallDate`, `:Title`,
`:Products`, `:Hazards`, `:Remedies`, ...).

To iterate instead, use `each_recall_from`. Without a block it returns an
`Enumerator`:

```ruby
CPSC.each_recall_from(year: 2023) { |recall| puts recall[:Title] }

CPSC.each_recall_from(product_type: "Cribs").lazy.map { |recall| recall[:URL] }.first(5)
```

### Supported filters

| Keyword           | API parameter          |
| ----------------- | ---------------------- |
| `year`            | `RecallDateStart`/`End` for the whole year |
| `from`, `to`      | `RecallDateStart`, `RecallDateEnd` |
| `published_from`, `published_to` | `LastPublishDateStart`, `LastPublishDateEnd` |
| `recall_id`       | `RecallID`             |
| `recall_number`   | `RecallNumber`         |
| `title`           | `RecallTitle`          |
| `product_name`    | `ProductName`          |
| `product_type`    | `ProductType`          |
| `manufacturer`    | `Manufacturer`         |
| `retailer`        | `Retailer`             |
| `importer`        | `Importer`             |
| `distributor`     | `Distributor`          |
| `upc`             | `UPC`                  |

The API silently ignores parameters it does not know and returns *every*
recall, so unknown keywords raise `ArgumentError` instead of being sent.
`nil` values are omitted.

### Errors

All errors inherit from `CPSC::Error`:

- `CPSC::HTTPError` – the API answered with a non-2xx status (`#status`, `#body`).
- `CPSC::ParseError` – the API answered with a body that is not valid JSON.

Network failures (timeouts, DNS) surface as the usual `Net::*`/`SocketError`
exceptions. The default timeouts are 10 seconds to open a connection and 60
seconds to read. To change them, inject a client:

```ruby
client = CPSC::Network::Client.new(CPSC::API::BASE_URL, open_timeout: 5, read_timeout: 120)
CPSC::API.new(client: client).recalls_by(year: 2024)
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then run
`bundle exec rake` to run the tests and RuboCop. You can also run `bin/console`
for an interactive prompt.

Tests use [VCR](https://github.com/vcr/vcr) cassettes stored in
`test/fixtures/vcr_cassettes`. Delete a cassette to re-record it against the
live API.

To install this gem onto your local machine, run `bundle exec rake install`. To
release a new version, update the version number in `lib/cpsc/version.rb` and
the `CHANGELOG.md`, then run `bundle exec rake release`, which will create a git
tag for the version, push git commits and the created tag, and push the `.gem`
file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at
https://github.com/3zcurdia/cpsc. This project is intended to be a safe,
welcoming space for collaboration, and contributors are expected to adhere to
the [code of conduct](https://github.com/3zcurdia/cpsc/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the
[MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the CPSC project's codebases, issue trackers, chat rooms
and mailing lists is expected to follow the
[code of conduct](https://github.com/3zcurdia/cpsc/blob/main/CODE_OF_CONDUCT.md).
