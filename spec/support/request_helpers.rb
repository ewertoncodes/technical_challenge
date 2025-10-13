# spec/support/request_helpers.rb
module RequestHelpers
  def json_response
    JSON.parse(response.body)
  end
end

# spec/rails_helper.rb ou spec/spec_helper.rb
RSpec.configure do |config|
  config.include RequestHelpers, type: :request
end
