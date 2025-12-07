cmake_minimum_required(VERSION 4.0)
project(.)

set(CMAKE_CXX_STANDARD 17)

#include_directories(.)

add_executable(p03_pathtrace src/main.cpp)

target_include_directories(p03_pathtrace PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_include_directories(p03_pathtrace PUBLIC ./include)

# add amalgamated source file for jsoncpp
target_sources(p03_pathtrace PRIVATE include/json/jsoncpp.cpp)