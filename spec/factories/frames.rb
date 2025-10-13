FactoryBot.define do
  factory :frame do
    sequence(:center_x) { |n| n * 5000 }  
    sequence(:center_y) { |n| n * 5000 }
    width { 1000 }
    height { 1000 }

    trait :isolated do
      center_x { 10000 }
      center_y { 10000 }
    end
  end
end
