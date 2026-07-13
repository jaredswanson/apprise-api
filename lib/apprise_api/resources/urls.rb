# frozen_string_literal: true

module Apprise
  module Resources
    # URL inspection (/json/urls/{key}).
    class Urls < Base
      # GET /json/urls/{key} — list the URLs (and tags) configured under a key.
      #
      # @param key [String]
      # @param privacy [Boolean, nil] pass true to mask passwords/tokens
      # @param tag [String, nil] filter by comma-separated tags (default "all")
      # @return [Types::UrlListing, nil] nil if no configuration exists for +key+ (204)
      def list(key, privacy: nil, tag: nil)
        params = compact(privacy: privacy_param(privacy), tag: tag)
        hash = connection.get("json/urls/#{key}", params)
        return nil if hash.nil?

        Types::UrlListing.new(tags: hash["tags"], urls: build_types(Types::UrlEntry, hash["urls"]))
      end

      private

      def privacy_param(privacy)
        return nil if privacy.nil?

        privacy ? 1 : 0
      end
    end
  end
end
