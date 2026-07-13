# frozen_string_literal: true

module Apprise
  module Resources
    # Persistent configuration management (/add, /del, /get).
    class Configs < Base
      # POST /add/{key} — save persistent config.
      #
      # @param key [String] 1-128 alphanumeric characters, underscore, dash
      # @param urls [String, Array<String>, nil] Apprise URL(s) to store
      # @param config [String, nil] YAML or TEXT configuration content
      # @param format [String, nil] "text" or "yaml" — required when +config+ is given
      # @return [Hash, nil] the parsed response body
      def add(key, urls: nil, config: nil, format: nil)
        payload = compact(urls: join_urls(urls), config: config, format: format)
        connection.post("add/#{key}", payload)
      end

      # POST /del/{key} — remove persistent configuration.
      #
      # @param key [String]
      # @return [Hash, nil] the parsed response body
      def delete(key)
        connection.post("del/#{key}")
      end

      # POST /get/{key} — retrieve stored configuration content, for use
      # with the Apprise CLI or AppriseConfig().
      #
      # @param key [String]
      # @return [String, Hash, nil] the raw configuration content, or nil
      #   if no configuration exists for +key+ (204)
      def get(key)
        connection.post("get/#{key}")
      end

      private

      def join_urls(urls)
        return nil if urls.nil?

        Array(urls).join(",")
      end
    end
  end
end
