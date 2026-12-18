
FFLAGS =  -g

LIB = /usr/local/lib/libdashchar.o -lncarg -lncargks /users/science/al/subs/coopl.a

OBJS =  kamsm.o kcalc.o input.o pms.o subs.o cio.o twod.o unpak.o drw2d.o

kams: $(OBJS)
	f77 $(FFLAGS) $(OBJS) $(LIB) -o $@
