# frozen_string_literal: true

require "uri"

module CPSC
  module Network
    # Builds request URIs relative to a base URL.
    class UriBuilder
      attr_reader :base_url

      def initialize(base_url)
        @base_url = base_url
      end

      def build(path, query: {})
        uri = URI.join(base_url, path)
        params = query.compact
        uri.query = URI.encode_www_form(params) unless params.empty?
        uri
      end
    end
  end
end
