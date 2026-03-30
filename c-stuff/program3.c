// Multiply three 2s comp numbers

int main() {
    char a = -5;   // memory location 0
    char b = 6;    // memory location 1
    char c = -7;   // memory location 2 
    
    
    int sign_count = 0;  // # of negative negative numbers
    unsigned char abs_a, abs_b, abs_c;
    
    // get magnitude of each number, regardless of sign
    if (a < 0) {
        sign_count++;
        abs_a = (unsigned char)(-a);  // Two's complement negation
    } else {
        abs_a = (unsigned char)a;
    }
    
    if (b < 0) {
        sign_count++;
        abs_b = (unsigned char)(-b);
    } else {
        abs_b = (unsigned char)b;
    }
    
    if (c < 0) {
        sign_count++;
        abs_c = (unsigned char)(-c);
    } else {
        abs_c = (unsigned char)c;
    }
    
    // intermediate = |a| * |b|
    int intermediate = 0;
    for (int i = 0; i < 8; ++i) {
        if ((abs_b >> i) & 1) {
            intermediate += abs_a << i;
        }
    }
    
    // result = intermediate * |c|
    int result = 0;
    for (int i = 0; i < 8; ++i) {
        if ((abs_c >> i) & 1) {
            result += intermediate << i;
        }
    }
    
    // if 1 or 3 operands are negative, result is negative
    // if 0 or 2 operands are negative, result is positive
    if (sign_count % 2 == 1) {
        result = -result;
    }
    
    // split result into three bytes
    char location4 = (result >> 16) & 0xFF;  // highest bits
    char location5 = (result >> 8) & 0xFF;   // middle bits
    char location6 = result & 0xFF;          // lowest bits
}