# frozen_string_literal: true

require "test_helper"

class ConfigurationTest < Minitest::Test
  ENV_KEYS = %w[APPRISE_BASE_URL APPRISE_API_KEY].freeze

  def setup
    super
    @saved_env = ENV_KEYS.to_h { |k| [k, ENV.fetch(k, nil)] }
    ENV_KEYS.each { |k| ENV.delete(k) }
  end

  def teardown
    @saved_env.each { |k, v| v.nil? ? ENV.delete(k) : ENV[k] = v }
    super
  end

  def test_raises_when_no_base_url_anywhere
    error = assert_raises(Apprise::ConfigurationError) { Apprise::Configuration.new }
    assert_match(/base URL/, error.message)
  end

  def test_explicit_base_url_wins_over_env
    ENV["APPRISE_BASE_URL"] = "https://env.example.com"

    config = Apprise::Configuration.new(base_url: "https://explicit.example.com")

    assert_equal "https://explicit.example.com", config.base_url
  end

  def test_falls_back_to_env_base_url
    ENV["APPRISE_BASE_URL"] = "https://env.example.com"

    config = Apprise::Configuration.new

    assert_equal "https://env.example.com", config.base_url
  end

  def test_base_url_trailing_slash_is_stripped
    config = Apprise::Configuration.new(base_url: "https://x.example.com/")

    assert_equal "https://x.example.com", config.base_url
  end

  def test_no_api_key_means_unauthenticated
    config = Apprise::Configuration.new(base_url: "https://x.example.com")

    refute_predicate config, :authenticated?
    assert_nil config.api_key
  end

  def test_explicit_api_key_wins_over_env
    ENV["APPRISE_API_KEY"] = "env-key"

    config = Apprise::Configuration.new(base_url: "https://x.example.com", api_key: "explicit-key")

    assert_equal "explicit-key", config.api_key
    assert_predicate config, :authenticated?
  end

  def test_falls_back_to_env_api_key
    ENV["APPRISE_API_KEY"] = "env-key"

    config = Apprise::Configuration.new(base_url: "https://x.example.com")

    assert_equal "env-key", config.api_key
  end

  def test_default_auth_header
    config = Apprise::Configuration.new(base_url: "https://x.example.com")

    assert_equal "X-Api-Key", config.auth_header
  end

  def test_custom_auth_header
    config = Apprise::Configuration.new(base_url: "https://x.example.com", auth_header: "X-Custom")

    assert_equal "X-Custom", config.auth_header
  end

  def test_default_timeout
    config = Apprise::Configuration.new(base_url: "https://x.example.com")

    assert_equal 30, config.timeout
  end
end
