# frozen_string_literal: true

module Apprise
  # Typed response records for the Apprise API. apprise-api's JSON is
  # already snake_case, so {Types.build} slices keys directly (no
  # camelCase translation needed, unlike planka-api).
  #
  # {Types.build} slices only known members from a response hash — unknown
  # keys are silently ignored, and members missing from the payload come
  # back as +nil+.
  module Types
    class << self
      # Build a typed record from a raw API hash.
      #
      # @param klass [Class] a +Data+ subclass defined in {Types}
      # @param hash [Hash, nil] a raw snake_case-keyed API record
      # @return [Data, nil] the typed record, or nil if +hash+ is nil
      def build(klass, hash)
        return nil if hash.nil?

        klass.new(**klass.members.to_h { |member| [member, hash[member.to_s]] })
      end

      # Build an array of typed records, tolerating a nil source array.
      #
      # @param klass [Class] a +Data+ subclass defined in {Types}
      # @param array [Array<Hash>, nil]
      # @return [Array<Data>]
      def build_all(klass, array)
        Array(array).map { |hash| build(klass, hash) }
      end
    end
  end
end

require_relative "types/records"
