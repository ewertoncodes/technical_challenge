require 'rails_helper'

RSpec.describe Frame, type: :model do
  describe 'validations' do
    context 'when all attributes are valid' do
      it 'is valid with center_x, center_y, width and height' do
        frame = Frame.new(center_x: 5, center_y: 5, width: 10, height: 10)
        expect(frame).to be_valid
      end
    end

    context 'when required attributes are missing' do
      it 'is invalid without center_x' do
        frame = Frame.new(center_y: 0, width: 10, height: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:center_x]).to include("can't be blank")
      end

      it 'is invalid without center_y' do
        frame = Frame.new(center_x: 0, width: 10, height: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:center_y]).to include("can't be blank")
      end

      it 'is invalid without width' do
        frame = Frame.new(center_x: 0, center_y: 0, height: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:width]).to include("can't be blank")
      end

      it 'is invalid without height' do
        frame = Frame.new(center_x: 0, center_y: 0, width: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:height]).to include("can't be blank")
      end
    end

    context 'when dimensions are invalid' do
      it 'is invalid if width is less than or equal to 0' do
        frame = Frame.new(center_x: 0, center_y: 0, width: 0, height: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:width]).to include('must be greater than 0')
      end

      it 'is invalid if height is less than or equal to 0' do
        frame = Frame.new(center_x: 0, center_y: 0, width: 10, height: 0)
        expect(frame).not_to be_valid
        expect(frame.errors[:height]).to include('must be greater than 0')
      end
    end

    context 'when frames touch or overlap' do
      it 'is invalid if frames touch' do
        Frame.create!(center_x: 0, center_y: 0, width: 10, height: 10)
        frame2 = Frame.new(center_x: 10, center_y: 0, width: 10, height: 10)
        expect(frame2).not_to be_valid
        expect(frame2.errors[:base]).to include('cannot touch another frame')
      end

      it 'is invalid if frames overlap' do
        Frame.create!(center_x: 0, center_y: 0, width: 10, height: 10)
        frame2 = Frame.new(center_x: 5, center_y: 0, width: 10, height: 10)
        expect(frame2).not_to be_valid
      end

      it 'is valid if frames do not touch' do
        Frame.create!(center_x: 0, center_y: 0, width: 10, height: 10)
        frame2 = Frame.new(center_x: 20, center_y: 0, width: 10, height: 10)
        expect(frame2).to be_valid
      end
    end
  end

  describe 'associations' do
    it { should have_many(:circles).dependent(:destroy) }
  end
end
