# frozen_string_literal: true

module Apprise
  module Resources
    # Notification dispatch: both the stateless endpoint (caller supplies
    # destination URLs on every call) and the stateful endpoint (a
    # previously-{Configs#add}ed key supplies the destinations).
    class Notifications < Base
      # POST /notify — send without persistent configuration.
      #
      # @param urls [String, Array<String>] one or more Apprise URLs;
      #   arrays are comma-joined. Omit to fall back to the server's
      #   +APPRISE_STATELESS_URLS+ environment variable.
      # @param body [String] message content (required)
      # @param title [String, nil] message title
      # @param type [String, nil] "info", "success", "warning", or "failure"
      # @param format [String, nil] "text", "markdown", or "html"
      # @return [Hash, nil] the parsed response body, or nil for a 204
      def send_stateless(body:, urls: nil, title: nil, type: nil, format: nil)
        payload = compact(
          urls: join_urls(urls),
          body: body,
          title: title,
          type: type,
          format: format
        )
        connection.post("notify/", payload)
      end

      # POST /notify/{key} — send using a persisted configuration.
      #
      # @param key [String] the persistent configuration key
      # @param body [String] message content (required)
      # @param title [String, nil] message title
      # @param type [String, nil] "info", "success", "warning", or "failure"
      # @param tag [String, nil] filter by tag(s); comma (OR) / space (AND)
      # @param format [String, nil] "text", "markdown", or "html"
      # @return [Hash, nil] the parsed response body, or nil if no
      #   configuration exists for +key+ (204)
      def send_stateful(key, body:, title: nil, type: nil, tag: nil, format: nil)
        payload = compact(body: body, title: title, type: type, tag: tag, format: format)
        connection.post("notify/#{key}", payload)
      end

      private

      def join_urls(urls)
        return nil if urls.nil?

        Array(urls).join(",")
      end
    end
  end
end
