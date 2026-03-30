#include <stdio.h>

// Find min and max hamming distance for a list of 8 chars
int main() {
    int max = 0;
    int min = 8;
    char stuff[8] = {
        0b11111111, 
        0b10010101, 
        0b10101010, 
        0b10000111, 
        0b11011101, 
        0b00001000, 
        0b10101111, 
        0b10000111
    }; // Assume stuff has been pre-filled with values
    for (int i = 0; i < 7; ++i) {
        for (int j = i+1; j < 8; ++j) {
            char a = stuff[i];
            char b = stuff[j];
            char c = a ^ b;
            int diff = 0;
            for (int k = 0; k < 8; ++k) {
                char d = c >> k;
                diff += (d & 1);
            }
            if (diff < min) min = diff;
            if (diff > max) max = diff;
        }
    }

    printf("Max: %d\n", max);
    printf("Min: %d\n", min);
    return 0;
}