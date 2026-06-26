# frozen_string_literal: true

unless defined?(Rails) && Rails.application&.initialized?
  ENV['RAILS_ENV'] = 'test'
  require File.expand_path('config/environment')
end

require 'rspec/rails'
require 'factory_bot'

plugin_root = File.expand_path('..', __dir__)
require File.join(plugin_root, 'app/models/redmine_issue_trending')
require File.join(plugin_root, 'app/models/redmine_issue_trending/trending_snapshot')
require File.join(plugin_root, 'app/models/redmine_issue_trending/trending_score')

factories_path = File.expand_path('factories', __dir__)
unless FactoryBot.definition_file_paths.include?(factories_path)
  FactoryBot.definition_file_paths << factories_path
  FactoryBot.find_definitions
end

require_relative 'support/playwright'

RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
  config.use_transactional_fixtures = true

  config.before(:each) do
    allow(Mailer).to receive(:deliver_security_notification) if Mailer.respond_to?(:deliver_security_notification)
  end
end
