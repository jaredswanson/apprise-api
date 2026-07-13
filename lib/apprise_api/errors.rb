# frozen_string_literal: true

module Apprise
  # Base error class for all Apprise::Client errors.
  class Error < StandardError; end

  # Raised when the client cannot be configured: no base_url from either an
  # explicit constructor arg or the +APPRISE_BASE_URL+ environment variable.
  class ConfigurationError < Error; end

  # Raised when the underlying HTTP connection fails outright (DNS, refused
  # connection, timeout) rather than returning an HTTP error response.
  class ConnectionError < Error; end

  # Raised for non-2xx HTTP responses. apprise-api returns plain text or
  # small JSON error bodies depending on the endpoint and `Accept` header.
  class HTTPError < Error
    attr_reader :status, :body

    def initialize(status:, body: nil)
      @status = status
      @body = body
      super("HTTP #{status}: #{body}")
    end
  end

  # 404 Not Found.
  class NotFoundError < HTTPError; end
end
