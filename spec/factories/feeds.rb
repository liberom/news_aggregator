FactoryBot.define do
  factory :feed do
    user
    name { Faker::Lorem.words(number: 2).join(' ') }
    query { nil }
    category { %w[business technology health].sample }
    country { %w[us gb ca].sample }
    include_left { true }
    include_center { true }
    include_right { true }
    is_default { false }
  end
end
