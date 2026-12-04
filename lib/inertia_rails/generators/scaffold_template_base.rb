# frozen_string_literal: true

require 'open3'
require 'rails/generators/resource_helpers'
require_relative 'controller_template_base'

module InertiaRails
  module Generators
    class ScaffoldTemplateBase < ControllerTemplateBase
      include Rails::Generators::ResourceHelpers

      remove_argument :actions

      argument :attributes, type: :array, default: [], banner: 'field:type field:type'

      def copy_view_files
        available_views.each do |view|
          page_template "#{view}.#{template_extension}", "#{view}.#{extension}"
        end

        page_template "#{partial_name}.#{template_extension}", "#{singular_name}.#{extension}"
        page_template 'types.ts', 'types.ts' if typescript?
      end

      private

      def page_template(source, filename)
        destination = File.join(base_path, filename)
        prettier = File.join(destination_root, 'node_modules/.bin/prettier')

        template "#{frontend_framework}/#{source}", destination do |content|
          next content unless File.executable?(prettier)

          # Format the rendered page before Thor compares it with any existing file.
          output, status = Open3.capture2(prettier, '--stdin-filepath', destination, '--ignore-unknown',
                                          stdin_data: content, chdir: destination_root)
          # Prettier emits no output for extensions without a configured parser.
          status.success? && !output.empty? ? output : content
        end
      end

      def form_uses_record?
        (attributes - custom_form_attributes).any?
      end

      def item_imports
        component_path = "./#{singular_name}"
        component_path += ".#{extension}" unless frontend_framework == 'react'
        component_import = "import #{inertia_component_name} from '#{component_path}'"
        type_import = "import type { #{inertia_model_type} } from './types'"

        component_path < './types' ? [component_import, type_import] : [type_import, component_import]
      end

      # Scaffold controllers are pluralized, so the views live under the pluralized path.
      def inertia_base_path
        (controller_class_path + [controller_file_name]).join('/')
      end

      def template_extension
        return extension unless typescript?
        return 'tsx' if frontend_framework == 'react'

        "ts.#{extension}"
      end

      def available_views
        %w[index edit show new form]
      end

      def partial_name
        'one'
      end
    end
  end
end
