
set pagination off
set logging file log.txt
set logging enable on

printf "keys = Tw hw mflux qconv time\n"
b surface.d:269
condition 1 rhs==true
commands
silent
print mass_fractions
print Xs0
continue
end

b edict.d:239
condition 2 rhs==true
commands
silent
print Tw.re
print hw.re
print mflux
print qconv.re
print qpyro.re
frame 4
print params.simtime
continue
end

r

