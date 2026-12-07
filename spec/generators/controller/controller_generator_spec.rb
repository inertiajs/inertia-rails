# frozen_string_literal: true

require_relative '../../../lib/generators/inertia_templates/controller/controller_generator'
require 'generator_spec'

RSpec.describe InertiaTemplates::Generators::ControllerGenerator, type: :generator do
  destination File.expand_path('../../../tmp/controller_generator', __dir__)

  before { prepare_destination }

  it 'uses the configured source directory on older rails_vite versions' do
    stub_const('RailsVite', double(config: double(source_dir: 'app/javascript')))

    run_generator %w[Ticket show --frontend-framework=react]

    expect(File).to exist(File.join(destination_root, 'app/javascript/pages/ticket/show.jsx'))
  end

  it 'falls back to app/javascript when rails_vite reports a blank source path' do
    stub_const('RailsVite', double(config: double(source_path: '', source_dir: '')))

    expect do
      described_class.start(%w[Ticket show --frontend-framework=react --pretend], destination_root: destination_root)
    end.to output(%r{app/javascript/pages/ticket/show\.jsx}).to_stdout
  end

  it 'generates view filenames that match action names for nested controllers' do
    run_generator %w[Admin::Tickets index show_details --frontend-framework=react --typescript]

    views_path = File.join(destination_root, 'app/frontend/pages/admin/tickets')
    expect(Dir.children(views_path)).to contain_exactly('index.tsx', 'show_details.tsx')
  end

  it 'does not pluralize the view directory for singular controllers' do
    run_generator %w[Ticket show --frontend-framework=react --typescript]

    views_path = File.join(destination_root, 'app/frontend/pages/ticket')
    expect(Dir.children(views_path)).to contain_exactly('show.tsx')
  end
end
