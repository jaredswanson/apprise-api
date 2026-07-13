# frozen_string_literal: true

require "test_helper"

# Exercises a real apprise-api server. Skipped unless APPRISE_BASE_URL is
# set — no cassettes are recorded for this suite; point it at a disposable
# local/dev instance (e.g. `docker run caronc/apprise-api`) to run it.
class AppriseIntegrationTest < Minitest::Test
  def setup
    super
    unless ENV["APPRISE_BASE_URL"]
      skip "set APPRISE_BASE_URL to run integration tests against a live apprise-api server"
    end
    @client = Apprise::Client.new
  end

  def test_status_reports_server_health
    status = @client.server.status

    assert_instance_of Apprise::Types::Status, status
  end

  def test_details_reports_supported_services
    details = @client.server.details

    assert_kind_of Hash, details
  end

  def test_config_lifecycle
    key = "apprise-api-gem-integration-test"

    @client.configs.add(key, urls: "json://localhost:1")
    listing = @client.urls.list(key)

    refute_nil listing
    refute_empty listing.urls
  ensure
    @client.configs.delete(key)
  end
end
