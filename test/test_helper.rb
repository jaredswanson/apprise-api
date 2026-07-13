# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "apprise_api"

require "minitest/autorun"
require "webmock/minitest"
require "vcr"

# Load test support files
Dir[File.expand_path("support/**/*.rb", __dir__)].each { |f| require f }

# VCR configuration for integration tests
VCR.configure do |config|
  config.cassette_library_dir = File.expand_path("cassettes", __dir__)
  config.hook_into :webmock
  # Integration tests talk to the live server named by APPRISE_BASE_URL
  # directly — no cassettes for those requests.
  config.allow_http_connections_when_no_cassette = false
  if ENV["APPRISE_BASE_URL"]
    live_host = URI(ENV["APPRISE_BASE_URL"]).host
    config.ignore_hosts(live_host)
    WebMock.disable_net_connect!(allow: live_host)
  end

  config.filter_sensitive_data("<APPRISE_API_KEY>") { ENV.fetch("APPRISE_API_KEY", nil) }

  config.default_cassette_options = {
    match_requests_on: %i[method uri],
    record: :once
  }
end

module TestSupport
  # A client wired to a fake in-memory adapter for contract tests.
  def client_with_fake_adapter(fake_adapter, base_url: "https://apprise.test", **)
    client = Apprise::Client.new(base_url: base_url, **)
    client.connection.instance_variable_set(:@faraday, fake_adapter.faraday)
    client
  end
end

module Minitest
  class Test
    include TestSupport
  end
end
