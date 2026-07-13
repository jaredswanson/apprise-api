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

  def test_stateless_send_via_executable_exits_zero
    root = File.expand_path("../..", __dir__)
    stdout, stderr, status = Open3.capture3(
      "ruby", "-Ilib", "exe/apprise-notify", "--urls", "json://localhost:1", "-b", "smoke",
      chdir: root
    )

    detail = "expected success, got status=#{status.exitstatus} stdout=#{stdout} stderr=#{stderr}"

    assert_predicate status, :success?, detail
  end
end
