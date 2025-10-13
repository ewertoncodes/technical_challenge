FactoryBot.define do
  factory :circle do
    association :frame
    center_x { 20.0 }
    center_y { 20.0 }
    diameter { 10.0 }
  end
end
