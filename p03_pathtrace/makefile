CC = g++
CFLAGS = -Wall -g
SRC = *.cpp
OBJ = *.h
TARGET = pathtrace

run: $(TARGET)
	./pathtrace > output/image.ppm

$(TARGET): $(OBJ) output
	$(CC) $(CFLAGS) -o output/$@ $(SRC) $(OBJ)

output:
	mkdir output

clean:
	rm -f $(TARGET)