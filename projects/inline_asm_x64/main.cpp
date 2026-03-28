#include <cstdint>
#include <iostream>

extern "C" int32_t find_smallest(const int32_t *array, int32_t count);

int64_t add_numbers(int64_t a, int64_t b) {
  int64_t result;
  asm volatile("addq %%rbx, %%rax" : "=a"(result) : "a"(a), "b"(b));
  return result;
}

int64_t multiply_numbers(int64_t a, int64_t b) {
  int64_t result;
  asm volatile("imulq %%rbx, %%rax" : "=a"(result) : "a"(a), "b"(b));
  return result;
}

int64_t factorial(int64_t n) {
  if (n <= 1)
    return 1;
  int64_t result = 1;
  for (int64_t i = 2; i <= n; i++) {
    asm volatile("imulq %%rbx, %%rax" : "+a"(result) : "b"(i));
  }
  return result;
}

void swap_values(int &a, int &b) {
  int temp = a;
  a = b;
  b = temp;
}

int main() {
  std::cout << "=== x86_64 Inline Assembly Examples ===" << std::endl;
  std::cout << std::endl;

  int64_t a = 15, b = 7;

  std::cout << "a = " << a << ", b = " << b << std::endl;
  std::cout << "add_numbers(a, b) = " << add_numbers(a, b) << std::endl;
  std::cout << "multiply_numbers(a, b) = " << multiply_numbers(a, b)
            << std::endl;
  std::cout << std::endl;

  int64_t n = 6;
  std::cout << "factorial(" << n << ") = " << factorial(n) << std::endl;
  std::cout << std::endl;

  int x = 100, y = 200;
  std::cout << "Before swap: x = " << x << ", y = " << y << std::endl;
  swap_values(x, y);
  std::cout << "After swap:  x = " << x << ", y = " << y << std::endl;
  std::cout << std::endl;

  // Test find_smallest from separate .asm file
  int32_t arr[] = {42, 17, 89, 3, 56, 21, 8, 73};
  int32_t count = sizeof(arr) / sizeof(arr[0]);
  int32_t smallest = find_smallest(arr, count);
  std::cout << "Array: {42, 17, 89, 3, 56, 21, 8, 73}" << std::endl;
  std::cout << "Smallest (ASM): " << smallest << std::endl;

  return 0;
}
