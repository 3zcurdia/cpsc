# frozen_string_literal: true

require "json"

module CPSC
  module Serializable
    refine NilClass do
      def to_json(**_options)
        self
      end
    end

    refine String do
      def to_json(**options)
        return {} if empty?

        JSON.parse(self, **options)
      rescue JSON::ParserError
        nil
      end
    end
  end
end
