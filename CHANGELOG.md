# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [3.24.0] - 2026-11-26

* Honor `to_inertia` on arrays and hashes nested in array props, and speed up partial reloads with nested `only` and `except` paths. Pass `ActiveSupport::OrderedOptions` as `options.to_h` to send its keys (@skryukov).
* Fix the Puma SSR plugin dying when Puma's cluster master reaps the SSR process: an already reaped process now counts as exited and is restarted instead of raising `Errno::ECHILD` in the plugin thread
* Stopping the Puma SSR plugin kills an SSR process that ignores `/shutdown` after 5 seconds, instead of waiting for it forever
* Let `ssr_runtime` carry arguments for the runtime, e.g. `"node --max-old-space-size=256"`
* Resolve nested `to_inertia` objects returned by prop types through their public projections instead of exposing internal instance variables, including deferred and partial responses (@thomasklemm)
* Send plain prop values that respond to `deferred?`, `once?` or `rescue?` as data instead of treating them as prop types, and resolve plain props with fewer allocations (@thomasklemm)
* Reduce controller configuration binding and plain-data prop scanning overhead without caching request-dependent configuration or changing prop evaluation order (@thomasklemm)
* Skip HTML escaping of Inertia JSON responses when the app sets `config.action_controller.escape_json_responses = false` (the Rails 8.1 default), as `render json:` does (@brodienguyen)
* Redact URL fragments containing sensitive parameters before DevTools stores URL headers or redirect locations. Harmless fragments and live redirect responses are unchanged (@thomasklemm)
* Read Inertia request headers by their Rack env keys in the renderer, as the middleware does (@thomasklemm)
* Embed cached props (`InertiaRails.cache` and `cache:` options) into the page as they are, instead of parsing the cached JSON and encoding it again on every request. This needs Active Support 8.1, which embeds `JSON::Fragment` values; with older versions, or an encoder that doesn't embed fragments, cached props work as before (@brodienguyen)
* Scaffold generator no longer produces enveloped requests using `transform` (@bknoles)
* Accept a block in `precognition!` and `precognition` to transform errors (@bknoles)
* Return precognition errors with dot-notated keys, so nested errors match the field names the client looks up (@bknoles)
* Add `flatten_errors` configuration option to flatten redirect errors to dot-notated keys; when unset, warn about errors it would change, as it will be enabled by default in 4.0 (@bknoles)
* Fix type errors in Svelte TypeScript scaffolds: props are typed with an annotation instead of `$props<T>()`, which current Svelte versions reject (@skryukov)
* Keep dot-notation prop keys that come before a closure or `to_inertia` object they extend, so `{ 'user.name' => 'J', user: -> { { id: 1 } } }` resolves the same in either order (@skryukov)
* Apply the `only` and `except` paths of partial reloads inside closures and prop types too, and send always props whole (@skryukov)
* Fix crashes with dot-notation prop keys over non-hash or String-keyed values, and with a defer group named as both a Symbol and a String (@skryukov)
* Resolve plain props faster (@skryukov)
* Add live props: `InertiaRails.live` and the `live:` option on deferred, optional, once, always and cached props subscribe a prop to an Action Cable stream, and `InertiaRails.broadcast` or `inertia_broadcasts` in a model reloads it on every page that shows it. Requires Inertia.js v3.11+. The testing helpers check the live props of a page with `have_live_props` and `assert_inertia_live_props` (@skryukov, @cole-robertson)

## [3.23.0] - 2026-10-16

* Accept a block in `inertia_ssr_head` for fallback head elements, rendered when the response isn't server-side rendered, like inertia-laravel's `<x-inertia::head>` (@skryukov)
* Add `config.convert_fragment_redirects` (off by default and enabled by the installer, requires Inertia.js v3) to keep URL fragments on Inertia redirects: a same-origin redirect to a URL with a fragment becomes a `409` response with the `X-Inertia-Redirect` header, which the client follows with a regular Inertia visit (@skryukov)
* Add the `preserve_big_integers` option (config, `inertia_config` and render option), which sends integers outside JavaScript's safe range as `{"$bigint": "..."}` markers that Inertia.js v3.8+ turns into `BigInt` values. The testing helpers turn them back into integers (@skryukov)
* Leave `encryptHistory` and `clearHistory` out of the page object when they are `false`, like inertia-laravel 3.x. Clients treat a missing key as `false`; specs that compare the full page JSON need updating (@skryukov)
* Always escape the initial page JSON in the `<script>` element instead of relying on `ActiveSupport.escape_html_entities_in_json` being on. With that setting off, a prop containing `</script>` could break out of the element (@skryukov)
* Add `config.ssr_timeout` (default 10 seconds) for SSR requests, instead of `Net::HTTP`'s 60 seconds, so a stuck SSR server can't hold a request for a minute (@skryukov)
* Fix SSR failing with a 500 when `ssr_url` ends with a slash (@skryukov)
* Send `X-Inertia-Version` with the stale-version `409` response, so Inertia.js v3.6+ can skip the reload on background requests such as polling (@skryukov)
* Keep flash messages when a stale asset version forces a page refresh, instead of losing them (@skryukov)
* Fix dot-notated prop keys (`'auth.user' => ...`) passed to `render` or `inertia_share` reaching the client as a literal key instead of nested props (@skryukov)
* Fix an app's `rescue_from StandardError` turning Precognition validation responses into error pages. `InertiaRails::PrecognitionResponse` now inherits from `Exception`, so bare `rescue` clauses and `Rails.error.handle` no longer swallow it either; code that caught it as a `StandardError` must rescue it by name (@skryukov)
* Add `Precognition` to the `Vary` header of responses from actions that call `precognition!` or `precognition`, like Laravel, so HTTP caches keep validation responses apart from regular ones (@skryukov)
* Fix `InertiaRails.scroll` merge metadata ignoring the infinite scroll merge intent since 3.19.0: loading the previous page appended its items instead of prepending them, and a `wrapper:` prop replaced the loaded items instead of merging into the wrapped key. A scroll prop shared via `inertia_share` no longer collects duplicate merge paths on every request (@skryukov)
* Fix once props missing from partial reloads that only list `except`: the client's already-loaded once props are skipped on full visits only, as in inertia-laravel (@skryukov)
* Skip `to_inertia` for objects a partial reload doesn't include, instead of serializing them and dropping the result (@skryukov)
* Expose `@_inertia_page` to views on SSR responses (@onk)
* Add [Inertia DevTools](https://inertiajs.com/docs/v3/advanced/devtools) support: record requests in development (or those `config.devtools.authorize` approves elsewhere), expose the read API the browser extension reads, and configure it under `config.devtools` (@mattwigham and @skryukov)
* Accept an object that responds to `to_inertia` as `props:`, as prop values already were. With `inertia_prop_sources`, it can also tell DevTools where it declared each prop (@skryukov)
* Fix `to_inertia` objects returned from a closure or a prop type's block, placed in an array, or returned from an `InertiaRails.cache` block being serialized with `as_json`, which sent the object's instance variables, such as the record it wraps, to the client. Cached prop keys move to `inertia_rails/@2/`, so entries written before this fix are never read again: every cached prop fills once after upgrading, and code that deletes cached props by their full key needs the new prefix. `ActiveSupport::OrderedOptions` is no longer mistaken for a serializer, which turned it into `null` (@skryukov)
* Add testing helpers for scroll props and once props (@onk)
* Skip the `XSRF-TOKEN` cookie entirely (and expire a stale one) on controllers using Rails 8.2's `:header_only` forgery protection strategy, which verifies requests via `Sec-Fetch-Site` and never reads authenticity tokens (@mattwigham)
* Skip setting `XSRF-TOKEN` cookie when Rails 8.2's `:header_only` CSRF strategy is on (@mattwigham)
* Add `config.server_head` to serialize meta tags as HTML strings into the `head` prop for the `serverHead` option of `createInertiaApp` (Inertia.js v3.5+), replacing the client-side cookbook component (@skryukov)
* Add `meta_title_template` configuration option — a callable applied to the `<title>` tag of server driven meta tags; it receives the current title (or `nil`) and can provide a default for pages without one (@skryukov)
* Add `ActiveSupport::Notifications` instrumentation: `render.inertia_rails`, `resolve_props.inertia_rails`, and `ssr.inertia_rails` events (@skryukov)
* Report SSR failures to the Rails error reporter (`source: "inertia_rails"`, `handled: true`) with the component, error type, hint, JS stack, and source location as context; skipped when `on_ssr_error` is configured or `ssr_raise_on_error` is enabled (@bknoles)
* Preserve the original exception as `cause` on `InertiaRails::SSRError`, so connection failures report the underlying error instead of only the wrapper (@bknoles)
* Convert external (cross-origin) redirects to Inertia location responses automatically (disable with `config.convert_external_redirects = false`), and add `redirect_to url, inertia: { full_page: true }` for same-origin redirects to non-Inertia endpoints (@skryukov)
* Fix `inertia_location` to redirect plain (non-Inertia) requests instead of responding `409 Conflict`, and stop stale asset versions from replacing location responses with a forced refresh (@skryukov)
* Fix partial reloads addressing array elements by index (`only: ['rows.0.name']`) dropping the elements they did not name, which shifted every later element onto the wrong path. Unrequested elements now keep their slot as a placeholder (`{}` for an element written as a Hash, `null` otherwise) and are never evaluated, and an indexed `only`/`except` path is now applied to arrays of plain hashes too (@skryukov)
* Fix meta tags ignoring per-controller `use_data_inertia_head_attribute` set via `inertia_config` (@skryukov)
* Use SHA256 instead of MD5 for generated meta tag head keys (@skryukov)
* Restart the SSR server promptly in the Puma plugin when the process dies during boot, instead of polling a dead port for the full boot timeout (@skryukov)
* Fix `NoMethodError` raised when a request carrying the `X-Inertia` header reaches a non-Inertia controller such as an `ActionController::API` endpoint (@SAY-5)
* Fix stale flash notice and use idiomatic class in Vue scaffolds (@skryukov)
* Start the SSR server in the Puma plugin regardless of the global `ssr_enabled`, so SSR enabled per controller with `inertia_config` works (@bknoles)
* Add lefthook with pre-commit and pre-push hooks that mirror CI/CD checks (@bknoles)
* Add `default_title:` option to `inertia_meta_tags`, and render meta tags in the installer's layout instead of a plain `<title>` (@bknoles)
* Use `PATCH` instead of a method override header in scaffold edit forms with file uploads (@skryukov)

## [3.22.0] - 2026-07-17

* Only set the `XSRF-TOKEN` cookie on HTML and XHR responses. Other responses no longer carry a `Set-Cookie` that keeps CDNs from caching them — notably ActiveStorage's images, since its controllers also inherit from `ActionController::Base` (@acetinick)
* Add `xsrf_cookie_refresh` configuration option. Set to `:lazy` to skip rewriting the `XSRF-TOKEN` cookie on safe requests when a valid cookie is already present, keeping conditionally cached (`ETag`/`304`) responses free of `Set-Cookie` churn (@darkamenosa)
* Fix `inertia: { errors: }` and `inertia: { clear_history: }` being discarded when `redirect_to` is given an explicit non-302 status such as `status: :see_other` (303/307/308) (@skryukov)
* Fix cross-variant `304 Not Modified` responses under HTTP conditional caching (`fresh_when` / `stale?`) by folding the Inertia request headers into the ETag, so HTML, JSON, and partial-reload representations of the same URL no longer share a validator (@skryukov)
* Generate controller views at the paths resolved by `render inertia: true` (@oiahoon)
* Add `@inertiajs/core` as a direct dev dependency in the TypeScript install generator, so pnpm exposes the adapter types that `globals.d.ts` augments (@heyrobertchang)
* Fix option handling in the `inertia` routes helper: user-supplied `defaults:` no longer replace the component (previously producing `component: null` responses), the route-to-component pair no longer leaks into `params`, and additional String-keyed pairs define routes instead of being silently dropped (@skryukov)
* Raise a clear error when `parent_controller` does not inherit from `ActionController::Base` instead of an opaque `NoMethodError` (@skryukov)
* Add static `props:` support to the `inertia` routes helper: `inertia 'about' => 'About', props: { title: 'About us' }` (@skryukov)
* Deduplicate `X-Inertia` in the `Vary` response header (@skryukov)

## [3.21.2] - 2026-06-09

* Add `rescue: true` option to `InertiaRails.defer` to rescue and report exceptions raised while resolving a deferred prop (@skryukov)
* Add CSP nonce to the initial page script when needed (@nicholaspufal)
* Fix Vite install to use the configured package manager in the generator (@akicho8)
* Fix TypeScript packages installed as dependencies instead of devDependencies (@alec-c4)

## [3.21.1] - 2026-05-19

* Specify initializer run order for middleware insertion to avoid frozen middleware stack errors on Rails 8.1+ (@julik)
* Set an explicit `formats: :html` when rendering Inertia responses (@agrobbin)
* Use `params.expect` instead of `params.require(...).permit(...)` in scaffold generator and docs (@tyrro)
* Add railsfullstack.com to Awesome page (@code-creativeapps)

## [3.21.0] - 2026-04-14

* Skip excluded hash props on partial reloads (@erickreutz)
* Fix Vite plugin insertion order in install generator (@onk)
* Fix typo in `inertia()` plugin configuration example in docs (@onk)
* Better SSR Puma plugin lookup defaults (@skryukov)
* Add prop-level caching and caching documentation (@skryukov)
* Skip session cleanup in middleware when session was never loaded (@khamusa)
* Support `layout` option in `render inertia:` calls (@skryukov)

## [3.20.0] - 2026-04-04

* Fix partial reload filtering with arrays
* Docs update for the v3.0 upgrade
* Add plugin for Puma so that SSR Just Works in production for apps using Puma

## [3.19.0] - 2026-03-25

* Upgrades to support Inertia.js 3.x! All thanks to @skyrukov!
* Improvements to renderer code structure
* Improved `inertia_share` implementation, including an instance method to go alongside the class method
* Better SSR in development
* Docs updates
* Support nested deferred/optional props
* ...and more!

## [3.18.0] - 2026-03-11

* New (super awesome) landing page design (seriously, go look at the animated graphic) (@skryukov)
* Convert `_inertia_meta` to Hash in props for testing (@greendrop)
* Make InertaRails.scroll props deferable (@skyrukov)
* Add `withAllErrors` as default (@skyrukov)
* Improved testing with `evaluate_optional_props` (@skyrukov)
* Add Railsified Precognition support (@skyrukov)

## [3.17.0] - 2026-02-04

* Add support for use_data_inertia_head_attribute configuration option (@greendrop)
* Fix for exception pages in Rails 8.2 (@feliperaul)
* Improved test helpers for both RSpec and Minitest (@skryukov)
* Add Calm Companies to Awesome page (@raulpopadineti)
* Clarify error bags in docs (@skryukov)
* A smattering of helpful docs updates (@skryukov)
* Fix vit binstub (@skryukov)

## [3.16.0] - 2025-12-30

* Fix optional once props (@skryukov)
* Support for new Flash API in Inertia.js page object (@skryukov)
* Generator improvements (@skryukov)
* Fix debug exceptions patch for Rails 8.2 (@crobbo)

## [3.15.0] - 2025-12-11

* Support for rendering initial page data in a script tag (@skryukov)
* Once props support (@skryukov)
* Fix file references in TypeScript templates (@bigmasonwang)

## [3.14.0] - 2025-11-27

Lots of quality of life improvements!

* OG Pilot in Awesome page (@raulpopadineti)
* Expose InertiaRails version (@capripot)
* Svelte improvements to install generators (@alec-c4)
* Add start kits to docs (@skryukov)
* Fix types in React install templates (@skryukov)
* Update docs with new inertia branding (@skryukov)
* Add protocol diagram (@skryukov)
* Fix forceIndicesArrayFormatInFormData in install generator (@skryukov)
* Add Kickstart templates to awesome page (@alec-c4)
* Improve generators for TypeScript users (@Andy9822)
* Update example pages to mimic Rails styling and appear at root path by default (@capripot)
* Update error types in install templates (@skryukov)

## [3.13.0] - 2025-11-19

* Update installers (@skryukov)
* Update scaffolds (@skryukov)
* Remove Svelte 4 option in installation generators (@skryukov)

## [3.12.1] - 2025-11-09

* Fix scroll props and deferred props for shared data (@bknoles)
* Deprecate the probably-no-actually-used-anywhere public readers on InertiaRails::Renderer (@bknoles)

## [3.12.0] - 2025-11-08

* Docs updates (@leenyburger, @skryukov, @bn-l)
* Reimplement devcontainers (@kieraneglin)
* Support for Inertia.js infinite scroll components (@skyrukov)
* New merge options (@skryukov)

## [3.11.0] - 2025-08-29

* Fix Svelte generator (@skryukov)
* Docs updates for SSR and 2.1.2 (@skryukov)
* Devcontainers for local dev (@kieraneglin)
* Add configurable prop transformation (@kieraneglin)
* Gradual deprecation of null errors because Inertis.js expects an empty object (@skryukov)
* Allow the more helpful UnknownFormat exception to raise when a static intertia route is requested with a non-HTML format (@skryukov)

## [3.10.0] - 2025-07-30

* llms.txt in docs (@brandonshar and @skryukov)
* Add support for deep merging merge props (@skryukov)
* Server managed meta tags (@bknoles and @skryukov)

## [3.9.0] - 2025-06-18

* Docs updates
* Add `parent_controller` configuration option for static Inertia routes

## [3.8.0] - 2025-04-12

* Docs updates
* Fix template detection for scaffolds using Tailwind 4 (#202)
* Improved inertia route helper (#201)
* RSpec tweaks
* Add inertia_rendering? helper method (#209)
* Add support for new client-side deep merging option (#213)

## [3.7.1] - 2025-04-01

* Docs updates
* Fix for namespaced static routes (@skyrukov)
* Fix for detecting tailwindcss in templates (@skyrukov)

## [3.7.0] - 2025-03-17

* Docs updates
* Configuration via ENV variables (#196, @skryukov)
* Routing improvements for the inertia routes helper (#195, @skryukov)
* When automatically determining the component path, the component name can now be omitted, instead of requiring `render inertia: true` (#199, @skryukov)

## [3.6.1] - 2025-02-04

* Install generator tweaks @skryukov
* Performance improvement for oj serialization users @alexspeller
* Doc updates @youyoumu
* Doc updates @pedroaugustoramalhoduarte
* Tailwind v4 support in install generators @arandilopez
* Various CI fixes @bknoles / @skryukov

## [3.6.0] - 2024-12-13

Support for the v2.0 Inertia.js release! It's a minor bump because there are no breaking changes!

Kudos to @skryukov and @PedroAugustoRamalhoDuarte for driving the features in this release!

* InertiaRails.defer for deferred props
* History encryption
* InertiaRails.merge for merge props
* InertiaRails.optional props (replaces lazy props in v2.0, InertiaRails.lazy now has a deprecation warning)

## [3.5.0] - 2024-11-29

* Add Algolia search for docs (#151, @skryukov)
* Add support for Always props (#152, @skryukov)
* Add support for :except in partial reloads (#152, @skryukov)
* CI fixes (#156, @bknoles)
* Support dot notation for :only partial reloads (#163, @bknoles)
* Avoid some monkey patching (#164, @adrianpacala)
* Upstream generators from inertia_rails-contrib (#158, @skryukov)
* Raise a deprecation warning instead of an exception if you pass a non-hashable to inertia errors (#168, @skryukov)

## [3.4.0] - 2024-11-02

* Inertia Rails documentation (@skryukov)
* Add specs for config refactor (#139)
* New feature: if/unless/only/except options for inertia_share. Enables per-action sharing! (#137, @skryukov)
* Bugfix: for inertia errors when using message_pack to serialize cookies. (#143, @BenMorganMY)
* Test Rails 7.2 in CI/CD (#145, @skryukov)
* Bring redirect behavior in line with Rails 7.0 behavior (#146, @skryukov)
* Gemspec cleanup (#149, @skryukov)

## [3.3.0] - 2024-10-27

* Refactor Inertia configuration into a controller class method. Thanks @ElMassimo!
* Documentation updates. Thanks @osbre and @austenmadden!
* Further fixes to the `Vary` header. Thanks @skryukov!
* Add configuration option for the component path in the renderer.

## [3.2.0] - 2024-06-19

* Refactor the internals of shared Inertia data to use controller instance variables instead of module level variables that run a higher risk of being leaked between requests. Big thanks to @ledermann for the initial work many years ago and to @PedroAugustoRamalhoDuarte for finishing it up!
* Change the Inertia response to set the `Vary` header to `X-Inertia` instead of `Accept`, Thanks @osbre!
* Always set the `XSRF-TOKEN` in an `after_action` request instead of only on non-Inertia requests. This fixes a bug where logging out (and resetting the session) via Inertia would create a CSRF token mismatch on a subsequent Inertia request (until you manually hard refreshed the page). Thanks @jordanhiltunen!

## [3.1.4] - 2024-04-28

* Reset Inertia shared data after each RSpec example where `inertia: true` is used. Thanks @coreyaus!
* Update Github Actions workflows to use currently supported Ruby/Rails versions. Thanks @PedroAugustoRamalhoDuarte!

## [3.1.3] - 2023-11-03

* Depend on railties instead of rails so that applications which only use pieces of Rails can avoid a full Rails installation. Thanks @BenMorganMY!

## [3.1.2] - 2023-09-26

* Fix `have_exact_props` RSpec matcher in the situation where shared props are defined in a lambda that outputs a hash with symbolized keys

## [3.1.1] - 2023-08-21

* Fix broken partial reloads caused by comparing a list of symbolized keys with string keys from HashWithIndifferentAccess

## [3.1.0] - 2023-08-21

### Features

* CSRF protection works without additional configuration now.
* Optional deep merging of shared props.

### Fixes

* Document Inertia headers. @buhrmi
* Documentation typo fix. @lujanfernaud
* Changelog URI fix. @PedroAugustoRamalhoDuarte

## [3.0.0] - 2022-09-22

* Allow rails layout to set inertia layout. Thanks @ElMassimo!
* Add the ability to set inertia props and components via rails conventions (see readme)

## [2.0.1] - 2022-07-12

* Fix for a middleware issue where global state could be polluted if an exception occurs in a request. Thanks @ElMassimo!

## [2.0.0] - 2022-06-20

* Fix an issue with Rails 7.0. Thanks @0xDing and @aviemet!
* Drop support for Rails 5.0 (and mentally, though not literally drop support for Rails < 6)

## [1.12.1] - 2022-05-09

* Allow inertia to take over after initial pageload when using ssr. Thanks @99monkey!

## [1.12.0] - 2022-05-04

* SSR!

## [1.11.1] - 2021-06-27

* Fixed thread safety in the middleware. Thanks @caifara!

## [1.11.0] - 2021-03-23

* Fixed the install generator. `installable?` was always returning false, preventing it from actually running.
* Added an install generator for Vue.

## [1.10.0] - 2021-03-22

* Added install generator to quickly add Inertia to existing rails apps via `rails inertia_rails:install:react`

## [1.9.2] - 2021-02-23

* Improve method for detecting whether a user used the RSpec helpers without adding `inertia: true` to the spec
* Emit a warning when expecting an Inertia response in RSpec and never reaching a `render inertia:` call

## [1.9.1] - 2021-02-10

* Define `redirect_to` and `redirect_back` as public methods for compatibility with other code using them

## [1.9.0] - 2021-01-17

* Added the same inertia awareness that redirect_to has to redirect_back

## [1.8.0] - 2020-12-08

* Add `inertia` route helper feature

## [1.7.1] - 2020-11-24

* Fix the definition for InertiaRails::Lazy to avoid an uninitialized constant error when booting an application.

## [1.7.0] - 2020-11-24

* Add support for "lazy" props while rendering. These are props that never compute on the initial page load. The only render during a partial update that calls for them explicitly.

## [1.6.0] - 2020-11-20

* Built in error sharing across redirects! adding `{ inertia: { errors: 'errors go here' } }` as an option in `redirect_to` will automatically feed an `errors` prop to whatever is rendered after the redirect.
* Set content type to json for Inertia responses
* Return the original response status with Inertia responses

## [1.5.0] - 2020-10-07

* Test against multiple Rails versions in Github Actions
* Add the `inertia_location` controller method that forces a full page refresh

## [1.4.1] - 2020-08-06

* Fixed a bug involving threadsafe versions and layouts

## [1.4.0] - 2020-07-09

* Fixed Ruby 2.7 deprecation warnings
* Added `inertia_partial?` method
* Fixed homepage in the gemspec
* Make the InertiaRails module data threadsafe

## [1.3.1] - 2020-02-20

* Fix a typo in the README (inertia only has 1 t!)

## [1.3.0] - 2020-01-28

### Added

* Added request.inertia? method

## [1.2.2] - 2020-01-21

### Fixed

* Added patches to allow Rails errors to show properly in the inertia modal
* Fixed a middleware issue caused by a breaking change in Rack v2.1.*

## [1.2.1] - 2019-12-6

### Fixed

* Change page url to use path instead of url
* Moved Inertia Share logic to a before_action to ensure it runs on every request

## [1.2.0] - 2019-11-1

### Added

* Added rspec helpers

### Fixed

* Make sure that `inertia_share` properties are reset before each request

## [1.1.0] - 2019-10-24

### Changed

* Switches mattr_accessor defaults to block syntax to allow pre Rails 5.2 compatibility

## [1.0.1] - 2019-10-23

### Fixed

* Allow `Intertia.share` within a controller to access controller methods

## [1.0.0] - 2019-10-09

* Initial release
