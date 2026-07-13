# frozen_string_literal: true

require "test_helper"
require "apprise_api/cli"
require "stringio"

class CLITest < Minitest::Test
  class FakeNotifications
    attr_reader :stateless_calls, :stateful_calls

    def initialize(error: nil)
      @stateless_calls = []
      @stateful_calls = []
      @error = error
    end

    def send_stateless(**kwargs)
      raise @error if @error

      @stateless_calls << kwargs
      { "ok" => true }
    end

    def send_stateful(key, **kwargs)
      raise @error if @error

      @stateful_calls << [key, kwargs]
      { "ok" => true }
    end
  end

  class FakeClient
    attr_reader :notifications

    def initialize(error: nil)
      @notifications = FakeNotifications.new(error: error)
    end
  end

  def run_cli(argv, client: FakeClient.new)
    out = StringIO.new
    err = StringIO.new
    code = Apprise::CLI.new(client: client, output: out, error_output: err).run(argv)
    [code, out.string, err.string, client]
  end

  def test_requires_a_body
    code, _out, err, = run_cli([])

    refute_equal 0, code
    assert_match(/body is required/, err)
  end

  def test_stateless_send_with_urls_and_body
    code, out, _err, client = run_cli(["-b", "hello", "--urls", "mailto://a,slack://b"])

    assert_equal 0, code
    call = client.notifications.stateless_calls.first

    assert_equal "hello", call[:body]
    assert_equal "mailto://a,slack://b", call[:urls]
    assert_match(/sent/i, out)
  end

  def test_stateful_send_with_key_never_passes_urls
    client = FakeClient.new
    code, = run_cli(["--key", "my-app", "-b", "hello"], client: client)

    assert_equal 0, code
    key, kwargs = client.notifications.stateful_calls.first

    assert_equal "my-app", key
    assert_equal "hello", kwargs[:body]
    refute kwargs.key?(:urls)
    assert_empty client.notifications.stateless_calls
  end

  def test_positional_body_argument
    client = FakeClient.new
    code, = run_cli(["some message body"], client: client)

    assert_equal 0, code
    assert_equal "some message body", client.notifications.stateless_calls.first[:body]
  end

  def test_title_tag_type_format_passthrough
    client = FakeClient.new
    run_cli(
      ["--key", "my-app", "-b", "hi", "-t", "Title", "--tag", "devops", "--type", "success", "--format", "markdown"],
      client: client
    )

    _key, kwargs = client.notifications.stateful_calls.first

    assert_equal "Title", kwargs[:title]
    assert_equal "devops", kwargs[:tag]
    assert_equal "success", kwargs[:type]
    assert_equal "markdown", kwargs[:format]
  end

  def test_help_flag_prints_usage_and_exits_zero
    code, out, = run_cli(["-h"])

    assert_equal 0, code
    assert_match(/Usage: apprise-notify/, out)
  end

  def test_parse_error_reports_and_exits_nonzero
    code, _out, err, = run_cli(["--bogus-flag"])

    refute_equal 0, code
    refute_empty err
  end

  def test_client_error_is_caught_and_reported
    client = FakeClient.new(error: Apprise::HTTPError.new(status: 500, body: "boom"))
    code, _out, err, = run_cli(["-b", "hi", "--urls", "mailto://a"], client: client)

    assert_equal 1, code
    assert_match(/boom|HTTP 500/, err)
  end

  def test_success_prints_confirmation_and_exits_zero
    code, out, = run_cli(["-b", "hi", "--urls", "mailto://a"])

    assert_equal 0, code
    assert_match(/notification sent/i, out)
  end
end
