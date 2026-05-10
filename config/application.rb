require_relative "boot"

require "rails"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module TransacoesApi
  class Application < Rails::Application
    config.load_defaults 8.0
    config.api_only = true
  end
end
