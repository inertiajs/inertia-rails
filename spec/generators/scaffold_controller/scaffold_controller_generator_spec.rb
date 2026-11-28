# frozen_string_literal: true

require_relative '../../../lib/generators/inertia/scaffold_controller/scaffold_controller_generator'
require 'generator_spec'

RSpec.describe Inertia::Generators::ScaffoldControllerGenerator, type: :generator do
  destination File.expand_path('../../../tmp/scaffold_controller_generator', __dir__)

  before { prepare_destination }

  it 'generates a request spec and skips Rails view specs by default' do
    run_generator %w[
      Ticket name:string --orm=active_record --test-framework=rspec --frontend-framework=react --skip-routes
    ]

    expect(File).to exist(File.join(destination_root, 'spec/requests/tickets_spec.rb'))
    expect(File).not_to exist(File.join(destination_root, 'spec/views/tickets'))
  end
end
