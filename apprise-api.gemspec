# frozen_string_literal: true

require_relative "lib/apprise_api/version"

Gem::Specification.new do |spec|
  spec.name = "apprise-api"
  spec.version = Apprise::VERSION
  spec.authors = ["Jared Swanson"]
  spec.email = ["jaredmswanson@gmail.com"]

  spec.summary = "Ruby client for the apprise-api HTTP server"
  spec.description = "A Ruby gem providing a clean interface to caronc/apprise-api's HTTP endpoints " \
                     "(stateless and stateful notifications, persistent configuration management, " \
                     "URL inspection, and server status)."
  spec.homepage = "https://github.com/jaredswanson/apprise-api"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.glob("lib/**/*", base: __dir__) + Dir.glob("exe/*", base: __dir__) + %w[
    apprise-api.gemspec
    README.md
    CHANGELOG.md
    LICENSE
  ]
  spec.bindir = "exe"
  spec.executables = Dir.glob("exe/*", base: __dir__).map { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", "~> 2.0"
  spec.add_dependency "faraday-retry", "~> 2.0"
end
