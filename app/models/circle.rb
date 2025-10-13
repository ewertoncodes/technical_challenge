class Circle < ApplicationRecord
  belongs_to :frame

  validates :center_x, :center_y, :diameter, presence: true
  validates :diameter, numericality: { greater_than: 0 }
  
  validate :no_collision_with_other_circles
  validate :must_fit_inside_frame

  private

  def no_collision_with_other_circles
    return unless frame && center_x && center_y && diameter

    colliding_circle = frame.circles
                           .where.not(id: id)
                           .detect { |other| circles_touch?(self, other) }

    if colliding_circle
      errors.add(:base, I18n.t('errors.messages.circles_cannot_touch'))
    end
  end

  def circles_touch?(circle1, circle2)
    distance = Math.sqrt(
      (circle1.center_x - circle2.center_x)**2 + 
      (circle1.center_y - circle2.center_y)**2
    )
    
    sum_radii = (circle1.diameter + circle2.diameter) / 2.0
    distance <= sum_radii
  end

  def must_fit_inside_frame
    return unless frame && center_x && center_y && diameter

    radius = diameter / 2.0
    
    frame_left = frame.center_x - (frame.width / 2.0)
    frame_right = frame.center_x + (frame.width / 2.0)
    frame_top = frame.center_y - (frame.height / 2.0)
    frame_bottom = frame.center_y + (frame.height / 2.0)
    
    circle_left = center_x - radius
    circle_right = center_x + radius
    circle_top = center_y - radius
    circle_bottom = center_y + radius

    if circle_left < frame_left || circle_right > frame_right ||
       circle_top < frame_top || circle_bottom > frame_bottom
      errors.add(:base, I18n.t('errors.messages.circle_must_fit_inside_frame'))
    end
  end
end
