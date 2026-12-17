# frozen_string_literal: true

module InertiaRails
  # Provides a scoped interface for Inertia flash data within Rails' flash.
  # Uses native hash storage: flash[:inertia] = { key: value }
  # Tracks .now keys separately in @inertia_now_keys for session filtering.
  module FlashExtension
    INERTIA_KEY = 'inertia'

    def inertia
      InertiaFlashScope.new(self, now: false)
    end

    module Now
      def inertia
        InertiaFlashScope.new(flash, now: true)
      end
    end

    # Keys set via flash.now.inertia that should not persist to session
    def inertia_now_keys
      @inertia_now_keys ||= Set.new
    end

    # Whether the inertia flash entry is currently marked for discard
    def inertia_discarded?
      @discard&.include?(INERTIA_KEY) || false
    end

    # Clear .now tracking when user explicitly keeps :inertia or all flash
    def keep(key = nil)
      @inertia_now_keys&.clear if key.nil? || key.to_s == INERTIA_KEY
      super
    end

    # Clear .now tracking when the inertia flash hash is reassigned directly
    def []=(key, value)
      @inertia_now_keys&.clear if key.to_s == INERTIA_KEY
      super
    end

    # Rails uses update for redirect_to(..., flash: ...), bypassing []=.
    def update(other)
      return super unless @inertia_now_keys&.any?

      super.tap do
        @inertia_now_keys.clear if other.key?(:inertia) || other.key?(INERTIA_KEY)
      end
    end

    # Override to filter .now keys from nested inertia hash before session persistence
    def to_session_value
      value = super
      return value unless value && @inertia_now_keys&.any?

      inertia_hash = value['flashes'][INERTIA_KEY]
      return value unless inertia_hash.is_a?(Hash)

      persisted = inertia_hash.reject { |k, _| @inertia_now_keys.include?(k.to_s) }
      flashes = value['flashes'].dup
      if persisted.empty?
        flashes.delete(INERTIA_KEY)
        return nil if flashes.empty?
      else
        flashes[INERTIA_KEY] = persisted
      end

      value.merge('flashes' => flashes)
    end

    class InertiaFlashScope
      def initialize(flash, now:)
        @flash = flash
        @now = now
      end

      def []=(key, value)
        key = key.to_s
        existing = @flash[INERTIA_KEY]
        values = existing.is_a?(Hash) ? existing.transform_keys(&:to_s) : {}
        discarded = @flash.inertia_discarded?

        # Reassigning the namespace clears its tracking. Preserve the lifetime of the other keys.
        now_keys = @flash.inertia_now_keys.dup
        now_keys.merge(values.keys) if discarded && !@now
        @now ? now_keys.add(key) : now_keys.delete(key)

        values[key] = value
        target = @now && discarded ? @flash.now : @flash
        target[INERTIA_KEY] = values
        @flash.inertia_now_keys.replace(now_keys)
      end

      def [](key)
        @flash[INERTIA_KEY]&.[](key.to_s)
      end

      def to_hash
        @flash[INERTIA_KEY]&.dup || {}
      end
      alias to_h to_hash
    end
  end
end
