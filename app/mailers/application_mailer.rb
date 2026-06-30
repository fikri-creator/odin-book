# Application-wide mailer defaults. All other mailers inherit from this.
class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch('MAILER_SENDER', 'no-reply@odin-book.example.com')
  layout 'mailer'
end
