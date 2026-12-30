#include <cstdio>
#include "shape.hpp"
int main() {
  geo::Circle a(1.0), b(2.0);
  std::printf("%f\n", geo::total_area(a, b));
  return 0;
}
