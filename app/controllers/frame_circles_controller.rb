class FrameCirclesController < ApplicationController
  before_action :set_frame

  def create
    circle = @frame.circles.new(circle_params)

    if circle.save
      render json: circle, status: :created
    else
      render json: { errors: circle.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_frame
    @frame = Frame.find(params[:frame_id])
  rescue ActiveRecord::RecordNotFound
    render json: { errors: [ "Frame not found" ] }, status: :not_found
  end

  def circle_params
    params.require(:circle).permit(:center_x, :center_y, :diameter)
  end
end
