# frozen_string_literal: true

require "date"
require "json"

module CPSC
  # Wrapper around the saferproducts.gov Recall REST web service.
  class API
    BASE_URL = "https://www.saferproducts.gov"
    RECALLS_PATH = "/RestWebServices/Recall"

    # Keyword filters accepted by #recalls_by, mapped to the API query parameter names.
    FILTERS = {
      recall_id: "RecallID",
      recall_number: "RecallNumber",
      title: "RecallTitle",
      product_name: "ProductName",
      product_type: "ProductType",
      manufacturer: "Manufacturer",
      retailer: "Retailer",
      importer: "Importer",
      distributor: "Distributor",
      upc: "UPC"
    }.freeze

    # Date range filters accepted by #recalls_by, mapped to the API query parameter names.
    DATE_FILTERS = {
      from: "RecallDateStart",
      to: "RecallDateEnd",
      published_from: "LastPublishDateStart",
      published_to: "LastPublishDateEnd"
    }.freeze

    def self.recalls_by(**)
      new.recalls_by(**)
    end

    def self.each_recall_from(**, &)
      new.each_recall_from(**, &)
    end

    def initialize(client: Network::Client.new(BASE_URL))
      @client = client
    end

    # Returns an Array of recall Hashes (with Symbol keys) matching the filters.
    #
    #   recalls_by(year: 2022)
    #   recalls_by(from: Date.new(2023, 1, 1), to: "2023-01-31")
    #   recalls_by(product_name: "stroller", manufacturer: "Graco")
    #
    # Raises ArgumentError for unknown filters, CPSC::HTTPError for non-2xx
    # responses and CPSC::ParseError for malformed bodies.
    def recalls_by(**filters)
      response = client.get(RECALLS_PATH, query: query(**filters))
      raise HTTPError.new(response.code, response.body) unless response.is_a?(Net::HTTPSuccess)

      parse(response.body)
    end

    # Yields each recall matching the filters, or returns an Enumerator when no block is given.
    def each_recall_from(**filters, &block)
      return enum_for(__method__, **filters) unless block

      recalls_by(**filters).each(&block)
    end

    private

    attr_reader :client

    def query(year: nil, **filters)
      params = { format: "json" }
      params.merge!(year_range(year, filters)) if year
      filters.each do |key, value|
        params[parameter_for(key)] = DATE_FILTERS.key?(key) ? format_date(value) : value
      end
      params
    end

    def year_range(year, filters)
      raise ArgumentError, "year: cannot be combined with from: or to:" if filters.key?(:from) || filters.key?(:to)

      year = Integer(year)
      { DATE_FILTERS[:from] => "#{year}-01-01", DATE_FILTERS[:to] => "#{year}-12-31" }
    end

    def parameter_for(key)
      FILTERS.fetch(key) do
        DATE_FILTERS.fetch(key) { raise ArgumentError, "unknown filter: #{key.inspect}" }
      end
    end

    def format_date(value)
      return value.strftime("%Y-%m-%d") if value.respond_to?(:strftime)

      Date.iso8601(value.to_s).iso8601
    rescue Date::Error
      raise ArgumentError, "invalid date: #{value.inspect} (expected a Date or YYYY-MM-DD)"
    end

    def parse(body)
      return [] if body.nil? || body.strip.empty?

      JSON.parse(body, symbolize_names: true)
    rescue JSON::ParserError => e
      raise ParseError, "invalid JSON from CPSC API: #{e.message}"
    end
  end
end
