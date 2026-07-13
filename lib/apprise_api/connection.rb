# frozen_string_literal: true

require "faraday"
require "faraday/retry"
require "json"

module Apprise
  # Handles HTTP connections to an apprise-api server.
  #
  # apprise-api itself implements no authentication ("by design" — see its
  # README); when an +api_key+ is configured, this connection sends it as a
  # custom header (default +X-Api-Key+) for deployments that sit behind a
  # proxy enforcing one. No header is sent when no key is configured.
  class Connection
    def initialize(configuration)
      @configuration = configuration
    end

    def get(path, params = {})
      request(:get, path, params: params)
    end

    def post(path, body = {})
      request(:post, path, body: body)
    end

    private

    attr_reader :configuration

    def request(method, path, params: {}, body: nil)
      response = perform(method, path, params: params, body: body)
      handle_response(response)
    rescue Faraday::ConnectionFailed, Faraday::TimeoutError => e
      raise ConnectionError, "failed to reach apprise-api at #{configuration.base_url}: #{e.message}"
    end

    def perform(method, path, params:, body:)
      faraday.public_send(method, path) do |req|
        req.params.update(params) if params && !params.empty?
        req.body = body.to_json unless body.nil?
        req.headers[configuration.auth_header] = configuration.api_key if configuration.authenticated?
      end
    end

    # 204 (no configuration found for the given key) is a successful
    # response with no body — callers treat that as "not found" themselves,
    # since apprise-api does not use 404 for this case.
    def handle_response(response)
      return nil if response.status == 204
      return response.body if response.success?

      raise_http_error(response)
    end

    def raise_http_error(response)
      raise error_class_for(response.status).new(status: response.status, body: response.body)
    end

    def error_class_for(status)
      status == 404 ? NotFoundError : HTTPError
    end

    def faraday
      @faraday ||= Faraday.new(url: "#{configuration.base_url}/") do |conn|
        conn.request :json
        conn.response :json, content_type: /\bjson\b/
        conn.request :retry, max: 2, interval: 0.5, backoff_factor: 2
        conn.headers["Accept"] = "application/json"
        conn.options.timeout = configuration.timeout
        conn.adapter Faraday.default_adapter
      end
    end
  end
end
