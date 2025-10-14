require 'swagger_helper'

RSpec.describe 'Circles API', type: :request do
  # -------------------------------
  # POST /frames/{frame_id}/circles
  # -------------------------------
  path '/frames/{frame_id}/circles' do
    post 'Adds a circle to a frame' do
      tags 'Circles'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :frame_id, in: :path, type: :integer, description: 'ID of the frame'
      parameter name: :circle, in: :body, schema: {
        type: :object,
        properties: {
          center_x: { type: :number, example: 10.0 },
          center_y: { type: :number, example: 15.0 },
          diameter: { type: :number, example: 5.0 }
        },
        required: %w[center_x center_y diameter]
      }

      response '201', 'circle created' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let(:frame_id) { frame.id }
        let(:circle) { { circle: { center_x: 10, center_y: 15, diameter: 5 } } }
        run_test!
      end

      response '422', 'validation error' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let(:frame_id) { frame.id }
        let(:circle) { { circle: { center_x: nil } } }
        run_test!
      end
    end
  end

  # -------------------------------
  # PUT /circles/:id
  # -------------------------------
  path '/circles/{id}' do
    put 'Updates a circle position' do
      tags 'Circles'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :id, in: :path, type: :integer, description: 'ID of the circle'
      parameter name: :circle, in: :body, schema: {
        type: :object,
        properties: {
          center_x: { type: :number, example: 20.0 },
          center_y: { type: :number, example: 25.0 }
        },
        required: %w[center_x center_y]
      }

      response '200', 'circle updated' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let(:circle_record) { Circle.create!(frame: frame, center_x: 20, center_y: 20, diameter: 5) }
        let(:id) { circle_record.id }
        let(:circle) { { center_x: 20, center_y: 25 } }
        run_test!
      end

      response '422', 'validation error' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let(:circle_record) { Circle.create!(frame: frame, center_x: 20, center_y: 20, diameter: 5) }
        let(:id) { circle_record.id }
        let(:circle) { { center_x: nil } }
        run_test!
      end
    end
  end

  # -------------------------------
  # GET /circles
  # -------------------------------
  path '/circles' do
    get 'Lists circles inside a radius' do
      tags 'Circles'
      produces 'application/json'

      parameter name: :center_x, in: :query, type: :number, required: true
      parameter name: :center_y, in: :query, type: :number, required: true
      parameter name: :radius, in: :query, type: :number, required: true
      parameter name: :frame_id, in: :query, type: :integer, required: false

      response '200', 'list of circles' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let!(:circle1) { Circle.create!(frame: frame, center_x: 20, center_y: 20, diameter: 5) }
        let!(:circle2) { Circle.create!(frame: frame, center_x: 40, center_y: 40, diameter: 5) }

        let(:center_x) { 10 }
        let(:center_y) { 10 }
        let(:radius) { 15 }
        run_test!
      end
    end
  end

  # -------------------------------
  # DELETE /circles/:id
  # -------------------------------
  path '/circles/{id}' do
    delete 'Deletes a circle' do
      tags 'Circles'
      produces 'application/json'

      parameter name: :id, in: :path, type: :integer, description: 'ID of the circle'

      response '204', 'circle deleted' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let!(:circle_record) { Circle.create!(frame: frame, center_x: 20, center_y: 20, diameter: 5) }
        let(:id) { circle_record.id }
        run_test!
      end

      response '404', 'circle not found' do
        let(:id) { 9999 }
        run_test!
      end
    end
  end
end
