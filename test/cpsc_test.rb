# frozen_string_literal: true

require "test_helper"

class CPSCTest < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil ::CPSC::VERSION
  end

  def test_recalls_by_date_range
    recalls = VCR.use_cassette("recalls_2023_01_01_to_2023_01_15") do
      CPSC.recalls_by(from: Date.new(2023, 1, 1), to: "2023-01-15")
    end

    assert_equal 9, recalls.size
    assert(recalls.all? { |recall| recall[:RecallDate].start_with?("2023-01") })
  end

  def test_recalls_by_recall_number
    recalls = VCR.use_cassette("recall_number_23090") do
      CPSC.recalls_by(recall_number: "23090")
    end

    assert_equal 1, recalls.size
    recall = recalls.first

    assert_equal 9496, recall[:RecallID]
    assert_equal "23090", recall[:RecallNumber]
    assert_kind_of Array, recall[:Products]
  end

  def test_each_recall_from_yields_every_recall
    numbers = []
    VCR.use_cassette("recalls_2023_01_01_to_2023_01_15") do
      CPSC.each_recall_from(from: "2023-01-01", to: "2023-01-15") { |recall| numbers << recall[:RecallNumber] }
    end

    assert_equal 9, numbers.size
  end

  def test_each_recall_from_without_block_returns_enumerator
    stub_request(:get, RECALLS_URL).with(query: hash_including("RecallNumber" => "1"))
                                   .to_return(body: '[{"RecallNumber":"1"}]')

    enumerator = CPSC.each_recall_from(recall_number: "1")

    assert_kind_of Enumerator, enumerator
    assert_equal(["1"], enumerator.map { |recall| recall[:RecallNumber] })
  end
end
