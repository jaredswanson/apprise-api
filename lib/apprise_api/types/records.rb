# frozen_string_literal: true

module Apprise
  module Types
    # A single configured Apprise URL, as returned by GET /json/urls/{key}.
    UrlEntry = Data.define(:url, :tags)

    # The full response of GET /json/urls/{key}.
    UrlListing = Data.define(:tags, :urls)

    # The nested `status` object within GET /status.
    StatusDetail = Data.define(:persistent_storage, :can_write_config, :can_write_attach, :details)

    # The response of GET /status.
    Status = Data.define(:attach_lock, :config_lock, :status)
  end
end
