// Multiply two 2s comp numbers
int main() {
    char a = 5;
    char b = 6;

    unsigned char abs_a, abs_b;
    int sign_count = 0;


    unsigned char c1, c0;


    if (a < 0) {
        abs_a = (unsigned char)(-a);
        sign_count++;
    } else {
        abs_a = (unsigned char)(a);
    }


    if (b < 0) {
        abs_b = (unsigned char)(-b);
        sign_count++;
    } else {
        abs_b = (unsigned char)(b);
    }


    int result = 0;


    for (int i = 0; i < 8; ++i) {
        if ((abs_b >> i) & 1) {
            result += abs_a << i;
        }
    }


    if (sign_count & 1)
        result = -result;


    char location2 = (result >> 8) & 0xFF;
    char location3 = result & 0xFF;


    return 0;
}