# frozen_string_literal: true

require "optparse"

module Apprise
  # Command-line entry point for `exe/apprise-notify`. Not required by
  # lib/apprise_api.rb — library consumers shouldn't pull in optparse.
  class CLI
    # Parsed command-line options.
    Options = Data.define(:body, :title, :tag, :type, :format, :urls, :key, :help)

    USAGE = "Usage: apprise-notify [options] [body]"
    MISSING_BODY_MESSAGE = "apprise-notify: a message body is required (--body/-b, or as a positional argument)"

    # Raised internally when option parsing fails, to unify with the
    # standard error-reporting path in #run.
    class ParseFailure < StandardError; end

    def initialize(client: nil, output: $stdout, error_output: $stderr)
      @client = client
      @output = output
      @error_output = error_output
    end

    def run(argv)
      options, positional = parse(argv)
      return 0 if options.help

      body = options.body || positional.first
      return report_error(MISSING_BODY_MESSAGE) if blank?(body)

      send_notification(options, body)
      @output.puts "notification sent"
      0
    rescue ParseFailure, Apprise::Error => e
      report_error("apprise-notify: #{e.message}")
    end

    private

    def parse(argv)
      values = { body: nil, title: nil, tag: nil, type: nil, format: nil, urls: nil, key: nil, help: false }
      args = argv.dup
      build_parser(values).parse!(args)
      [Options.new(**values), args]
    rescue OptionParser::ParseError => e
      raise ParseFailure, e.message
    end

    def build_parser(values)
      OptionParser.new do |opts|
        opts.banner = USAGE
        opts.on("-b", "--body BODY", "Message content (or pass as a positional argument)") { |v| values[:body] = v }
        opts.on("-t", "--title TITLE", "Message heading") { |v| values[:title] = v }
        opts.on("--tag TAG", "Target URLs by tag (stateful only; required if the server config is locked)") do |v|
          values[:tag] = v
        end
        opts.on("--type TYPE", "info, success, warning, or failure") { |v| values[:type] = v }
        opts.on("--format FORMAT", "text, markdown, or html") { |v| values[:format] = v }
        opts.on("--urls URLS", "Comma-separated target URLs (stateless notify)") { |v| values[:urls] = v }
        opts.on("--key KEY", "Persisted configuration key (stateful notify)") { |v| values[:key] = v }
        opts.on("-h", "--help", "Show this help") do
          @output.puts opts
          values[:help] = true
        end
      end
    end

    def send_notification(options, body)
      client = @client || Apprise::Client.new
      if options.key
        client.notifications.send_stateful(
          options.key, body: body, title: options.title, tag: options.tag,
                       type: options.type, format: options.format
        )
      else
        client.notifications.send_stateless(
          body: body, urls: options.urls, title: options.title,
          type: options.type, format: options.format
        )
      end
    end

    def blank?(str)
      str.nil? || str.strip.empty?
    end

    def report_error(message)
      @error_output.puts message
      1
    end
  end
end
