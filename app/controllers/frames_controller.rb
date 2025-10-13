# app/controllers/frames_controller.rb
class FramesController < ApplicationController
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity_response
  rescue_from ActionController::ParameterMissing, with: :render_parameter_missing_response

  def create
    frame = Frame.new(frame_params)
    
    if frame.save
      render json: frame_with_circles(frame), status: :created
    else
      render json: { errors: frame.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def frame_params
    params.require(:frame).permit(
      :center_x, 
      :center_y, 
      :width, 
      :height,
      circles_attributes: [
        :center_x,
        :center_y,
        :diameter
      ]
    )
  end

  def frame_with_circles(frame)
    {
      id: frame.id,
      center_x: frame.center_x,
      center_y: frame.center_y,
      width: frame.width,
      height: frame.height,
      created_at: frame.created_at,
      updated_at: frame.updated_at,
      circles: frame.circles.map do |circle|
        {
          id: circle.id,
          center_x: circle.center_x,
          center_y: circle.center_y,
          diameter: circle.diameter,
          created_at: circle.created_at,
          updated_at: circle.updated_at
        }
      end
    }
  end

  def render_unprocessable_entity_response(exception)
    render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
  end

  def render_parameter_missing_response(exception)
    render json: { errors: ["Parâmetro 'frame' é obrigatório"] }, status: :unprocessable_entity
  end
end
