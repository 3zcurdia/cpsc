# frozen_string_literal: true

module CPSC
  module Network
    # Requests and responses orquestator
    class Client
      def initialize(base_url)
        @uri_builder = UriBuilder.new(base_url)
      end

      def get(path = "", **args)
        uri = @uri_builder.build(path, **args)
        Net::HTTP.get_response(uri)
      end
    end
  end
end
