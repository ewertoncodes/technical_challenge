require 'swagger_helper'

RSpec.describe 'Frames API', type: :request do
  path '/frames' do
    post 'Creates a new frame' do
      tags 'Frames'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :frame, in: :body, schema: {
        type: :object,
        properties: {
          width: { type: :number, example: 100.0 },
          height: { type: :number, example: 80.0 },
          center_x: { type: :number, example: 50.0 },
          center_y: { type: :number, example: 50.0 },
          circles_attributes: {
            type: :array,
            items: {
              type: :object,
              properties: {
                center_x: { type: :number, example: 10.0 },
                center_y: { type: :number, example: 10.0 },
                diameter: { type: :number, example: 5.0 }
              },
              required: %w[center_x center_y diameter]
            }
          }
        },
        required: %w[width height center_x center_y]
      }

      response '201', 'frame created' do
        let(:frame) { { width: 100.0, height: 80.0, center_x: 50.0, center_y: 50.0 } }
        run_test!
      end

      response '422', 'validation error' do
        let(:frame) { { width: nil } }
        run_test!
      end
    end
  end

  path '/frames/{id}' do
    get 'Returns frame details and circle metrics' do
      tags 'Frames'
      produces 'application/json'

      parameter name: :id, in: :path, type: :integer, description: 'ID of the frame'

      response '200', 'frame details' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let!(:circle1) { Circle.create!(frame: frame, center_x: 10, center_y: 15, diameter: 5) }
        let!(:circle2) { Circle.create!(frame: frame, center_x: 90, center_y: 70, diameter: 5) }

        let(:id) { frame.id }

        schema type: :object,
          properties: {
            id: { type: :integer },
            center_x: { type: :number },
            center_y: { type: :number },
            width: { type: :number },
            height: { type: :number },
            total_circles: { type: :integer },
            circle_topmost: { 
              type: :object,
              properties: {
                id: { type: :integer },
                center_x: { type: :number },
                center_y: { type: :number },
                diameter: { type: :number }
              },
              nullable: true
            },
            circle_bottommost: { 
              type: :object,
              properties: {
                id: { type: :integer },
                center_x: { type: :number },
                center_y: { type: :number },
                diameter: { type: :number }
              },
              nullable: true
            },
            circle_leftmost: { 
              type: :object,
              properties: {
                id: { type: :integer },
                center_x: { type: :number },
                center_y: { type: :number },
                diameter: { type: :number }
              },
              nullable: true
            },
            circle_rightmost: { 
              type: :object,
              properties: {
                id: { type: :integer },
                center_x: { type: :number },
                center_y: { type: :number },
                diameter: { type: :number }
              },
              nullable: true
            },
            created_at: { type: :string, format: 'date-time' },
            updated_at: { type: :string, format: 'date-time' }
          },
          required: %w[id center_x center_y width height total_circles created_at updated_at]

        run_test!
      end

      response '404', 'frame not found' do
        let(:id) { 9999 }
        run_test!
      end
    end
  end

  path '/frames/{id}' do
    delete 'Deletes a frame (only if no circles exist)' do
      tags 'Frames'
      produces 'application/json'

      parameter name: :id, in: :path, type: :integer, description: 'ID of the frame'

      response '204', 'frame deleted' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let(:id) { frame.id }
        run_test!
      end

      response '422', 'cannot delete frame with circles' do
        let(:frame) { Frame.create!(width: 100, height: 80, center_x: 50, center_y: 50) }
        let!(:circle1) { Circle.create!(frame: frame, center_x: 10, center_y: 15, diameter: 5) }

        let(:id) { frame.id }
        run_test!
      end
    end
  end
end
