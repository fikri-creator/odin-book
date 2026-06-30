source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '2.7.8'

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails', branch: 'main'
gem 'rails', '~> 6.1.7', '>= 6.1.7.10'

# Use sqlite3 as the database for Active Record
# NOTE: The Odin Project requires PostgreSQL. SQLite is used here only because
# this development environment has no sudo / docker access to install Postgres.
# Swapping to PostgreSQL is a one-line change in config/database.yml plus
# `gem 'pg'` in this file.
gem 'sqlite3', '~> 1.4.4'
# gem 'pg' is the production adapter required by Odin (PostgreSQL).
# In this sandbox we have no sudo, so pg can't be installed.
# See README for the single-line change needed to switch to PostgreSQL.

# Use Puma as the app server
gem 'puma', '~> 5.0'

# Use SCSS for stylesheets
gem 'sass-rails', '>= 6'

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', '>= 1.4.4', require: false

# Build JSON APIs with ease.
gem 'jbuilder', '~> 2.7'

# Use Active Storage variant
gem 'image_processing', '~> 1.2'

# Authentication
gem 'devise', '~> 4.7'

# Gravatar helper for profile pictures
gem 'gravatar_image_tag', '~> 1.2'

# Open sent emails in the browser during development
gem 'letter_opener', group: :development

# Guard runs tests automatically on file change
gem 'guard', '~> 2.16', group: :development
gem 'guard-rspec', '~> 4.7', require: false, group: :development
gem 'guard-livereload', '~> 2.5', require: false, group: :development

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'byebug', platforms: [:mri, :mingw, :x64_mingw]
  # RSpec for unit + integration tests
  gem 'rspec-rails', '~> 4.0'
  # FactoryBot for fixtures
  gem 'factory_bot_rails', '~> 6.0'
  # Faker for seed data
  gem 'faker', '~> 2.0'
  # Capybara for system tests
  gem 'capybara', '~> 3.35'
end

group :development do
  # Access an interactive console on exception pages or by calling 'console' anywhere in the code.
  gem 'web-console', '>= 4.1.0'
  # Display performance information such as SQL time and flame graphs for each request in your browser.
  gem 'rack-mini-profiler', '~> 2.0'
  gem 'listen', '~> 3.3'
  # Spring speeds up development by keeping your application running in the background.
  gem 'spring'
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: [:mingw, :mswin, :x64_mingw, :jruby]
