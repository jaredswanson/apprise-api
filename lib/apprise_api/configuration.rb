# frozen_string_literal: true

module Apprise
  # Configuration for the Apprise API client.
  #
  # +base_url+ resolution:
  #   1. explicit +base_url:+ constructor arg
  #   2. +APPRISE_BASE_URL+ environment variable
  #   3. raise {Apprise::ConfigurationError}
  #
  # +api_key+ resolution (optional — upstream apprise-api itself has no
  # built-in authentication; this supports deployments fronted by a proxy
  # that enforces an API key header):
  #   1. explicit +api_key:+ constructor arg
  #   2. +APPRISE_API_KEY+ environment variable
  #   3. nil — no auth header is sent
  class Configuration
    attr_reader :base_url, :api_key, :auth_header, :timeout

    DEFAULT_AUTH_HEADER = "X-Api-Key"
    DEFAULT_TIMEOUT = 30

    def initialize(base_url: nil, api_key: nil, auth_header: nil, timeout: nil)
      @base_url = resolve_base_url(base_url)
      @api_key = api_key || ENV.fetch("APPRISE_API_KEY", nil)
      @auth_header = auth_header || DEFAULT_AUTH_HEADER
      @timeout = timeout || DEFAULT_TIMEOUT
    end

    # @return [Boolean] whether an Authorization/API-key header will be sent
    def authenticated?
      !api_key.nil?
    end

    private

    def resolve_base_url(base_url)
      resolved = base_url || ENV.fetch("APPRISE_BASE_URL", nil)
      if resolved.nil? || resolved.to_s.strip.empty?
        raise ConfigurationError, "Apprise base URL is required: pass base_url: or set APPRISE_BASE_URL"
      end

      resolved.to_s.chomp("/")
    end
  end
end
