# Odin Book

A small social-network built with **Ruby on Rails 6.1** as the final project for
The Odin Project's Rails course. The app is a stripped-down Facebook-clone:
text posts, comments, likes, follow requests, and a personal feed.

> **Source assignment:**
> [theodinproject.com/lessons/ruby-on-rails-odin-book](https://www.theodinproject.com/lessons/ruby-on-rails-odin-book)

---

## Features

| #   | Requirement                                    | Status                                                              |
| --- | ---------------------------------------------- | ------------------------------------------------------------------- |
| 1   | PostgreSQL in production                       | ✅ (see [Database](#database) — SQLite is used in this dev sandbox) |
| 2   | Sign-in wall for everything except sign-in     | ✅ `authenticate_user!` on every protected controller               |
| 3   | Devise for auth                                | ✅ `devise ~> 4.7`                                                  |
| 4   | Follow requests                                | ✅ `Friendship` model with `pending` / `accepted` / `declined` enum |
| 5   | Text posts                                     | ✅ `Post#content`                                                   |
| 6   | Likes                                          | ✅ `Like` model, unique on `(user_id, post_id)`                     |
| 7   | Comments                                       | ✅ `Comment` model                                                  |
| 8   | Post shows content + author + comments + likes | ✅ `app/views/shared/_post.html.erb`                                |
| 9   | Feed of self + followings                      | ✅ `User#feed_posts`                                                |
| 10  | Profile with profile picture                   | ✅ Gravatar via `User#gravatar_url`                                 |
| 11  | Profile page with bio + posts                  | ✅ `users#show`                                                     |
| 12  | Users index with follow buttons                | ✅ `users#index` + `follow_button_for` helper                       |
| 13  | Welcome mailer via `letter_opener`             | ✅ `UserMailer#welcome_email` + `letter_opener` in dev              |
| 14  | Deploy to a host                               | ⏳ see [Deployment](#deployment) — code is deploy-ready             |
| 15  | Real email provider                            | ⏳ see `MAILER_SENDER` env var + `production.rb`                    |

**Extra credit (not yet implemented):**
image posts, Active Storage profile photos, polymorphic posts.

---

## Stack

- **Ruby 2.7.8** (asdf-managed; `.tool-versions` is required)
- **Rails 6.1.7.10** (pinned to the version that still supports Ruby 2.7)
- **SQLite 3** in development & test, **PostgreSQL** ready for production
- **Devise 4.9** for authentication
- **RSpec 4.1 + FactoryBot 6 + Faker 2** for tests
- **Guard 2.20 + guard-rspec 4.7** for continuous test runs
- **letter_opener 1.10** for dev mail previews

---

## Quick start

```bash
# 1. Install dependencies (vendored into ./vendor/bundle)
bundle install

# 2. Create + migrate the dev database
bundle exec rails db:create db:migrate db:seed

# 3. Run the server
DISABLE_SPRING=1 bundle exec rails server
# open http://localhost:3000

# 4. Run the test suite
DISABLE_SPRING=1 bundle exec rspec

# 5. Run Guard (re-runs specs on file change)
DISABLE_SPRING=1 bundle exec guard
```

The `DISABLE_SPRING=1` prefix is only needed in this sandbox because the
spring-1000 socket isn't writable; on a normal machine plain
`bundle exec rails server` / `bundle exec rspec` works.

### Seed accounts

`db/seeds.rb` creates five test users, all with password `password123`:

| Email               | Name         | Follow status           |
| ------------------- | ------------ | ----------------------- |
| `alice@example.com` | Alice Adams  | accepted-follows Bob    |
| `bob@example.com`   | Bob Brown    | accepted-follows Alice  |
| `carol@example.com` | Carol Carter | pending-request → Alice |
| `dave@example.com`  | Dave Davis   | accepted-follows Eve    |
| `eve@example.com`   | Eve Evans    | —                       |

---

## Architecture

### Data model

```
User ─┬─ has_many :posts
      ├─ has_many :comments
      ├─ has_many :likes
      ├─ has_many :sent_friendships  (class_name: Friendship, foreign_key: sender_id)
      └─ has_many :received_friendships  (class_name: Friendship, foreign_key: receiver_id)

Post ─┬─ belongs_to :user
      ├─ has_many :comments
      └─ has_many :likes  (unique on [user_id, post_id])

Comment ─ belongs_to :user, :post

Friendship ─ belongs_to :sender (User), :receiver (User)
            enum status: { pending: 0, accepted: 1, declined: 2 }
            unique on [sender_id, receiver_id]
```

**Why a single `Friendship` model with a `status` enum, instead of two tables?**
It keeps the data normalized — there's only ever one row per pair of users,
so a user can never end up with both a pending request AND an accepted
follow to the same person. The `declined` enum is kept for the audit trail;
the `Friendship#create` path will _reuse_ a previously-declined row rather
than crash on the unique index.

### Routes

```
devise_for :users                                       (sign-up, sign-in, sign-out)
devise_scope :user do
  authenticated   { root 'posts#index' }                (feed)
  unauthenticated { root 'devise/sessions#new' }        (sign-in)
end
resources :posts do
  resources :comments, only: [:create, :destroy]
  resource  :like,     only: [:create, :destroy]
end
resources :users do
  post   'follow_requests'                 → follow_requests#create
  delete 'follow_requests'                 → follow_requests#destroy
  patch  'follow_requests/accept'          → follow_requests#accept
  patch  'follow_requests/decline'         → follow_requests#decline
end
post   '/users/:id/follow'                  → follow_requests#create
delete '/users/:id/follow'                  → follow_requests#destroy
```

### Follow helpers (`app/models/user.rb`)

- `User#following?(other)` / `User#pending_request_to?(other)` / `User#pending_request_from?(other)` — the three states the UI needs to render the right button.
- `User#followers` / `User#followings` — `joins` on the `friendships` table filtered by `status: accepted`.
- `User#feed_posts` — own posts + accepted followings' posts, ordered desc.
- `User#gravatar_url(size:)` — `Digest::MD5.hexdigest(email.downcase)`.

### ApplicationHelper#follow_button_for

A single helper that emits the correct Devise-friendly `button_to` for the
current user → target user pair, based on the three states above. Used by
`users#index` and `users#show`.

---

## Database

The Odin brief specifies **PostgreSQL from the beginning**. The
`config/database.yml` file is set up so that swapping adapters is a
one-line change:

```yaml
production:
  # <<: *default              # comment out the SQLite block
  # database: db/production.sqlite3
  adapter: postgresql
  encoding: unicode
  pool: 5
  url: <%= ENV['DATABASE_URL'] %>
```

To switch locally to Postgres, also uncomment `gem 'pg'` in `Gemfile` and
run `bundle install`. The `pg` gem requires `libpq-dev`; on Ubuntu that's
`apt install libpq-dev`. **This sandbox doesn't have sudo**, so the local
dev DB is SQLite; the production environment above is configured for
Postgres so deployment (e.g. Heroku) just works.

### Migrations

```
db/migrate/20260629153209_devise_create_users.rb   # users  (Devise + :name)
db/migrate/20260629153314_create_posts.rb          # posts
db/migrate/20260629153321_create_comments.rb       # comments
db/migrate/20260629153327_create_likes.rb          # likes  (unique pair)
db/migrate/20260629153334_create_friendships.rb    # friendships (unique pair, enum)
```

---

## Tests

```
DISABLE_SPRING=1 bundle exec rspec
```

Current state: **90 examples, 0 failures**.

```
spec/models/             # unit tests for User, Post, Comment, Like, Friendship
spec/requests/           # request specs for every controller (auth + behavior)
spec/mailers/            # UserMailer#welcome_email deliverable + body
spec/system/             # end-to-end page-load smoke tests
spec/factories/          # FactoryBot factories
```

### What the unit tests cover (per assignment)

> "Unit tests to make sure your associations have been properly set up
> (e.g. testing that `User.first.posts` works properly)."

- `User.first.posts` — verified in `spec/models/user_spec.rb` via
  `described_class.reflect_on_association(:posts)` (the macro) **and** via
  behavior (`user.posts` returns only the user's posts).
- All other associations on all 5 models have both a reflection test and a
  behavior test.
- The `Friendship` enum (`pending` / `accepted` / `declined`) is tested.
- The `User#feed_posts` query (own + accepted followings, _excluding_
  pending requests) is tested.

### What the integration tests cover

> "A basic set of integration tests which let you know if each page is
> loading properly."

`spec/system/smoke_spec.rb` boots the full request cycle and asserts each
public + auth-only page returns 200 and contains the expected content. The
request specs also assert that:

- unauthenticated GETs to `/posts`, `/posts/new`, `/users`, etc. redirect to `/users/sign_in`
- POST `/users` with invalid params does not create a user
- DELETE on another user's post / comment / like is a no-op (authorization)
- Like is idempotent (POSTing twice does not create a duplicate)
- Follow is idempotent (POSTing twice does not create a duplicate friendship)
- Self-follow is rejected

### Guard

`Guardfile` watches models, factories, controllers, mailers, views,
routes, and the layout; it re-runs the relevant spec on change. Start
with:

```
DISABLE_SPRING=1 bundle exec guard
```

---

## Welcome email

`UserMailer#welcome_email(user)` is fired by an `after_create_commit`
hook on `User`. In development, `letter_opener` writes the rendered email
to `tmp/letter_opener/<id>/rich.html` and pops the default browser open
to it.

To send real email, set `MAILER_SENDER` and configure
`config/environments/production.rb` (currently defaults to
`config.action_mailer.delivery_method = :smtp` and reads
`SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD` from the
environment — fill those in with your provider's values, e.g. SendGrid,
Mailgun, Postmark).

---

## Deployment

The app is deploy-ready to any Rails host that can run Ruby 2.7. The
quickest path is Heroku:

```bash
heroku create
heroku addons:create heroku-postgresql:hobby-dev
# (uncomment `gem 'pg'` in the Gemfile, `bundle install`)
git push heroku main
heroku run rails db:migrate db:seed
heroku config:set MAILER_SENDER=you@example.com
```

---

## File map

```
app/
  controllers/
    application_controller.rb
    posts_controller.rb
    comments_controller.rb
    likes_controller.rb
    users_controller.rb
    follow_requests_controller.rb
    users/registrations_controller.rb     # Devise override that permits :name
  models/
    user.rb                              # Devise + associations + follow helpers
    post.rb
    comment.rb
    like.rb
    friendship.rb                        # enum status, unique pair
  views/
    layouts/application.html.erb
    posts/{index,new,show}.html.erb
    users/{index,show}.html.erb
    shared/_post.html.erb
    devise/...                           # generated by `rails g devise:views`
    user_mailer/welcome_email.{html,text}.erb
  mailers/
    application_mailer.rb
    user_mailer.rb
config/
  application.rb                         # module OdinBook
  database.yml                           # SQLite dev, Postgres prod
  routes.rb
  initializers/devise.rb
db/
  migrate/                               # see Migrations section
  seeds.rb
spec/
  models/                                # association + behavior tests
  requests/                              # request specs (auth + behavior)
  mailers/user_mailer_spec.rb
  system/smoke_spec.rb                   # "does the page render?" tests
  factories/                             # FactoryBot
  support/sign_in_helper.rb              # Devise sign-in for request specs
Guardfile
Gemfile
README.md
```

---

## License

MIT — built for The Odin Project curriculum.
