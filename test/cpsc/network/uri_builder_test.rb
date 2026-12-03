# frozen_string_literal: true

require "test_helper"

module CPSC
  module Network
    class UriBuilderTest < Minitest::Test
      def setup
        @builder = UriBuilder.new("https://www.saferproducts.gov")
      end

      def test_builds_uri_with_encoded_query
        uri = @builder.build("/RestWebServices/Recall", query: { format: "json", ProductName: "baby crib" })

        assert_equal "https://www.saferproducts.gov/RestWebServices/Recall?format=json&ProductName=baby+crib", uri.to_s
      end

      def test_omits_nil_values_and_empty_query
        uri = @builder.build("/RestWebServices/Recall", query: { ProductName: nil })

        assert_nil uri.query
      end
    end
  end
end
