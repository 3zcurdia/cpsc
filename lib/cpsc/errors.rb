# frozen_string_literal: true

module CPSC
  # Base class for every error raised by this gem.
  class Error < StandardError; end

  # Raised when the API responds with a non-2xx status.
  class HTTPError < Error
    attr_reader :status, :body

    def initialize(status, body = nil)
      @status = status.to_i
      @body = body
      super("CPSC API responded with HTTP #{status}")
    end
  end

  # Raised when the API responds with a body that is not valid JSON.
  class ParseError < Error; end
end
