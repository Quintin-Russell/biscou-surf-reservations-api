FactoryBot.define do
  factory :activity_availability do
    activity
    start_date { Date.today + 2.weeks }
    end_date { Date.today + 4.weeks }
    cost { rand(20.0..100.0).round(2) }
  end
end
