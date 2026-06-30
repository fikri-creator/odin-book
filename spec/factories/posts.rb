FactoryBot.define do
  factory :post do
    association :user
    content { 'Hello, world! This is a sample post.' }
  end
end
