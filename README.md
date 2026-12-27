# apprise-api

A Ruby client for [caronc/apprise-api](https://github.com/caronc/apprise-api) —
the HTTP server wrapper around the [Apprise](https://github.com/caronc/apprise)
notification library. Send notifications to 100+ services, and manage
persistent per-key configuration, over a small typed Ruby interface.

## Installation

Add to your Gemfile:

```ruby
gem "apprise-api"
```

Or install directly:

```
$ gem install apprise-api
```

## Quick start

```ruby
require "apprise_api"

client = Apprise::Client.new(base_url: "https://apprise.example.com")

# Stateless: pass destination URL(s) on every call
client.notifications.send_stateless(
  urls: "mailto://user:pass@gmail.com",
  body: "Deploy finished",
  title: "CI"
)

# Stateful: configure once, then just send by key
client.configs.add("my-app", urls: "slack://Token/Path")
client.notifications.send_stateful("my-app", body: "Deploy finished", type: "success")
```

## Authentication setup

Upstream apprise-api has **no built-in authentication** — "by design," per
its own README. If your deployment is fronted by a reverse proxy that
enforces an API key header, pass it explicitly or via environment variable:

```ruby
client = Apprise::Client.new(
  base_url: "https://apprise.example.com",
  api_key: ENV["APPRISE_API_KEY"],   # default header: X-Api-Key
  auth_header: "X-Custom-Header"     # optional override
)
```

Environment variable fallbacks (used when the corresponding kwarg is omitted):

| kwarg          | env var             |
|----------------|----------------------|
| `base_url:`    | `APPRISE_BASE_URL`  |
| `api_key:`     | `APPRISE_API_KEY`   |

`base_url` is required (raises `Apprise::ConfigurationError` if missing from
both the constructor and the environment). When `api_key` is nil, no auth
header is sent at all.

For this project's own deployment: the API key lives in credvault at
`ovh-prod/apprise/prod/api-key`, and the deployed `base_url` is host-local on
the OVH box (not publicly routable) — fetch the key via the credvault CLI
before configuring a client against that instance.

## Resources

### `client.notifications`

```ruby
# POST /notify — stateless
client.notifications.send_stateless(
  body: "message",       # required
  urls: "mailto://...",  # String or Array<String>; comma-joined
  title: "optional title",
  type: "success",       # info | success | warning | failure
  format: "markdown"     # text | markdown | html
)

# POST /notify/{key} — stateful
client.notifications.send_stateful(
  "my-app",
  body: "message",       # required
  title: nil,
  type: nil,
  tag: "devops",         # comma (OR) / space (AND) tag filter
  format: nil
)
```

Both return the parsed response body (a `Hash`), or `nil` for a 204 response
(stateful send against a key with no configuration).

### `client.configs`

```ruby
client.configs.add("my-app", urls: "slack://Token/Path")
client.configs.add("my-app", config: yaml_text, format: "yaml")
client.configs.delete("my-app")
client.configs.get("my-app") # raw config content, or nil if none exists (204)
```

### `client.urls`

```ruby
listing = client.urls.list("my-app", privacy: true, tag: "devops")
listing.tags        #=> ["devops", "admin"]
listing.urls.first  #=> #<data Apprise::Types::UrlEntry url="slack://...", tags=["devops"]>
```

Returns `nil` if no configuration exists for the key (204).

### `client.server`

```ruby
client.server.details #=> Hash of supported services/plugins (large, unshaped)
client.server.status  #=> #<data Apprise::Types::Status attach_lock=false, config_lock=false, status=#<data ...>>
```

## Error handling

```ruby
begin
  client.notifications.send_stateful("missing-key", body: "hi")
rescue Apprise::NotFoundError => e
  # 404
rescue Apprise::HTTPError => e
  e.status # HTTP status code
  e.body   # parsed response body
rescue Apprise::ConnectionError => e
  # network failure (DNS, refused, timeout)
rescue Apprise::ConfigurationError => e
  # missing base_url
end
```

Note: apprise-api uses `204 No Content` (not `404`) to signal "no
configuration exists for this key" on the stateful notify, config `get`, and
URL-listing endpoints. Those resource methods return `nil` in that case
rather than raising.

## CLI

`apprise-notify` sends a single notification from the command line.

```
$ apprise-notify -b "message" --urls mailto://user:pass@gmail.com   # stateless
$ apprise-notify --key my-app -b "message"                          # stateful
```

Flags:

| flag                  | meaning                                            |
|------------------------|-----------------------------------------------------|
| `-b`, `--body BODY`   | message content (or pass as a positional argument) |
| `-t`, `--title TITLE` | message heading                                    |
| `--tag TAG`           | target URLs by tag (stateful only); required if the server config is locked |
| `--type TYPE`         | `info`, `success`, `warning`, or `failure`         |
| `--format FORMAT`     | `text`, `markdown`, or `html`                      |
| `--urls URLS`         | comma-separated target URLs (stateless notify)     |
| `--key KEY`           | persisted configuration key (stateful notify)      |
| `-h`, `--help`        | show usage                                         |

`--key` sends via `POST /notify/{key}` (stateful); omitting it sends via
`POST /notify` (stateless), using `--urls`. Configuration (`base_url`,
`api_key`) is read from the environment, same as `Apprise::Client.new`.

### A locked server requires a tag

If the server runs with `APPRISE_CONFIG_LOCK=yes`, every stateful send must
name a tag. Server images since about 2026-09-27 enforce this.

```
$ apprise-notify --key my-app --tag ops -b "message"
```

```ruby
client.notifications.send_stateful("my-app", body: "message", tag: "ops")
```

The target in the server's config file must have the same tag, for example
`ops=slack://Token/Path`.

| result | meaning                                                        |
|--------|----------------------------------------------------------------|
| 400    | no tag sent, or the tag is `all`                               |
| 424    | the tag matches no target, or the target did not accept the message |

## Testing

```
$ bundle install
$ rake test
```

Contract tests use an in-memory fake Faraday adapter (no live network).
Integration tests under `test/integration/` are skipped unless
`APPRISE_BASE_URL` is set in the environment.
