# frozen_string_literal: true

require "test_helper"

class UrlsTest < Minitest::Test
  def test_list_returns_typed_listing
    fake = TestSupport::FakeAdapter.new
    fake.stub_get(
      "json/urls/my-app",
      {
        tags: %w[devops admin],
        urls: [
          { url: "slack://TokenA/TokenB/TokenC", tags: %w[devops admin] },
          { url: "mailto://user:pass@gmail.com", tags: ["me"] }
        ]
      }
    )
    client = client_with_fake_adapter(fake)

    listing = client.urls.list("my-app")

    assert_equal %w[devops admin], listing.tags
    assert_equal 2, listing.urls.size
    assert_instance_of Apprise::Types::UrlEntry, listing.urls.first
    assert_equal "slack://TokenA/TokenB/TokenC", listing.urls.first.url
    assert_equal %w[devops admin], listing.urls.first.tags
  end

  def test_list_returns_nil_when_no_config_exists
    fake = TestSupport::FakeAdapter.new
    fake.stub_get("json/urls/missing", nil, status: 204)
    client = client_with_fake_adapter(fake)

    assert_nil client.urls.list("missing")
  end

  def test_list_passes_privacy_and_tag_params
    fake = TestSupport::FakeAdapter.new
    fake.stub_get("json/urls/my-app?privacy=1&tag=devops", { tags: [], urls: [] })
    client = client_with_fake_adapter(fake)

    listing = client.urls.list("my-app", privacy: true, tag: "devops")

    assert_equal [], listing.tags
  end
end
