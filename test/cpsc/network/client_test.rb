# frozen_string_literal: true

require "test_helper"

module CPSC
  module Network
    class ClientTest < Minitest::Test
      def test_sends_json_accept_and_user_agent_headers
        stub = stub_request(:get, "https://example.test/path?a=1")
               .with(headers: { "Accept" => "application/json", "User-Agent" => "cpsc-ruby/#{VERSION}" })
               .to_return(body: "[]")

        response = Client.new("https://example.test").get("/path", query: { a: 1 })

        assert_equal "[]", response.body
        assert_requested stub
      end

      def test_default_timeouts
        client = Client.new("https://example.test")

        assert_equal Client::DEFAULT_OPEN_TIMEOUT, client.open_timeout
        assert_equal Client::DEFAULT_READ_TIMEOUT, client.read_timeout
      end
    end
  end
end
