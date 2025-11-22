FactoryBot.define do
  factory :feed do
    user
    name { Faker::Lorem.words(number: 2).join(' ') }
    query { nil }
    category { nil }
    country { nil }
    include_left { true }
    include_center { true }
    include_right { true }
    is_default { false }
  end
end
