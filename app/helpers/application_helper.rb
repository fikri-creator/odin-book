module ApplicationHelper
  # A `root_path` helper that works whether or not the user is signed in.
  # Devise's authenticated/unauthenticated root split means `root_path` is not
  # generated as a named route, so we have to pick the right one.
  def home_path
    user_signed_in? ? authenticated_root_path : unauthenticated_root_path
  end

  # Inline Gravatar URL for any email — used by the navbar / feed / profile.
  def gravatar_for(user, size: 40)
    return 'https://www.gravatar.com/avatar/?d=identicon&s=' + size.to_s if user.nil? || user.email.blank?
    user.gravatar_url(size: size)
  end

  # Renders a follow/unfollow button partial for `target` from the current user's
  # perspective. Used by users#index and users#show.
  def follow_button_for(target)
    return ''.html_safe if target == current_user
    if current_user.following?(target)
      button_to 'Unfollow', follow_user_path(target), method: :delete, class: 'btn btn-secondary'
    elsif current_user.pending_request_to?(target)
      button_to 'Cancel Request', follow_user_path(target), method: :delete, class: 'btn btn-secondary'
    elsif current_user.pending_request_from?(target)
      button_to 'Accept Follow', accept_follow_request_user_path(target), method: :patch, class: 'btn btn-primary'
    else
      button_to 'Send Follow Request', follow_user_path(target), method: :post, class: 'btn btn-primary'
    end
  end
end
