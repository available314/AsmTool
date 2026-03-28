#include <iostream>

int add_asm(int a, int b) {
    int result;
    __asm__ (
        "movl %1, %%eax\n\t"
        "addl %2, %%eax\n\t"
        "movl %%eax, %0"
        : "=r" (result)
        : "r" (a), "r" (b)
        : "%eax"
    );
    return result;
}

int main() {
    std::cout << "=== Example 1: Simple Assembly ===" << std::endl;
    
    for (int i = 1; i <= 5; i++) {
        std::cout << i << " + " << i*2 << " = " << add_asm(i, i*2) << std::endl;
    }
    
    return 0;
}
