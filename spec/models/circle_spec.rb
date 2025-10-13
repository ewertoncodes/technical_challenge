require 'rails_helper'

RSpec.describe Circle, type: :model do
  let(:frame) { create(:frame, center_x: 500, center_y: 500, width: 1000, height: 1000) }

  describe 'associations' do
    it { should belong_to(:frame) }
  end

  describe 'validations' do
    describe 'presence validations' do
      it 'validates frame presence through belongs_to association' do
        circle = Circle.new(center_x: 10, center_y: 10, diameter: 10)
        expect(circle).not_to be_valid
        expect(circle.errors[:frame]).to include('must exist')
      end

      it { should validate_presence_of(:center_x) }
      it { should validate_presence_of(:center_y) }
      it { should validate_presence_of(:diameter) }

      context 'when center_x is missing' do
        it 'adds appropriate error' do
          circle = Circle.new(frame: frame, center_y: 10, diameter: 10)
          expect(circle).not_to be_valid
          expect(circle.errors[:center_x]).to include("can't be blank")
        end
      end

      context 'when center_y is missing' do
        it 'adds appropriate error' do
          circle = Circle.new(frame: frame, center_x: 10, diameter: 10)
          expect(circle).not_to be_valid
          expect(circle.errors[:center_y]).to include("can't be blank")
        end
      end

      context 'when diameter is missing' do
        it 'adds appropriate error' do
          circle = Circle.new(frame: frame, center_x: 10, center_y: 10)
          expect(circle).not_to be_valid
          expect(circle.errors[:diameter]).to include("can't be blank")
        end
      end
    end

    describe 'numericality validations' do
      it { should validate_numericality_of(:diameter).is_greater_than(0) }

      context 'when diameter is zero' do
        it 'adds appropriate error' do
          circle = Circle.new(frame: frame, center_x: 10, center_y: 10, diameter: 0)
          expect(circle).not_to be_valid
          expect(circle.errors[:diameter]).to include('must be greater than 0')
        end
      end

      context 'when diameter is negative' do
        it 'adds appropriate error' do
          circle = Circle.new(frame: frame, center_x: 10, center_y: 10, diameter: -5)
          expect(circle).not_to be_valid
          expect(circle.errors[:diameter]).to include('must be greater than 0')
        end
      end
    end
  end

  describe 'collision detection' do
    context 'when circles do not touch' do
      it 'allows creating circles that do not touch' do
        circle1 = create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 20)
        circle2 = build(:circle, frame: frame, center_x: 200, center_y: 200, diameter: 20)

        expect(circle2).to be_valid
      end

      it 'allows circles with space between them' do
        circle1 = create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 20)
        circle2 = build(:circle, frame: frame, center_x: 300, center_y: 300, diameter: 20)

        expect(circle2).to be_valid
      end
    end

    context 'when circles touch or overlap' do
      it 'prevents creating circles that overlap' do
        circle1 = create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 20)
        circle2 = build(:circle, frame: frame, center_x: 105, center_y: 100, diameter: 20)

        expect(circle2).not_to be_valid
        expect(circle2.errors[:base]).to include('cannot touch or overlap another circle in the same frame')
      end

      it 'prevents creating circles that exactly touch' do
        circle1 = create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 20)
        circle2 = build(:circle, frame: frame, center_x: 120, center_y: 100, diameter: 20)

        expect(circle2).not_to be_valid
        expect(circle2.errors[:base]).to include(I18n.t('errors.messages.circles_cannot_touch'))
      end

      it 'prevents creating circles inside another circle' do
        circle1 = create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 30)
        circle2 = build(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 10)

        expect(circle2).not_to be_valid
      end
    end

    context 'when updating a circle' do
      let!(:circle1) { create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 20) }
      let!(:circle2) { create(:circle, frame: frame, center_x: 300, center_y: 300, diameter: 20) }

      it 'prevents updating to a position that causes collision' do
        circle2.center_x = 105
        circle2.center_y = 100

        expect(circle2).not_to be_valid
      end

      it 'allows updating to a position that does not cause collision' do
        circle2.center_x = 400
        circle2.center_y = 400

        expect(circle2).to be_valid
      end
    end
  end

  describe 'fitting inside frame' do
    context 'when circle fits completely inside frame' do
      it 'is valid when centered in frame' do
        circle = build(:circle, frame: frame, center_x: 500, center_y: 500, diameter: 50)
        expect(circle).to be_valid
      end

      it 'is valid when touching frame boundaries' do
        circle = build(:circle, frame: frame, center_x: 500, center_y: 500, diameter: 1000)
        expect(circle).to be_valid
      end

      it 'is valid when positioned near edge but still inside' do
        circle = build(:circle, frame: frame, center_x: 5, center_y: 500, diameter: 10)
        expect(circle).to be_valid
      end
    end

    context 'when circle does not fit inside frame' do
      it 'is invalid when exceeding left boundary' do
        circle = build(:circle, frame: frame, center_x: 0, center_y: 500, diameter: 30)
        expect(circle).not_to be_valid
        expect(circle.errors[:base]).to include('must fit completely inside the frame')
      end

      it 'is invalid when exceeding right boundary' do
        circle = build(:circle, frame: frame, center_x: 1000, center_y: 500, diameter: 30)
        expect(circle).not_to be_valid
      end

      it 'is invalid when exceeding top boundary' do
        circle = build(:circle, frame: frame, center_x: 500, center_y: 0, diameter: 30)
        expect(circle).not_to be_valid
      end

      it 'is invalid when exceeding bottom boundary' do
        circle = build(:circle, frame: frame, center_x: 500, center_y: 1000, diameter: 30)
        expect(circle).not_to be_valid
      end

      it 'is invalid when too large for frame' do
        circle = build(:circle, frame: frame, center_x: 500, center_y: 500, diameter: 1001)
        expect(circle).not_to be_valid
      end
    end

    context 'with different frame sizes' do
      it 'validates correctly for small frames' do
        small_frame = create(:frame, center_x: 50, center_y: 50, width: 100, height: 100)
        circle = build(:circle, frame: small_frame, center_x: 50, center_y: 50, diameter: 100)
        expect(circle).to be_valid
      end

      it 'validates correctly for large frames' do
        large_frame = create(:frame, center_x: 1500, center_y: 1500, width: 3000, height: 3000)
        circle = build(:circle, frame: large_frame, center_x: 1500, center_y: 1500, diameter: 3000)
        expect(circle).to be_valid
      end
    end
  end
end
