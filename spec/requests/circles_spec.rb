require 'rails_helper'

RSpec.describe 'Circles API', type: :request do
  let!(:frame) { create(:frame, center_x: 500, center_y: 500, width: 1000, height: 1000) }

  describe 'POST /frames/:frame_id/circles' do
    context 'with valid parameters' do
      it 'creates a circle' do
        valid_params = { circle: { center_x: 100, center_y: 100, diameter: 50 } }
        expect {
          post frame_circles_path(frame_id: frame.id), params: valid_params
        }.to change(Circle, :count).by(1)
        expect(response).to have_http_status(:created)
      end
    end

    context 'with invalid parameters' do
      it 'returns error if circle exceeds frame boundaries' do
        invalid_params = { circle: { center_x: 0, center_y: 0, diameter: 100 } }
        post frame_circles_path(frame_id: frame.id), params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response['errors']).to include(I18n.t('errors.messages.circle_must_fit_inside_frame'))
      end

      it 'returns error if circle collides with existing circle' do
        create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 50)
        overlapping = { circle: { center_x: 120, center_y: 100, diameter: 50 } }
        post frame_circles_path(frame_id: frame.id), params: overlapping
        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response['errors']).to include(I18n.t('errors.messages.circles_cannot_touch'))
      end
    end
  end

  describe 'PUT /circles/:id' do
    let!(:circle) { create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 50) }

    it 'updates a circle successfully' do
      put circle_path(circle.id), params: { circle: { center_x: 200, center_y: 200 } }
      expect(response).to have_http_status(:ok)
      expect(circle.reload.center_x).to eq(200)
    end

    it 'returns error if update causes collision' do
      create(:circle, frame: frame, center_x: 300, center_y: 300, diameter: 100)
      put circle_path(circle.id), params: { circle: { center_x: 300, center_y: 300 } }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response['errors']).to include(I18n.t('errors.messages.circles_cannot_touch'))
    end
  end

  describe 'GET /circles' do
    let!(:frame) { create(:frame, center_x: 150, center_y: 150, width: 500, height: 500) }
    let!(:circle1) { create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 20) }
    let!(:circle2) { create(:circle, frame: frame, center_x: 200, center_y: 200, diameter: 20) }

    it 'lists circles inside given radius' do
      get '/circles', params: { center_x: 100, center_y: 100, radius: 50, frame_id: frame.id }

      expect(response).to have_http_status(:ok)

      ids = JSON.parse(response.body).map { |c| c['id'] }
      expect(ids).to include(circle1.id)
      expect(ids).not_to include(circle2.id)
    end
  end


  describe 'DELETE /circles/:id' do
    let!(:circle) { create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 50) }

    it 'deletes the circle' do
      expect {
        delete circle_path(circle.id)
      }.to change(Circle, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end

    it 'returns 404 if circle does not exist' do
      delete circle_path(0)
      expect(response).to have_http_status(:not_found)
    end
  end

  private

  def json_response
    JSON.parse(response.body)
  end
end
