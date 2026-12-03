# frozen_string_literal: true

require_relative "cpsc/version"
require_relative "cpsc/errors"
require_relative "cpsc/network/uri_builder"
require_relative "cpsc/network/client"
require_relative "cpsc/api"

# Ruby client for the U.S. Consumer Product Safety Commission recalls API.
module CPSC
  # Fetches recalls matching the given filters. See CPSC::API#recalls_by.
  def self.recalls_by(**)
    API.recalls_by(**)
  end

  # Iterates over recalls matching the given filters. See CPSC::API#each_recall_from.
  def self.each_recall_from(**, &)
    API.each_recall_from(**, &)
  end
end
