module SignInHelper
  # Helper for request specs: signs a user in via Devise's test helper.
  # Use as: sign_in_as(user) — then all requests are made as that user.
  def sign_in_as(user)
    sign_in user
  end
end

RSpec.configure do |config|
  config.include SignInHelper, type: :request
  # Devise's test helper for request specs:
  config.include Devise::Test::IntegrationHelpers, type: :request
  # And for controller specs (we don't have any yet, but ready to go).
  config.include Devise::Test::ControllerHelpers, type: :controller
end
