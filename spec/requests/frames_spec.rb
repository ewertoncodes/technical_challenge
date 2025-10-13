require 'rails_helper'

RSpec.describe 'POST /frames', type: :request do
  let(:valid_attributes) do
    {
      frame: {
        center_x: 10.0,
        center_y: 10.0,
        width: 8.0,
        height: 6.0,
        circles_attributes: [
          {
            center_x: 10.0,
            center_y: 10.0,
            diameter: 2.0
          }
        ]
      }
    }
  end

  context 'with valid parameters' do
    it 'creates a new frame with circles' do
      expect {
        post frames_path, params: valid_attributes
      }.to change(Frame, :count).by(1)
         .and change(Circle, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_response['id']).to be_present
      expect(json_response['circles'].count).to eq(1)
    end
  end

  context 'with invalid parameters' do
    it 'returns an error when required attributes are missing' do
      invalid_attributes = {
        frame: {
          center_x: nil,
          center_y: 10.0,
          width: 0,
          height: -5
        }
      }

      post frames_path, params: invalid_attributes

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response['errors']).to include(
        "Center x can't be blank",
        "Width must be greater than 0",
        "Height must be greater than 0"
      )
    end

    it 'returns an error when circles overlap' do
      overlapping_circles = {
        frame: {
          center_x: 10.0,
          center_y: 10.0,
          width: 8.0,
          height: 6.0,
          circles_attributes: [
            {
              center_x: 10.0,
              center_y: 10.0,
              diameter: 4.0
            },
            {
              center_x: 10.0,
              center_y: 10.0,
              diameter: 3.0
            }
          ]
        }
      }

      post frames_path, params: overlapping_circles

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response['errors']).to include('Circles cannot touch')
    end

    it 'returns an error when a circle does not fit inside the frame' do
      oversized_circle = {
        frame: {
          center_x: 10.0,
          center_y: 10.0,
          width: 4.0,
          height: 4.0,
          circles_attributes: [
            {
              center_x: 10.0,
              center_y: 10.0,
              diameter: 6.0
            }
          ]
        }
      }

      post frames_path, params: oversized_circle

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response['errors']).to include('Circle must fit inside frame')
    end

    it 'returns an error when frames touch each other' do
      Frame.create!(
        center_x: 20.0,
        center_y: 20.0,
        width: 5.0,
        height: 5.0
      )

      touching_frame = {
        frame: {
          center_x: 18.0,
          center_y: 18.0,
          width: 5.0,
          height: 5.0
        }
      }

      post frames_path, params: touching_frame

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response['errors']).to include('cannot touch another frame')
    end
  end

  private

  def json_response
    JSON.parse(response.body)
  end
end
