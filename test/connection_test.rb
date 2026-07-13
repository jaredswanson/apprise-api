# frozen_string_literal: true

require "test_helper"

class ConnectionTest < Minitest::Test
  def test_get_returns_parsed_body_on_success
    fake = TestSupport::FakeAdapter.new
    fake.stub_get("status", { status: "ok" })
    client = client_with_fake_adapter(fake)

    assert_equal({ "status" => "ok" }, client.connection.get("status"))
  end

  def test_post_sends_api_key_header_when_configured
    fake = TestSupport::FakeAdapter.new
    captured_env = nil
    fake.stub_post_capturing("notify/my-key", ->(env) { captured_env = env })
    client = client_with_fake_adapter(fake, api_key: "secret-key")

    client.connection.post("notify/my-key", { body: "hi" })

    assert_equal "secret-key", captured_env.request_headers["X-Api-Key"]
  end

  def test_no_auth_header_sent_when_no_api_key
    fake = TestSupport::FakeAdapter.new
    captured_env = nil
    fake.stub_post_capturing("notify/my-key", ->(env) { captured_env = env })
    client = client_with_fake_adapter(fake)

    client.connection.post("notify/my-key", { body: "hi" })

    refute captured_env.request_headers.key?("X-Api-Key")
  end

  def test_returns_nil_for_no_content_response
    fake = TestSupport::FakeAdapter.new
    fake.stub_get("json/urls/missing-key", nil, status: 204)
    client = client_with_fake_adapter(fake)

    assert_nil client.connection.get("json/urls/missing-key")
  end

  def test_raises_not_found_error_for_missing_resource
    fake = TestSupport::FakeAdapter.new
    fake.stub_get("status", { error: "nope" }, status: 404)
    client = client_with_fake_adapter(fake)

    error = assert_raises(Apprise::NotFoundError) { client.connection.get("status") }
    assert_equal 404, error.status
  end

  def test_raises_http_error_for_other_non_success_statuses
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("notify/my-key", { error: "failed" }, status: 424)
    client = client_with_fake_adapter(fake)

    error = assert_raises(Apprise::HTTPError) { client.connection.post("notify/my-key", { body: "hi" }) }
    assert_equal 424, error.status
    assert_equal({ "error" => "failed" }, error.body)
  end
end
