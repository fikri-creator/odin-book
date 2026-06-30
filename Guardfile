# Guardfile for Odin Book.
# Run with: `bundle exec guard`
#
# Re-runs the relevant RSpec specs whenever a file changes:
#   - edit a model     → re-run its spec
#   - edit a factory   → re-run model/feature specs
#   - edit a route     → re-run request specs
#   - edit the layout  → re-run the page-smoke specs

guard :rspec, cmd: 'bundle exec rspec --format documentation' do
  require 'guard/rspec/dsl'
  dsl = Guard::RSpec::Dsl.new(self)

  # RSpec itself
  rspec = dsl.rspec
  watch(rspec.spec_helper) { rspec.spec_dir }
  watch(rspec.spec_support) { rspec.spec_dir }
  watch(rspec.spec_files)

  # Ruby files
  ruby = dsl.ruby
  dsl.watch_spec_files_for(ruby.lib_files)

  # Rails framework parts
  watch('config/routes.rb')                          { "#{rspec.spec_dir}/requests" }
  watch('app/controllers/application_controller.rb') { "#{rspec.spec_dir}/requests" }
  watch('app/helpers/application_helper.rb')         { "#{rspec.spec_dir}/requests" }
  watch(%r{^app/controllers/(.+)_controller\.rb$})    { |m| "#{rspec.spec_dir}/requests/#{m[1]}_spec.rb" }
  watch(%r{^app/mailers/(.+)_mailer\.rb$})            { |m| "#{rspec.spec_dir}/mailers/#{m[1]}_spec.rb" }

  # Models → model specs + factories
  watch(%r{^app/models/(.+)\.rb$})                    { |m| "#{rspec.spec_dir}/models/#{m[1]}_spec.rb" }
  watch(%r{^spec/factories/(.+)\.rb$})                { "#{rspec.spec_dir}/models" }

  # Views
  watch(%r{^app/views/(.+)/.*\.(erb|haml|slim)$})     { |m| "#{rspec.spec_dir}/requests/#{m[1]}_spec.rb" }
  watch(%r{^app/views/layouts/.*\.(erb|haml|slim)$})  { "#{rspec.spec_dir}/system" }
end
