# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  # Specify the folder where Swagger JSON files are generated
  config.swagger_root = Rails.root.join('swagger').to_s

  config.swagger_docs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Frames and Circles API',
        version: 'v1',
        description: 'API for managing frames and circles with geometric constraints'
      },
      paths: {},
      components: {
        schemas: {
          Frame: {
            type: :object,
            properties: {
              id: { type: :integer },
              width: { type: :number },
              height: { type: :number },
              center_x: { type: :number },
              center_y: { type: :number }
            },
            required: %w[width height center_x center_y]
          },
          Circle: {
            type: :object,
            properties: {
              id: { type: :integer },
              frame_id: { type: :integer },
              center_x: { type: :number },
              center_y: { type: :number },
              diameter: { type: :number }
            },
            required: %w[frame_id center_x center_y diameter]
          }
        }
      }
    }
  }

  config.swagger_format = :yaml
end
