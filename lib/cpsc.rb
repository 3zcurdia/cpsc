# frozen_string_literal: true

require_relative "cpsc/version"
require_relative "cpsc/api"

module CPSC
  class Error < StandardError; end

  def self.recalls_by(**args)
    API.recalls_by(**args)
  end

  def self.each_recall_from(**args, &block)
    API.each_recall_from(**args, &block)
  end
end
