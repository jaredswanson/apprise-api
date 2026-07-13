# frozen_string_literal: true

require "test_helper"

class ConfigsTest < Minitest::Test
  def test_add_posts_urls
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("add/my-app", { ok: true })
    client = client_with_fake_adapter(fake)

    result = client.configs.add("my-app", urls: "slack://Token/Path")

    assert_equal({ "ok" => true }, result)
  end

  def test_add_posts_config_with_format
    fake = TestSupport::FakeAdapter.new
    captured = nil
    fake.stub_post_capturing("add/my-app", ->(env) { captured = env })
    client = client_with_fake_adapter(fake)

    client.configs.add("my-app", config: "urls: []", format: "yaml")

    body = JSON.parse(captured.request_body)

    assert_equal "urls: []", body["config"]
    assert_equal "yaml", body["format"]
    refute body.key?("urls")
  end

  def test_delete_posts_to_del
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("del/my-app", { ok: true })
    client = client_with_fake_adapter(fake)

    assert_equal({ "ok" => true }, client.configs.delete("my-app"))
  end

  def test_get_posts_to_get
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("get/my-app", { config: "urls: []" })
    client = client_with_fake_adapter(fake)

    assert_equal({ "config" => "urls: []" }, client.configs.get("my-app"))
  end

  def test_get_returns_nil_when_no_config_exists
    fake = TestSupport::FakeAdapter.new
    fake.stub_post("get/missing", nil, status: 204)
    client = client_with_fake_adapter(fake)

    assert_nil client.configs.get("missing")
  end
end
