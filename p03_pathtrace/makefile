CC = g++
CFLAGS = -Wall -g
SRC = *.cpp
OBJ = *.h
TARGET = pathtrace

run: $(TARGET)
	./pathtrace > image.ppm

$(TARGET): $(OBJ)
	$(CC) $(CFLAGS) -o $@ $(SRC) $(OBJ)

clean:
	rm -f $(TARGET)