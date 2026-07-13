# frozen_string_literal: true

module Apprise
  module Resources
    # Base class for all API resources.
    class Base
      attr_reader :connection

      def initialize(connection)
        @connection = connection
      end

      private

      # @param klass [Class] a +Data+ subclass from {Apprise::Types}
      # @param hash [Hash, nil] a raw API record
      # @return [Data, nil]
      def build_type(klass, hash)
        Types.build(klass, hash)
      end

      # @param klass [Class] a +Data+ subclass from {Apprise::Types}
      # @param array [Array<Hash>, nil]
      # @return [Array<Data>]
      def build_types(klass, array)
        Types.build_all(klass, array)
      end

      # Drop nil values so optional params are omitted from the request
      # body/query string entirely, rather than sent as literal nulls.
      #
      # @param hash [Hash]
      # @return [Hash]
      def compact(hash)
        hash.compact
      end
    end
  end
end
