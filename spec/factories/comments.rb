FactoryBot.define do
  factory :comment do
    association :user
    association :post
    content { 'A thoughtful comment.' }
  end
end
