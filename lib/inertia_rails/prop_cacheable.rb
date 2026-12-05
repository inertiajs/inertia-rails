# frozen_string_literal: true

module InertiaRails
  module PropCacheable
    def initialize(**props, &block)
      if (cache = props.delete(:cache))
        cache = { key: cache } unless cache.is_a?(Hash)
        @raw_cache_key = cache.fetch(:key) { raise ArgumentError, 'cache: hash requires a :key' }
        @cache_options = cache.except(:key).freeze
      end

      super
    end

    def cached?
      !@cache_options.nil?
    end

    def call(controller, **)
      return super unless cached?

      json = InertiaRails.cache_store.fetch(cache_key, **@cache_options) do
        resolve_for_cache(super, controller).to_json
      end
      RawJson.new(json)
    end

    private

    # The cached JSON is replayed to every visit, so everything inside is evaluated now. A serializer's
    # `as_json` would cache its instance variables, and a closure or prop type would cache as junk.
    def resolve_for_cache(value, controller)
      return resolve_for_cache(value.to_inertia, controller) if PropsResolver.serializer?(value)

      case value
      when Proc then resolve_for_cache(controller.instance_exec(&value), controller)
      when BaseProp then resolve_for_cache(value.call(controller), controller)
      when Hash then value.dup.transform_values! { |inner| resolve_for_cache(inner, controller) }
      when Array then value.dup.map! { |inner| resolve_for_cache(inner, controller) }
      else value
      end
    end

    def cache_key
      # `@2` retires entries cached before serializers were resolved, which may hold their instance variables.
      @cache_key ||= "inertia_rails/@2/#{ActiveSupport::Cache.expand_cache_key(@raw_cache_key)}"
    end
  end
end
