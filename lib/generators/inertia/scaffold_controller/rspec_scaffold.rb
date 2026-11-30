# frozen_string_literal: true

require 'generators/rspec/scaffold/scaffold_generator'

module Inertia
  module Generators
    class RspecScaffoldGenerator < ::Rspec::Generators::ScaffoldGenerator
      # Keep application template overrides ahead of the Inertia defaults.
      source_paths.concat(superclass.source_paths)
      source_paths << File.expand_path('templates', __dir__)
      source_root superclass.source_root
    end
  end
end
