FactoryBot.define do
  factory :article do
    user
    title { Faker::Lorem.sentence }
    description { Faker::Lorem.paragraph }
    content { Faker::Lorem.paragraphs(number: 3).join("\n") }
    source { %w[BBC Reuters AP CNN].sample }
    url { Faker::Internet.unique.url }
    image_url { "https://via.placeholder.com/400x300" }
    author { Faker::Name.name }
    published_at { Time.current - 1.day }
    political_leaning { %w[left center right].sample }
    country { %w[us gb ca au].sample }
    category { %w[business technology health sports].sample }
  end
end
