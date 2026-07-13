# frozen_string_literal: true

require "test_helper"

class ServerTest < Minitest::Test
  def test_details_returns_raw_hash
    fake = TestSupport::FakeAdapter.new
    fake.stub_get("details", { "slack" => { "enabled" => true } })
    client = client_with_fake_adapter(fake)

    assert_equal({ "slack" => { "enabled" => true } }, client.server.details)
  end

  def test_status_returns_typed_status
    fake = TestSupport::FakeAdapter.new
    fake.stub_get(
      "status",
      {
        attach_lock: false,
        config_lock: false,
        status: {
          persistent_storage: true,
          can_write_config: true,
          can_write_attach: true,
          details: ["OK"]
        }
      }
    )
    client = client_with_fake_adapter(fake)

    status = client.server.status

    assert_instance_of Apprise::Types::Status, status
    refute status.attach_lock
    refute status.config_lock
    assert_instance_of Apprise::Types::StatusDetail, status.status
    assert status.status.persistent_storage
    assert_equal ["OK"], status.status.details
  end
end
