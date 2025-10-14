# db/seeds.rb

puts "Criando quadros e círculos..."

# Limpa dados anteriores
Circle.destroy_all
Frame.destroy_all

# Quadro 1 com 3 círculos
frame1 = Frame.create!(center_x: 200, center_y: 150, width: 400, height: 300)
Circle.create!(frame: frame1, center_x: 150, center_y: 120, diameter: 50)
Circle.create!(frame: frame1, center_x: 250, center_y: 180, diameter: 60)
Circle.create!(frame: frame1, center_x: 300, center_y: 200, diameter: 40)

# Quadro 2 sem círculos
frame2 = Frame.create!(center_x: 700, center_y: 200, width: 300, height: 200)

# Quadro 3 com 2 círculos
frame3 = Frame.create!(center_x: 400, center_y: 500, width: 350, height: 250)
Circle.create!(frame: frame3, center_x: 350, center_y: 450, diameter: 70)
Circle.create!(frame: frame3, center_x: 420, center_y: 520, diameter: 50)
