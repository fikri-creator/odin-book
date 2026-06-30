require 'rails_helper'

# These are end-to-end "does the page even render?" tests using Rack::Test
# (we don't boot a real browser, but we exercise the full Rails request cycle
# including layout rendering, helpers, and the navbar). They are the
# integration tests the Odin Project asks for.
RSpec.describe 'Page smoke tests', type: :request do
  let(:user) { create(:user) }

  it 'GET /  →  Devise sign-in page when logged out' do
    get '/'
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Log in')
  end

  it 'GET /users/sign_up  →  sign-up form with name field' do
    get '/users/sign_up'
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('name')
  end

  it 'GET /posts (logged in)  →  feed page' do
    sign_in user
    get '/posts'
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Your feed')
  end

  it 'GET /users (logged in)  →  users index' do
    sign_in user
    create(:user, name: 'Zelda')
    get '/users'
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Zelda')
  end

  it 'GET /users/:id (logged in)  →  profile page' do
    sign_in user
    other = create(:user, name: 'Bob')
    get "/users/#{other.id}"
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Bob')
  end

  it 'GET /posts/:id (logged in)  →  post detail page' do
    sign_in user
    p = create(:post, content: 'Smoke test post content')
    get "/posts/#{p.id}"
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Smoke test post content')
  end
end
