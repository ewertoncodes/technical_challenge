require 'rails_helper'

RSpec.describe Frame, type: :model do
  describe 'validations' do
    context 'when attributes are missing' do
      it 'validates presence of center_x' do
        frame = Frame.new(center_y: 0, width: 10, height: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:center_x]).to include("can't be blank")
      end

      it 'validates presence of center_y' do
        frame = Frame.new(center_x: 0, width: 10, height: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:center_y]).to include("can't be blank")
      end

      it 'validates presence of width' do
        frame = Frame.new(center_x: 0, center_y: 0, height: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:width]).to include("can't be blank")
      end

      it 'validates presence of height' do
        frame = Frame.new(center_x: 0, center_y: 0, width: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:height]).to include("can't be blank")
      end
    end

    context 'when numericality is invalid' do
      it 'validates width is greater than 0' do
        frame = Frame.new(center_x: 0, center_y: 0, width: 0, height: 10)
        expect(frame).not_to be_valid
        expect(frame.errors[:width]).to include('must be greater than 0')
      end

      it 'validates height is greater than 0' do
        frame = Frame.new(center_x: 0, center_y: 0, width: 10, height: 0)
        expect(frame).not_to be_valid
        expect(frame.errors[:height]).to include('must be greater than 0')
      end
    end
  end

  describe 'associations' do
    it { should have_many(:circles).dependent(:destroy) }
  end
end
