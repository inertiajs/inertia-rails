# frozen_string_literal: true

require 'rails/generators/named_base'
require 'inertia_rails/generators/helper'

module InertiaRails
  module Generators
    class ControllerTemplateBase < Rails::Generators::NamedBase
      include Helper

      class_option :frontend_framework,
                   desc: 'Frontend framework to generate the views for (defaults to the one detected in package.json).'

      class_option :typescript, type: :boolean, desc: 'Whether to use TypeScript',
                                default: Helper.uses_typescript?

      argument :actions, type: :array, default: [], banner: 'action action'

      def empty_views_dir
        empty_directory base_path
      end

      def copy_view_files
        actions.each do |action|
          @action = action
          @path = File.join(base_path, "#{action}.#{extension}")
          template "#{frontend_framework}/#{template_filename}.#{extension}", @path
        end
      end

      private

      def frontend_framework
        options[:frontend_framework] || Helper.guess_the_default_framework
      end

      def base_path
        File.join(pages_path, inertia_base_path)
      end

      def template_filename
        'view'
      end

      def pages_path
        "#{root_path}/pages"
      end

      def root_path
        return ViteRuby.config.source_code_dir if defined?(ViteRuby)
        return 'app/frontend' unless defined?(RailsVite)

        config = RailsVite.config
        path = config.respond_to?(:source_path) ? config.source_path : config.source_dir
        path.presence || 'app/javascript'
      end

      def extension
        case frontend_framework
        when 'react' then typescript? ? 'tsx' : 'jsx'
        when 'vue' then 'vue'
        when 'svelte' then 'svelte'
        else
          raise ArgumentError, "Unknown frontend framework: #{frontend_framework}"
        end
      end

      def typescript?
        options.typescript
      end
    end
  end
end
