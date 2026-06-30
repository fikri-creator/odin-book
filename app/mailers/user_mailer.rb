class UserMailer < ApplicationMailer
  # Sends a welcome email to a newly-registered user.
  # Called from User#send_welcome_email (after_create hook).
  def welcome_email(user)
    @user = user
    @login_url = new_user_session_url
    mail(to: @user.email, subject: "Welcome to Odin Book, #{@user.name}!")
  end
end
