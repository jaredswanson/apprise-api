# Changelog

## Unreleased

- Documented in the README and `--help` that a stateful send must name a tag
  when the server runs with `APPRISE_CONFIG_LOCK=yes`.

## 0.2.0

- Added `apprise-notify` CLI executable (ported/redesigned from the retired
  `apprise` gem's `AppriseClient`-based CLI to call this gem's
  `Apprise::Client#notifications` API instead). Supports stateless sends
  (`--urls`) and stateful sends (`--key`), with `-b`/`--body`, `-t`/`--title`,
  `--tag`, `--type`, `--format`, and `-h`/`--help` flags; a positional
  argument is accepted as a body fallback.

## 0.1.0

- Initial release: `Apprise::Client` for [caronc/apprise-api](https://github.com/caronc/apprise-api).
- `notifications` resource: `#send_stateless` (`POST /notify`), `#send_stateful`
  (`POST /notify/{key}`).
- `configs` resource: `#add` (`POST /add/{key}`), `#delete` (`POST /del/{key}`),
  `#get` (`POST /get/{key}`).
- `urls` resource: `#list` (`GET /json/urls/{key}`) — typed
  `Types::UrlListing`/`Types::UrlEntry`.
- `server` resource: `#details` (`GET /details`, raw Hash), `#status`
  (`GET /status`, typed `Types::Status`/`Types::StatusDetail`).
- Error hierarchy: `Error`, `ConfigurationError`, `ConnectionError`,
  `HTTPError` (status + body), `NotFoundError`.
- Optional API-key header support (`api_key:`/`APPRISE_API_KEY`,
  `auth_header:`, default `X-Api-Key`) for deployments fronted by a proxy —
  upstream apprise-api itself has no built-in authentication.
