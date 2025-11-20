CC = g++ -g
CFLAGS = -Wall -O0
SRC = main.cpp
OBJ = *.h
TARGET = pathtrace

run: $(TARGET)
	cd output && ./$(TARGET) > image.ppm

$(TARGET): $(OBJ) output
	$(CC) $(CFLAGS) -o output/$@ $(SRC)

output:
	mkdir output

clean:
	rm -f $(TARGET)