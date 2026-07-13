# frozen_string_literal: true

module Apprise
  module Resources
    # Server introspection: capabilities/plugins and health.
    class Server < Base
      # GET /details — supported Apprise services and plugins.
      #
      # @return [Hash] the raw response body (schema is large and
      #   version-dependent; returned as-is rather than typed)
      def details
        connection.get("details")
      end

      # GET /status — server health and permission checks.
      #
      # @return [Types::Status]
      def status
        hash = connection.get("status")
        Types::Status.new(
          attach_lock: hash["attach_lock"],
          config_lock: hash["config_lock"],
          status: build_type(Types::StatusDetail, hash["status"])
        )
      end
    end
  end
end
