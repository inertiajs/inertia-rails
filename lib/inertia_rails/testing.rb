# frozen_string_literal: true

module InertiaRails
  module Testing
    thread_mattr_accessor :current_response
    mattr_accessor :evaluate_optional_props, default: false

    module RendererTestingPatch
      def new(component, controller, request, response, render, **options)
        wrapped = TestResponse.new.wrap_render(render)
        InertiaRails::Testing.current_response = wrapped
        super(component, controller, request, response, wrapped, **options)
      end
    end

    module PropsResolverOptionalInTests
      private

      def waits_for_partial_reload?(prop)
        !InertiaRails::Testing.evaluate_optional_props && super
      end
    end

    def self.install!
      return if @installed

      InertiaRails::Renderer.singleton_class.prepend(RendererTestingPatch)
      InertiaRails::PropsResolver.prepend(PropsResolverOptionalInTests)
      @installed = true
    end

    class TestResponse
      attr_reader :view_data, :props, :component, :version, :flash, :deferred_props, :scroll_props, :once_props,
                  :live_props

      def call(params)
        assign_locals(params)
        @render_method&.call(params)
      end

      def wrap_render(render_method)
        @render_method = render_method
        self
      end

      protected

      def assign_locals(params)
        if params[:locals].present?
          @view_data = params[:locals].except(:page).with_indifferent_access
          page = JSON.parse((params[:locals][:page] || {}).to_json)
        else
          # Sequential Inertia request
          @view_data = {}
          page = JSON.parse(params[:json])
        end

        page = decode_big_integers(page) if page['preserveBigIntegers'] == true
        page = page.with_indifferent_access
        @props = (page[:props] || {}).with_indifferent_access
        @component = page[:component]
        @version = page[:version]
        @flash = (page[:flash] || {}).with_indifferent_access
        @deferred_props = (page[:deferredProps] || {}).with_indifferent_access
        @scroll_props = (page[:scrollProps] || {}).with_indifferent_access
        @once_props = (page[:onceProps] || {}).with_indifferent_access
        @live_props = (page[:liveProps] || {}).with_indifferent_access
      end

      private

      def decode_big_integers(value)
        case value
        when Hash
          digits = value[BigIntegers::MARKER]
          digits.is_a?(String) ? Integer(digits, 10) : value.transform_values { |nested| decode_big_integers(nested) }
        when Array then value.map { |nested| decode_big_integers(nested) }
        else value
        end
      end
    end

    module Assertions
      class << self
        def validate_with_block(inertia, field, &block)
          actual = inertia&.public_send(field)
          negated = "expected #{field} block to return false"

          if block.call(actual)
            { passed: true, negated_message: negated }
          else
            { passed: false, message: "#{field} block validation failed", negated_message: negated }
          end
        end

        def validate_partial_match(inertia, field, expected)
          actual = inertia&.public_send(field)
          negated = "expected #{field} not to include #{expected.inspect}"

          return { passed: false, message: "expected #{field} to be present", negated_message: negated } if actual.nil?

          actual_sym = actual.to_h.deep_symbolize_keys
          expected_sym = expected.deep_symbolize_keys

          if expected_sym.all? { |k, v| actual_sym[k] == v }
            { passed: true, negated_message: negated }
          else
            {
              passed: false,
              message: "expected #{field} to include #{expected.inspect}\ngot: #{actual.inspect}",
              negated_message: negated,
            }
          end
        end

        def validate_exact_match(inertia, field, expected)
          actual = inertia&.public_send(field)
          actual_sym = actual&.to_h&.deep_symbolize_keys || {}
          expected_sym = expected.deep_symbolize_keys
          negated = "expected #{field} not to equal #{expected.inspect}"

          if actual_sym == expected_sym
            { passed: true, negated_message: negated }
          else
            {
              passed: false,
              message: "expected #{field} to equal #{expected.inspect}, got #{actual || 'nothing'}",
              negated_message: negated,
            }
          end
        end

        def validate_key_absent(inertia, field, key)
          actual = inertia&.public_send(field) || {}
          negated = "expected #{field} to have key #{key.inspect}"

          if actual.key?(key)
            { passed: false, message: "expected #{field} not to have key #{key.inspect}",
              negated_message: negated, }
          else
            { passed: true, negated_message: negated }
          end
        end

        def validate_component(inertia, expected)
          actual = inertia&.component
          negated = "expected component not to be #{expected.inspect}"

          if actual == expected
            { passed: true, negated_message: negated }
          else
            {
              passed: false,
              message: "expected component to be #{expected.inspect}, got #{actual.nil? ? 'nothing' : actual.inspect}",
              negated_message: negated,
            }
          end
        end

        def validate_inertia_response(inertia)
          negated = 'expected response not to be an Inertia response'

          unless inertia.nil? || inertia.is_a?(InertiaRails::Testing::TestResponse)
            return {
              passed: false,
              message: "expected `inertia` helper, got #{inertia.class}. " \
                       'Use the `inertia` helper instead of passing the response directly.',
              negated_message: negated,
            }
          end

          if inertia&.component.present?
            { passed: true, negated_message: negated }
          else
            { passed: false, message: 'expected an Inertia response', negated_message: negated }
          end
        end

        def validate_deferred_props(inertia, *expected_keys, group: nil)
          actual = inertia&.deferred_props || {}

          if expected_keys.empty?
            negated = 'expected no deferred props to be present'
            return { passed: true, negated_message: negated } if actual.present?

            return { passed: false, message: 'expected deferred props to be present', negated_message: negated }
          end

          group ||= :default
          expected_sorted = expected_keys.map(&:to_s).sort
          actual_keys = actual[group] || actual[group.to_s] || []
          actual_sorted = actual_keys.map(&:to_s).sort
          negated = "expected #{expected_keys.inspect} not to be deferred in group #{group.inspect}"

          missing = expected_sorted - actual_sorted
          if missing.empty?
            { passed: true, negated_message: negated }
          else
            {
              passed: false,
              message: "expected #{missing.map(&:to_sym).inspect} to be deferred in group #{group.inspect}, " \
                       "but group has #{actual_keys.inspect}",
              negated_message: negated,
            }
          end
        end
      end
    end

    module Helpers
      def inertia
        response = InertiaRails::Testing.current_response
        validate_inertia_helper_type!(response)
        response
      end

      def inertia_reload_only(*props)
        get request.fullpath, headers: inertia_reload_headers('X-Inertia-Partial-Data' => props.join(','))
      end

      def inertia_reload_except(*props)
        get request.fullpath, headers: inertia_reload_headers('X-Inertia-Partial-Except' => props.join(','))
      end

      def inertia_load_deferred_props(group = nil)
        deferred = inertia&.deferred_props || {}
        keys = group ? (deferred[group] || []) : deferred.values.flatten
        return if keys.empty?

        inertia_reload_only(*keys)
      end

      private

      # The headers of a partial reload of the current page. The client sends
      # the version of the page unless it is blank, and the middleware answers
      # a version other than the app's with a 409.
      def inertia_reload_headers(partial_header)
        {
          'X-Inertia' => 'true',
          'X-Inertia-Version' => inertia.version.presence&.to_s,
          'X-Inertia-Partial-Component' => inertia.component,
          **partial_header,
        }.compact
      end

      def validate_inertia_helper_type!(response)
        return if response.nil? || response.is_a?(InertiaRails::Testing::TestResponse)

        raise ArgumentError,
              "Inertia test helpers expect `inertia` to return TestResponse, got #{response.class}. " \
              'Ensure you are using the inertia test helpers correctly.'
      end
    end
  end
end
