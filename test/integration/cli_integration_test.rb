# frozen_string_literal: true

require "test_helper"
require "open3"

# Drives the real `exe/apprise-notify` executable as a subprocess against a
# live apprise-api server. Skipped unless APPRISE_BASE_URL is set — no
# cassettes are recorded for this suite.
class CLIIntegrationTest < Minitest::Test
  def setup
    super
    return if ENV["APPRISE_BASE_URL"]

    skip "set APPRISE_BASE_URL to run integration tests against a live apprise-api server"
  end

  # `json://localhost:1` has no listener (and inside a container, "localhost"
  # is the container itself), so delivery always fails — the server's HTTP 424
  # surfacing through the CLI with exit 1 proves the full round-trip without
  # needing a reachable notification target.
  def test_stateless_delivery_failure_surfaces_server_error
    stdout, stderr, status = run_cli("--urls", "json://localhost:1", "-b", "smoke")

    detail = "expected delivery-failure exit, got status=#{status.exitstatus} stdout=#{stdout} stderr=#{stderr}"

    refute_predicate status, :success?, detail
    assert_match(/HTTP 424/, stderr, detail)
  end

  def test_stateless_send_succeeds_with_reachable_target
    urls = ENV.fetch("APPRISE_TEST_URLS") do
      skip "set APPRISE_TEST_URLS to a deliverable apprise URL to run the success-path send"
    end

    stdout, stderr, status = run_cli("--urls", urls, "-b", "smoke")

    detail = "expected success, got status=#{status.exitstatus} stdout=#{stdout} stderr=#{stderr}"

    assert_predicate status, :success?, detail
  end

  private

  def run_cli(*)
    root = File.expand_path("../..", __dir__)
    Open3.capture3("ruby", "-Ilib", "exe/apprise-notify", *, chdir: root)
  end
end
