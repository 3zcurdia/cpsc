# frozen_string_literal: true

require "net/http"
require_relative "serializable"
require_relative "network/client"
require_relative "network/uri_builder"

module CPSC
  class API
    using Serializable

    def self.recalls_by(**args)
      new.recalls_by(**args)
    end

    def self.each_recall_from(**args, &block)
      new.each_recall_from(**args, &block)
    end

    def initialize
      @client = Network::Client.new("https://www.saferproducts.gov")
    end

    def recalls_by(**args)
      client
        .get("/RestWebServices/Recall", query: query(**args))
        .body
        .to_json(symbolize_names: true)
    end

    def each_recall_from(**args, &block)
      recalls_by(**args).each(&block)
    end

    private

    attr_reader :client

    def query(**args)
      options = { format: :json }
      unless args[:year].nil?
        options.merge!({
                         RecallDateStart: "01-01-#{args[:year]}",
                         RecallDateEnd: "12-31-#{args[:year]}"
                       })
      end
      options
    end
  end
end
