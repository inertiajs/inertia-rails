# frozen_string_literal: true

# stdlib
require 'digest/md5'
require 'json'
require 'net/http'

# modules
require_relative 'inertia_rails/version'
require_relative 'inertia_rails/configuration'
require_relative 'inertia_rails/current'
require_relative 'inertia_rails/errors'
require_relative 'inertia_rails/validation_errors'

# props
require_relative 'inertia_rails/raw_json'
require_relative 'inertia_rails/prop_cacheable'
require_relative 'inertia_rails/prop_onceable'
require_relative 'inertia_rails/prop_mergeable'
require_relative 'inertia_rails/live_stream'
require_relative 'inertia_rails/prop_liveable'
require_relative 'inertia_rails/base_prop'
require_relative 'inertia_rails/ignore_on_first_load_prop'
require_relative 'inertia_rails/always_prop'
require_relative 'inertia_rails/lazy_prop'
require_relative 'inertia_rails/optional_prop'
require_relative 'inertia_rails/cached_prop'
require_relative 'inertia_rails/defer_prop'
require_relative 'inertia_rails/merge_prop'
require_relative 'inertia_rails/once_prop'
require_relative 'inertia_rails/live_prop'
require_relative 'inertia_rails/scroll_metadata'
require_relative 'inertia_rails/scroll_prop'
require_relative 'inertia_rails/prop_evaluator'
require_relative 'inertia_rails/props_resolver'
require_relative 'inertia_rails/props_resolver/dotted_keys'
require_relative 'inertia_rails/props_resolver/partial_filter'
require_relative 'inertia_rails/big_integers'
require_relative 'inertia_rails/live_broadcast'
require_relative 'inertia_rails/live_broadcastable'

# devtools
require_relative 'inertia_rails/devtools'

# ssr
require_relative 'inertia_rails/ssr'

# rendering
require_relative 'inertia_rails/meta_tag'
require_relative 'inertia_rails/meta_tag_builder'
require_relative 'inertia_rails/ssr_renderer'
require_relative 'inertia_rails/renderer'

# rails integration
require_relative 'inertia_rails/flash_extension'
require_relative 'inertia_rails/helper'
require_relative 'inertia_rails/precognition'
require_relative 'inertia_rails/xsrf_cookie_refresh_policy'
require_relative 'inertia_rails/controller'
require_relative 'inertia_rails/middleware'
require_relative 'inertia_rails/engine'

module InertiaRails
  class << self
    def configure
      yield(configuration)
    end

    def configuration
      @configuration ||= Configuration.default
    end

    def cache_store
      configuration.cache_store
    end

    def deprecator # :nodoc:
      @deprecator ||= ActiveSupport::Deprecation.new
    end

    def lazy(value = nil, &block)
      LazyProp.new(value, &block)
    end

    def optional(...)
      OptionalProp.new(...)
    end

    def always(...)
      AlwaysProp.new(...)
    end

    def once(...)
      OnceProp.new(...)
    end

    def merge(...)
      MergeProp.new(...)
    end

    def deep_merge(match_on: nil, &block)
      MergeProp.new(deep_merge: true, match_on: match_on, &block)
    end

    def cache(...)
      CachedProp.new(...)
    end

    def defer(...)
      DeferProp.new(...)
    end

    def scroll(metadata = nil, **options, &block)
      ScrollProp.new(metadata: metadata, **options, &block)
    end

    def live(*streamables, streams: nil, throttle: nil, &block)
      LiveProp.new(live: LiveStream.option(streamables, streams), throttle: throttle, &block)
    end

    def broadcast(*streamables, streams: nil, props: nil, to_others: false)
      LiveBroadcast.broadcast(LiveStream.option(streamables, streams), props: props, to_others: to_others)
    end

    def broadcast_later(*streamables, streams: nil, to_others: false)
      LiveBroadcast.broadcast_later(LiveStream.option(streamables, streams), to_others: to_others)
    end
  end
end
