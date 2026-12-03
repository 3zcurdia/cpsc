# frozen_string_literal: true

require "test_helper"

module CPSC
  class APITest < Minitest::Test
    def setup
      @api = API.new
    end

    def test_year_expands_to_a_full_date_range
      stub = stub_recalls({ "format" => "json", "RecallDateStart" => "2022-01-01", "RecallDateEnd" => "2022-12-31" })

      assert_equal [], @api.recalls_by(year: 2022)
      assert_requested stub
    end

    def test_year_accepts_numeric_strings
      stub = stub_recalls({ "format" => "json", "RecallDateStart" => "2021-01-01", "RecallDateEnd" => "2021-12-31" })

      @api.recalls_by(year: "2021")

      assert_requested stub
    end

    def test_filters_are_mapped_to_api_parameters
      stub = stub_recalls({ "format" => "json", "ProductName" => "stroller", "Manufacturer" => "Graco" })

      @api.recalls_by(product_name: "stroller", manufacturer: "Graco")

      assert_requested stub
    end

    def test_publish_date_filters
      stub = stub_recalls({ "format" => "json", "LastPublishDateStart" => "2026-11-01",
                            "LastPublishDateEnd" => "2026-11-30" })

      @api.recalls_by(published_from: Date.new(2026, 11, 1), published_to: Time.new(2026, 11, 30))

      assert_requested stub
    end

    def test_nil_filters_are_omitted
      stub = stub_recalls({ "format" => "json" })

      @api.recalls_by(product_name: nil)

      assert_requested stub
    end

    def test_unknown_filter_raises_argument_error
      error = assert_raises(ArgumentError) { @api.recalls_by(hazard: "fire") }

      assert_match(/unknown filter: :hazard/, error.message)
    end

    def test_year_cannot_be_combined_with_from_or_to
      assert_raises(ArgumentError) { @api.recalls_by(year: 2022, from: "2022-02-01") }
    end

    def test_invalid_year_raises_argument_error
      assert_raises(ArgumentError) { @api.recalls_by(year: "last year") }
    end

    def test_invalid_date_raises_argument_error
      error = assert_raises(ArgumentError) { @api.recalls_by(from: "01/31/2023") }

      assert_match(/invalid date/, error.message)
    end

    def test_empty_body_returns_empty_array
      stub_request(:get, RECALLS_URL).with(query: hash_including({})).to_return(body: "  ")

      assert_equal [], @api.recalls_by
    end

    def test_malformed_body_raises_parse_error
      stub_request(:get, RECALLS_URL).with(query: hash_including({})).to_return(body: "<html>oops</html>")

      assert_raises(ParseError) { @api.recalls_by }
    end

    def test_non_success_status_raises_http_error
      stub_request(:get, RECALLS_URL).with(query: hash_including({}))
                                     .to_return(status: 503, body: "Service Unavailable")

      error = assert_raises(HTTPError) { @api.recalls_by }

      assert_equal 503, error.status
      assert_equal "Service Unavailable", error.body
      assert_match(/HTTP 503/, error.message)
    end

    def test_class_level_helpers_delegate_to_an_instance
      stub_recalls({ "format" => "json", "RecallID" => "1" }, body: '[{"RecallID":1}]')

      assert_equal [{ RecallID: 1 }], API.recalls_by(recall_id: 1)
      assert_equal([1], API.each_recall_from(recall_id: 1).map { |recall| recall[:RecallID] })
    end

    def test_accepts_a_custom_client
      client = Network::Client.new("https://example.test", open_timeout: 1, read_timeout: 2)
      stub = stub_request(:get, "https://example.test#{API::RECALLS_PATH}?format=json").to_return(body: "[]")

      assert_equal [], API.new(client:).recalls_by
      assert_requested stub
    end

    private

    def stub_recalls(query, body: "[]")
      stub_request(:get, RECALLS_URL).with(query:).to_return(body:)
    end
  end
end
