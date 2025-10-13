class Frame < ApplicationRecord
  validates :center_x, :center_y, :width, :height, presence: true
  validates :width, :height, numericality: { greater_than: 0 }
  has_many :circles, dependent: :destroy

  validate :no_touching_other_frames

  private

  def no_touching_other_frames
    Frame.where.not(id: id).each do |other_frame|
      if frames_touch?(self, other_frame)
        errors.add(:base, I18n.t('errors.messages.frames_cannot_touch'))
        break
      end
    end
  end

  def frames_touch?(frame1, frame2)

    frame1_left = frame1.center_x - (frame1.width / 2.0)
    frame1_right = frame1.center_x + (frame1.width / 2.0)
    frame1_top = frame1.center_y - (frame1.height / 2.0)
    frame1_bottom = frame1.center_y + (frame1.height / 2.0)

    frame2_left = frame2.center_x - (frame2.width / 2.0)
    frame2_right = frame2.center_x + (frame2.width / 2.0)
    frame2_top = frame2.center_y - (frame2.height / 2.0)
    frame2_bottom = frame2.center_y + (frame2.height / 2.0)


    (frame1_left <= frame2_right) && (frame1_right >= frame2_left) &&
    (frame1_top <= frame2_bottom) && (frame1_bottom >= frame2_top)
  end
end
