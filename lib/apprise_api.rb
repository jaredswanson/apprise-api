# frozen_string_literal: true

require_relative "apprise_api/version"
require_relative "apprise_api/errors"
require_relative "apprise_api/configuration"
require_relative "apprise_api/connection"
require_relative "apprise_api/client"

# Typed response records (must load before resources, which build them)
require_relative "apprise_api/types"

# Resources
require_relative "apprise_api/resources/base"
require_relative "apprise_api/resources/notifications"
require_relative "apprise_api/resources/configs"
require_relative "apprise_api/resources/urls"
require_relative "apprise_api/resources/server"

module Apprise
  class << self
    # Convenience method to create a new client.
    #
    # @return [Apprise::Client]
    def client(**)
      Client.new(**)
    end
  end
end
