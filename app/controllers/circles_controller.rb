class CirclesController < ApplicationController
  before_action :set_circle, only: [ :update, :destroy ]
  before_action :set_frame, only: [ :create ]

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity_response

  def create
    circle = @frame.circles.new(circle_params)

    if circle.save
      render json: circle, status: :created
    else
      render json: { errors: circle.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @circle.update(circle_params)
      render json: @circle, status: :ok
    else
      render json: { errors: @circle.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def index
    if params[:frame_id].present?
      frame = Frame.find(params[:frame_id])
      circles = frame.circles
    else
      circles = Circle.all
    end

    if params[:center_x].present? && params[:center_y].present? && params[:radius].present?
      cx = params[:center_x].to_f
      cy = params[:center_y].to_f
      radius = params[:radius].to_f

      circles = circles.select do |circle|
        distance = Math.sqrt((circle.center_x - cx)**2 + (circle.center_y - cy)**2)
        distance + circle.diameter / 2.0 <= radius
      end
    end

    render json: circles, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Frame not found" }, status: :not_found
  end


  def destroy
    @circle.destroy
    head :no_content
  end

  private

  def set_circle
    @circle = Circle.find(params[:id])
  end

  def set_frame
    @frame = Frame.find(params[:frame_id])
  end

  def circle_params
    params.require(:circle).permit(:center_x, :center_y, :diameter)
  end

  def render_not_found
    render json: { errors: [ "Circle or Frame not found" ] }, status: :not_found
  end

  def render_unprocessable_entity_response(exception)
    render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
  end
end
