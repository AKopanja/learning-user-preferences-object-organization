import pygame
from pygame.sprite import Sprite
import random
import cairosvg
import io
import csv
import math
from xml.etree import ElementTree as ET
import tkinter
from tkinter import messagebox
import time



# Press Shift+F10 to execute it or replace it with your code.
# Press Double Shift to search everywhere for classes, files, tool windows, actions, and settings.


width = 120
height = 100
svgFiles = ["1.svg","2.svg","3.svg","4.svg","5.svg","6.svg","7.svg","8.svg","9.svg","10.svg","11.svg","12.svg","13.svg", "14.svg",
            "15.svg","16.svg","17.svg","18.svg","19.svg","20.svg","21.svg","22.svg","23.svg","24.svg","25.svg"]
svgFile = ["freezer.svg"]
for svg_file in svgFile:
    # Read the SVG file
    with open(svg_file, "rb") as file:
        svg_data = file.read()

    # Scale and convert the SVG to PNG using cairosvg
    png_data = cairosvg.svg2png(bytestring=svg_data, output_width=400, output_height=250)

    # Save the PNG data to a file
    output_filename = f"output_{svg_file.replace('.svg', '.png')}"
    with open(output_filename, "wb") as output_file:
        output_file.write(png_data)

for svg_file in svgFiles:
    # Read the SVG file
    with open(svg_file, "rb") as file:
        svg_data = file.read()

    # Scale and convert the SVG to PNG using cairosvg
    png_data = cairosvg.svg2png(bytestring=svg_data, output_width=width, output_height=height)

    # Save the PNG data to a file
    output_filename = f"output_{svg_file.replace('.svg', '.png')}"
    with open(output_filename, "wb") as output_file:
        output_file.write(png_data)

class Shelf():
    def __init__(self, x, y):
        super().__init__()
        self.image = pygame.image.load("shelves.svg" or "freezer.svg")
        self.rect = self.image.get_rect()
        self.rect.x = x
        self.rect.y = y


class Groceries():
    def __init__(self, x, y):
        super().__init__()
        self.image = pygame.image.load(f"output_{random.choice(range(1, 26))}.png")
        self.rect = self.image.get_rect()
        self.rect.x = x
        self.rect.y = y

def distance(x1, y1, x2, y2):
    return math.sqrt((x2 - x1) ** 2 + (y2 - y1) ** 2)
def login():
    global USER
    username = username_entry.get()

    USER = username
    window.destroy()

    
def snap_to_nearest(event, grocerie):
    # Calculate the distance between the dropped label and each defined place
    defined_places = [(70, 166), (145, 166), (240, 165),(300, 165), (500, 150), (610, 150),
                      (80, 317), (190, 318), (300, 319), (490, 320), (545, 320),(610, 320),
                      (80, 440), (150, 440), (220, 440),(290, 440), (490, 510), (560, 510), (630, 510), (700, 510),
                      (80, 629), (150, 629), (220, 629), (290, 629), (490, 619),(560, 619),(630, 620), (700, 620)]
    grocerie = grocerie
    x, y = event.pos[0],event.pos[1]
    min_distance = float('inf')
    nearest_place = None
    for place in defined_places:
        d = distance(x, y, *place)
        if d < min_distance:
            min_distance = d
            nearest_place = place

    # Move the label to the nearest defined place
    if nearest_place:
        grocerie.rect.x = nearest_place[0]
        grocerie.rect.y = nearest_place[1]



def slaganje():
    pygame.init()

    window_size = (1200, 700)
    groceries=[]
    shelf = Shelf(50, 100)
    freezer = Shelf(300, 600)
    groc1 = Groceries(150, 100)
    groceries.append(groc1)

    groc2 = Groceries(150, 100)
    groceries.append(groc2)

    groc3 = Groceries(150, 100)
    groceries.append(groc3)

    groc4 = Groceries(150, 100)
    groceries.append(groc4)

    groc5 = Groceries(150, 100)
    groceries.append(groc5)

    groc6 = Groceries(150, 100)
    groceries.append(groc6)

    groc7 = Groceries(150, 100)
    groceries.append(groc7)

    groc8 = Groceries(150, 100)
    groceries.append(groc8)

    groc9 = Groceries(150, 100)
    groceries.append(groc9)
    button_width = 100
    button_height = 50

    button_color = (255, 105, 180)
    screen = pygame.display.set_mode(window_size)

    pygame.display.set_caption("sortiranje")
    a =2 #random.choice(range(1, 26))
    b =3#random.choice(range(1, 26))
    c =5 #random.choice(range(1, 26))
    d =11 #random.choice(range(1, 26))
    e =15 #random.choice(range(1, 26))
    f =18 #random.choice(range(1, 26))
    g =23 #random.choice(range(1, 25))
    h =24 #random.choice(range(1, 26))
    z=25
    elements = [a, b, c, d, e, f, g, h,z]
    pairs = []
    for i in range(len(elements)):
        for j in range(i + 1, len(elements)):
            pair = (elements[i], elements[j])
            pairs.append(pair)
    shelf_image = pygame.image.load("shelves.svg")
    freezer.image = pygame.image.load("output_freezer.png")
    groc1.image = pygame.image.load(f"output_{a}.png")
    groc2.image = pygame.image.load(f"output_{b}.png")
    groc3.image = pygame.image.load(f"output_{c}.png")
    groc4.image = pygame.image.load(f"output_{d}.png")
    groc5.image = pygame.image.load(f"output_{e}.png")
    groc6.image = pygame.image.load(f"output_{f}.png")
    groc7.image = pygame.image.load(f"output_{g}.png")
    groc8.image = pygame.image.load(f"output_{h}.png")
    groc9.image = pygame.image.load(f"output_{z}.png")


    shelf.rect.x = 30
    shelf.rect.y = 80
    freezer.rect.x = 450
    freezer.rect.y = 440

    groc1.rect.x = 1050
    groc1.rect.y = 50
    groc2.rect.x = 900
    groc2.rect.y = 50
    groc3.rect.x = 1050
    groc3.rect.y = 200
    groc4.rect.x = 900
    groc4.rect.y = 200
    groc5.rect.x = 1050
    groc5.rect.y = 350
    groc6.rect.x = 900
    groc6.rect.y = 350
    groc7.rect.x = 1050
    groc7.rect.y = 500
    groc8.rect.x = 900
    groc8.rect.y = 500
    groc9.rect.x = 1000
    groc9.rect.y = 600

    button_x = 1050
    button_y = 600
    button_color = (255, 105, 180)  # roza  0,180,180 plava





    font = pygame.font.Font(None, 24)
    button_label = font.render("Snimi", True, (0, 0, 0))
    activeBox = None

    running = True
    while running:

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False


            if event.type == pygame.MOUSEBUTTONDOWN:
                if event.button == 1: #to be sure its the left button
                    for num, file in enumerate(groceries):
                        if file.rect.collidepoint(event.pos):
                            activeBox = num


            if event.type == pygame.MOUSEBUTTONUP :
                 if event.button == 1:
                     activeBox = None


            if event.type == pygame.MOUSEMOTION:
                 if activeBox != None:
                     groceries[activeBox].rect.move_ip(event.rel)
                     snap_to_nearest(event,groceries[activeBox])

            if event.type == pygame.MOUSEBUTTONDOWN:
                mouse_pos = pygame.mouse.get_pos()
                #print(mouse_pos)
                if button_x <= mouse_pos[0] <= button_x + button_width and button_y <= mouse_pos[1] <= button_y + button_height:
                    print("Button clicked!")  #dodati kod sa cuvanje u csv
                    timestamp = time.strftime("%Y%m%d%H%M%S")
                    filename = f"data_{timestamp}.csv"
                    with open(filename, 'w', newline='') as file:
                        writer = csv.writer(file)
                      #  writer.writerow(pairs)
                        writer.writerow([USER])
                        for i in range(len(groceries)):
                            num = groceries[i]
                            for j in range(i + 1, len(groceries)):
                                num1 = groceries[j]
                                if num.rect.y == num1.rect.y:
                                    writer.writerow([(elements[i],elements[j]), "1"])
                                if num.rect.y != num1.rect.y:
                                    writer.writerow([(elements[i],elements[j]), "0"])
                












        screen.fill((0, 0, 0))

        screen.blit(shelf.image, (shelf.rect.x, shelf.rect.y))
        screen.blit(freezer.image, (freezer.rect.x, freezer.rect.y))
        screen.blit(groc1.image, (groc1.rect.x, groc1.rect.y))
        screen.blit(groc2.image, (groc2.rect.x, groc2.rect.y))
        screen.blit(groc3.image, (groc3.rect.x, groc3.rect.y))
        screen.blit(groc4.image, (groc4.rect.x, groc4.rect.y))
        screen.blit(groc5.image, (groc5.rect.x, groc5.rect.y))
        screen.blit(groc6.image, (groc6.rect.x, groc6.rect.y))
        screen.blit(groc7.image, (groc7.rect.x, groc7.rect.y))
        screen.blit(groc8.image, (groc8.rect.x, groc8.rect.y))
        screen.blit(groc9.image, (groc9.rect.x, groc9.rect.y))
        pygame.draw.ellipse(screen, button_color, (button_x, button_y, button_width, button_height))


        # Draw the button label
        label_x = button_x + (button_width - button_label.get_width()) // 2
        label_y = button_y + (button_height - button_label.get_height()) // 2
        screen.blit(button_label, (label_x, label_y))




        pygame.display.flip()
    pygame.quit()
#def print_hi(name):
    # Use a breakpoint in the code line below to debug your script.
 #   print(f'Hi, {name}')  # Press Ctrl+F8 to toggle the breakpoint.


# Press the green button in the gutter to run the script.
if __name__ == '__main__':
  #  print_hi('PyCharm')
  window = tkinter.Tk()
  window.title("Login form")
  window.geometry('340x440')
  window.configure(bg='#333333')

  frame = tkinter.Frame(bg='#333333')
  login_label = tkinter.Label(
      frame, text="Login", bg='#333333', fg="#FF3399", font=("Arial", 30))
  username_label = tkinter.Label(
      frame, text="Username", bg='#333333', fg="#FFFFFF", font=("Arial", 16))
  username_entry = tkinter.Entry(frame, font=("Arial", 16))
  login_button = tkinter.Button(
      frame, text="Login", bg="#FF3399", fg="#FFFFFF", font=("Arial", 16), command=login)
  login_label.grid(row=0, column=0, columnspan=2, sticky="news", pady=40)
  username_label.grid(row=1, column=0)
  username_entry.grid(row=1, column=1, pady=20)
  login_button.grid(row=3, column=0, columnspan=2, pady=30)

  frame.pack()

  window.mainloop()

  slaganje()


# See PyCharm help at https://www.jetbrains.com/help/pycharm/
