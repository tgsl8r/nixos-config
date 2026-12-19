cmake_minimum_required(VERSION 3.28)
project(hello VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
# build/compile_commands.json for clangd
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_executable(hello src/main.cpp)
target_compile_options(hello PRIVATE -Wall -Wextra)

include(GNUInstallDirs)
install(TARGETS hello)

enable_testing()
add_test(NAME runs COMMAND hello)
set_tests_properties(runs PROPERTIES PASS_REGULAR_EXPRESSION "^Hello, world!")
