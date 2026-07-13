# frozen_string_literal: true

module Apprise
  # Main client for interacting with an apprise-api server
  # (https://github.com/caronc/apprise-api).
  #
  # There is no global singleton: every client carries its own base URL and
  # optional API key, so multiple clients (e.g. pointed at different
  # deployments) can coexist safely in the same process.
  #
  # @example environment-configured client
  #   client = Apprise::Client.new
  #   client.notifications.send_stateless(urls: "mailto://user:pass@gmail.com", body: "hello")
  #
  # @example explicit configuration, behind a proxy that enforces an API key
  #   client = Apprise::Client.new(
  #     base_url: "https://apprise.example.internal",
  #     api_key: ENV["APPRISE_API_KEY"]
  #   )
  #
  class Client
    attr_reader :configuration, :connection

    # @param base_url [String, nil] apprise-api server base URL, e.g.
    #   "https://apprise.example.com" (falls back to +APPRISE_BASE_URL+)
    # @param api_key [String, nil] optional key sent as a custom header
    #   (falls back to +APPRISE_API_KEY+; apprise-api itself has no
    #   built-in auth, this is for proxy-fronted deployments)
    # @param auth_header [String, nil] header name for +api_key+
    #   (default "X-Api-Key")
    # @param timeout [Integer, nil] request timeout in seconds (default 30)
    def initialize(base_url: nil, api_key: nil, auth_header: nil, timeout: nil)
      @configuration = Configuration.new(
        base_url: base_url,
        api_key: api_key,
        auth_header: auth_header,
        timeout: timeout
      )
      @connection = Connection.new(@configuration)
    end

    # @return [Resources::Notifications]
    def notifications
      @notifications ||= Resources::Notifications.new(connection)
    end

    # @return [Resources::Configs]
    def configs
      @configs ||= Resources::Configs.new(connection)
    end

    # @return [Resources::Urls]
    def urls
      @urls ||= Resources::Urls.new(connection)
    end

    # @return [Resources::Server]
    def server
      @server ||= Resources::Server.new(connection)
    end
  end
end
