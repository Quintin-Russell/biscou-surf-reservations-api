FactoryBot.define do
  factory :activity do
    name { Faker::Hobby.activity }
    description { Faker::Lorem.paragraph }
    base_cost { rand(20.0..100.0).round(2) }
    duration { rand(0.5..4.0).round(2) }
  end
end
