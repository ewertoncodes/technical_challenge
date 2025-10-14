# app/controllers/frames_controller.rb
class FramesController < ApplicationController
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity_response
  rescue_from ActionController::ParameterMissing, with: :render_parameter_missing_response

  def index
    frames = Frame.all
    render json: frames
  end

  def create
    frame = Frame.new(frame_params)

    if frame.save
      render json: frame_with_circles(frame), status: :created
    else
      render json: { errors: frame.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def show
    frame = Frame.find(params[:id])
    render json: frame_with_metrics(frame)
  end

  def destroy
    frame = Frame.find(params[:id])

    if frame.circles.exists?
      render json: { errors: [ "cannot delete frame with circles" ] }, status: :unprocessable_entity
    else
      frame.destroy
      head :no_content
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
      center_x: frame.center_x.to_f,
      center_y: frame.center_y.to_f,
      width: frame.width.to_f,
      height: frame.height.to_f,
      created_at: frame.created_at,
      updated_at: frame.updated_at,
      circles: frame.circles.map do |circle|
        {
          id: circle.id,
          center_x: circle.center_x.to_f,
          center_y: circle.center_y.to_f,
          diameter: circle.diameter.to_f,
          created_at: circle.created_at,
          updated_at: circle.updated_at
        }
      end
    }
  end

  def frame_with_metrics(frame)
    circles = frame.circles

    {
      id: frame.id,
      center_x: frame.center_x.to_f,
      center_y: frame.center_y.to_f,
      width: frame.width.to_f,
      height: frame.height.to_f,
      total_circles: circles.count,
      circle_topmost: serialize_circle(circles.min_by(&:center_y)),
      circle_bottommost: serialize_circle(circles.max_by(&:center_y)),
      circle_leftmost: serialize_circle(circles.min_by(&:center_x)),
      circle_rightmost: serialize_circle(circles.max_by(&:center_x)),
      created_at: frame.created_at,
      updated_at: frame.updated_at
    }
  end

  def serialize_circle(circle)
    return nil unless circle
    {
      id: circle.id,
      center_x: circle.center_x.to_f,
      center_y: circle.center_y.to_f,
      diameter: circle.diameter.to_f
    }
  end

  def render_unprocessable_entity_response(exception)
    render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
  end

  def render_parameter_missing_response(exception)
    render json: { errors: [ "Parâmetro 'frame' é obrigatório" ] }, status: :unprocessable_entity
  end
end
