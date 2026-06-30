require 'rails_helper'

RSpec.describe 'Users', type: :request do
  let(:me)   { create(:user) }
  let(:them) { create(:user) }

  describe 'GET /users' do
    it 'requires sign-in' do
      get users_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it 'lists other users with a follow button' do
      them  # create OTHER user FIRST
      sign_in me
      get users_path
      expect(response.body).to include(them.name)
      expect(response.body).to include('Send Follow Request')
    end
  end

  describe 'GET /users/:id' do
    it 'shows a user profile' do
      sign_in me
      get user_path(them)
      expect(response.body).to include(them.name)
    end
  end
end
