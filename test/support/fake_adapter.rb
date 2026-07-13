# frozen_string_literal: true

require "faraday"
require "json"

module TestSupport
  # Fake in-memory HTTP adapter for contract tests that don't need real
  # network / VCR cassettes.
  #
  # @example
  #   fake = TestSupport::FakeAdapter.new
  #   fake.stub_get("status", { status: "ok" })
  #   client = client_with_fake_adapter(fake)
  #   client.server.status
  #
  class FakeAdapter
    def initialize
      @stubs = Faraday::Adapter::Test::Stubs.new
    end

    def stub_get(path, response_body, status: 200, headers: {})
      @stubs.get(path) { [status, default_headers.merge(headers), response_body.to_json] }
    end

    def stub_post(path, response_body = {}, status: 200, headers: {})
      @stubs.post(path) { [status, default_headers.merge(headers), response_body.to_json] }
    end

    # Like {#stub_post}, but yields the Faraday::Env of the incoming request
    # to +capture+ before responding, so callers can assert on headers/body.
    def stub_post_capturing(path, capture, response_body = {}, status: 200)
      @stubs.post(path) do |env|
        capture.call(env)
        [status, default_headers, response_body.to_json]
      end
    end

    # @return [Faraday::Connection] connection wired to the in-memory stubs
    def faraday
      @faraday ||= Faraday.new do |conn|
        conn.request :json
        conn.response :json, content_type: /\bjson\b/
        conn.adapter :test, @stubs
      end
    end

    private

    def default_headers
      { "Content-Type" => "application/json" }
    end
  end
end
