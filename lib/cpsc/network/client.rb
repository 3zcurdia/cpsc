# frozen_string_literal: true

require "net/http"

module CPSC
  module Network
    # Performs HTTP requests against the CPSC API.
    class Client
      DEFAULT_OPEN_TIMEOUT = 10
      DEFAULT_READ_TIMEOUT = 60

      attr_reader :open_timeout, :read_timeout

      def initialize(base_url, open_timeout: DEFAULT_OPEN_TIMEOUT, read_timeout: DEFAULT_READ_TIMEOUT)
        @uri_builder = UriBuilder.new(base_url)
        @open_timeout = open_timeout
        @read_timeout = read_timeout
      end

      def get(path = "", query: {})
        uri = @uri_builder.build(path, query:)
        request = Net::HTTP::Get.new(uri)
        request["Accept"] = "application/json"
        request["User-Agent"] = "cpsc-ruby/#{VERSION}"
        Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                            open_timeout:, read_timeout:) do |http|
          http.request(request)
        end
      end
    end
  end
end
