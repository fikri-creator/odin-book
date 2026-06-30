require 'rails_helper'

RSpec.describe UserMailer, type: :mailer do
  describe '#welcome_email' do
    let(:user) { create(:user, name: 'Alice', email: 'alice@example.com') }
    let(:mail) { described_class.welcome_email(user) }

    it 'sends to the user\'s email' do
      expect(mail.to).to eq(['alice@example.com'])
    end

    it 'has a welcoming subject' do
      expect(mail.subject).to include('Welcome')
      expect(mail.subject).to include('Alice')
    end

    it 'uses the application default sender' do
      expect(mail.from).to eq([ENV.fetch('MAILER_SENDER', 'no-reply@odin-book.example.com')])
    end

    it 'mentions the user name in the body' do
      expect(mail.body.encoded).to include('Alice')
    end

    it 'mentions the sign-in url in the body' do
      expect(mail.body.encoded).to include('sign in')
    end
  end
end
