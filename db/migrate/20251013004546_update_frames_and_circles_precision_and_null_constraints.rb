class UpdateFramesAndCirclesPrecisionAndNullConstraints < ActiveRecord::Migration[8.0]
  def change
    change_table :frames do |t|
      t.change :center_x, :decimal, precision: 8, scale: 2, null: false
      t.change :center_y, :decimal, precision: 8, scale: 2, null: false
      t.change :width, :decimal, precision: 8, scale: 2, null: false
      t.change :height, :decimal, precision: 8, scale: 2, null: false
    end

    change_table :circles do |t|
      t.change :center_x, :decimal, precision: 8, scale: 2, null: false
      t.change :center_y, :decimal, precision: 8, scale: 2, null: false
      t.change :diameter, :decimal, precision: 8, scale: 2, null: false
    end
  end
end
