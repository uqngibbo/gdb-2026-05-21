/*
    Simple C example for cfteatime.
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

double area_ratio_from_mach(double M){
    double a = (k-1.0);
    double b = (k+1.0);

    double exponent = 0.5*b/a;
    double base = (1.0+0.5*a*M*M)/(0.5*b);
    return 1.0/M*pow(base, exponent);
}

double area_ratio_from_mach_derivative(double M){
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


int main() {
    double v1 = 180.0;
    double p1 = 500e3;
    double T1 = 470.0;
    double M1 = mach_number(v1, T1);
    printf("Mach Number at station 1 is %f\n", M1);

    double A_on_Astar = area_ratio_from_mach(M1);
    double A_on_Astar1= area_ratio_from_mach(M1+1e-5);
    double dAdM1= (A_on_Astar1 - A_on_Astar)/1e-5;
    double dAdM = area_ratio_from_mach_derivative(M1);
    printf("A on Astar @1 is %f\n", A_on_Astar);
    printf("Analytic derivative is %f\n", dAdM);
    printf("Finite diff derivative is %f\n", dAdM1);
    return 0;
}
