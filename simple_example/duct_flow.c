/*
    Simple C example for cfteatime, solve Example 9.4 from
    "Fluid Mechanics", Frank White, Chapter 9

    @author: Nick Gibbons
*/

#include <stdio.h>
#include <math.h>
#include <stdlib.h>

const double R = 287.0;
const double k = 1.4;

double mach_number(double v, double T){
    return v/sqrt(T*R*k);
}

double area_ratio_from_mach_number(double M){
    /* Equation 9.44 from White */
    double a = (k-1.0);
    double b = (k+1.0);

    double exponent = 0.5*b/a;
    double base = (1.0+0.5*a*M*M)/(0.5*b);
    return 1.0/M*pow(base, exponent);
}

double area_ratio_from_mach_derivative(double M){
    /* Derivative of equation 9.44 from White */
    double a = (k-1.0);
    double b = (k+1.0);

    double exponent = 0.5*b/a;
    double base = (1.0+0.5*a*M*M)/(b);

    double numerator0 = pow(2.0, exponent+1.0);
    double numerator1 = a*(exponent-0.5)*M*M-1.0;
    double numerator2 = pow(base, exponent);
    double denominator = M*M*(a*M*M + 2);
    return numerator0*numerator1*numerator2/denominator;
}

double mach_number_from_area_ratio(double Aratio, double Mguess) {
    /* Use Newton's method to solve M from a known Aratio */
    double M = Mguess;
    double Aguess = area_ratio_from_mach_number(M);
    double dAdM = area_ratio_from_mach_derivative(M);
    double Aerror = Aguess - Aratio;

    for(int i=0; i<10; i++){
        M = M - Aerror/dAdM;

        Aguess = area_ratio_from_mach_number(M);
        dAdM = area_ratio_from_mach_derivative(M);
        Aerror = Aguess - Aratio;
        double residual = fabs(Aerror);
        if (residual < 1e-7) { return M; }
    }
    printf("Failed to find correct Mach number for guess %e\n", Mguess);
    exit(1);
}

int main() {
    double v1 = 180.0;
    double p1 = 500e3;
    double T1 = 470.0;
    double M1 = mach_number(v1, T1);
    printf("Mach Number at station 1 is %f\n", M1);

    double A1 = 0.05;
    double throat_area_ratio = area_ratio_from_mach_number(M1);
    double throat_area = A1/throat_area_ratio;
    printf("Throat area is %f and ratio is %f\n", throat_area, throat_area_ratio);

    double A2 = 0.036;
    double area_ratio_two = A2/throat_area;
    double M2A= mach_number_from_area_ratio(area_ratio_two, 0.5);
    printf("Subsonic mach number   @2 %4.4f (White says 0.6758) \n", M2A);

    double M2B= mach_number_from_area_ratio(area_ratio_two, 1.5);
    printf("Supersonic mach number @2 %4.4f (White says 1.4001) \n", M2B);

    return 0;
}
