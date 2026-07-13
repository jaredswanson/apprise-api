# frozen_string_literal: true

require "test_helper"

class NotificationsTest < Minitest::Test
  def test_send_stateless_posts_to_notify
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("notify/", { ok: true })
    client = client_with_fake_adapter(fake)

    result = client.notifications.send_stateless(urls: "mailto://user:pass@gmail.com", body: "hi")

    assert_equal({ "ok" => true }, result)
  end

  def test_send_stateless_joins_array_of_urls
    fake = TestSupport::FakeAdapter.new
    captured = nil
    fake.stub_post_capturing("notify/", ->(env) { captured = env })
    client = client_with_fake_adapter(fake)

    client.notifications.send_stateless(urls: %w[mailto://a slack://b], body: "hi")

    assert_equal "mailto://a,slack://b", JSON.parse(captured.request_body)["urls"]
  end

  def test_send_stateful_posts_to_notify_with_key
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("notify/my-app", { ok: true })
    client = client_with_fake_adapter(fake)

    result = client.notifications.send_stateful("my-app", body: "hi", type: "success", tag: "devops")

    assert_equal({ "ok" => true }, result)
  end

  def test_send_stateful_returns_nil_when_no_config_for_key
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("notify/missing", nil, status: 204)
    client = client_with_fake_adapter(fake)

    assert_nil client.notifications.send_stateful("missing", body: "hi")
  end

  def test_send_stateful_raises_on_notification_failure
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("notify/my-app", { error: "failed" }, status: 424)
    client = client_with_fake_adapter(fake)

    error = assert_raises(Apprise::HTTPError) { client.notifications.send_stateful("my-app", body: "hi") }
    assert_equal 424, error.status
  end
end
