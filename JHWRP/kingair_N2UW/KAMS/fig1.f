      program fig1  
c....... construct figure showing depletion times for accretional
c..         growth
      data cmin/0.01/,cmax/1000./,dmin/100./,dmax/10000./
      data pi/3.1415926/
      data dens/0.2/
      call opngks
      call set(0.2,0.8,0.2,0.8,cmin,cmax,dmin,dmax,4)    
      call labmod('(f7.2)','(f6.0)',7,5,15,15,0,0,0)
      call setusv('LW',2500)
      call gridal(1,1,1,1,1,1,5,0,0)
      do 50 i=1,5
      tau=10.**(i-1)
      d=dmin/2.*1.e-4
      vt=fallv(d,dens)
      conc=1./(tau*pi*(d/2.)**2*vt)
      conc=conc*1.e3
      call frstpt(conc,d*1.e-4)
      d1l=alog10(dmin)
      d2l=alog10(dmax)
      do 10 j=1,100
      dl=d1l+(d2l-d1l)*j/100.
      d=10.**dl
      d=d*1.e-4
      vt=fallv(d,dens)
      conc=1./(tau*pi*(d/2.)**2*vt)
      conc=conc*1.e3
      call vector(conc,d*1.e4)
10    continue
50    continue
      call gsclip(0)
      call wtstr(3.,55.,'CONCENTRATION [L  ]',18,0,0)
      call wtstr(3.,61.,'                -1 ',18,0,0)
      call wtstr(0.0008,1000.,'DIAMETER [um]',18,90,0)
      call frame
      call clsgks
      end
C.....TERMINAL FALL SPEED OF RAINDROPS
      FUNCTION FALLV(DD,RHO)
C.....INPUT:  DD=DIAMETER, RHO=PARTICLE DENSITY, T,P=AIR TEMP AND PR
C.....ALL UNITS ARE CGS EXCEPT PRESSURE, WHICH ENTERS IN MB.
C.....IN PARTICULAR, OUTPUT FALLV IS CM/S 
      DIMENSION B(7),C(6) 
      data t/-10./,p/600./
      DATA VISC0/1.718E-4/,SIGMA0/75.7/ 
      DATA B/-0.318657E1,0.992696,-0.153193E-2,-0.987059E-3,
     $   -0.578878E-3,0.855176E-4,-0.327815E-5/ 
      DATA C/-0.500015E1,0.523778E1,-0.204914E1,0.475294, 
     $   -0.542819E-1,0.238449E-2/
      A=DD/2. 
      TA=T+273.15 
      DENS=P*1.E3*28.9644/(8.314E7*TA)
      VISC=VISC0+0.0049E-4*T
      IF(T.LT.0.) VISC=VISC-1.2E-9*T**2 
      SIGMA=SIGMA0-0.154*T
C.....THERE ARE TWO REGIMES, SEPARATED AT 1 MM DIAMETER 
C.....SEPARATION IS DUE TO DEFORMATION OF DROP FROM SPHERICAL 
C.....   AT SIZES LARGER THAN 1 MM
      IF(A.GT.500.E-4) GO TO 500
C.....REGIME I:  DIAMETER SMALLER THAN 1 MM 
      CDN2=32.*A**3*(RHO-DENS)*DENS*980.665/(3.*VISC**2)
      X=ALOG(CDN2)
      Y=B(1)
      DO 10 I=1,6 
      Y=Y+B(I+1)*X**I 
10    CONTINUE
C     WRITE(14,103) Y 
103   FORMAT("Y1=",E16.8) 
      RE=EXP(Y) 
      FALLV=VISC*RE/(2.*DENS*A) 
      RETURN
C 
C.....REGIME II:  DIAMETER LARGER THAN 1000 UM
500   CONTINUE
      BO=980.665*(RHO-DENS)*A**2/SIGMA
      PP=SIGMA**3*DENS**2/(VISC**4*980.665*(RHO-DENS))
      X=ALOG(16./3.*BO*PP**0.166666)
      Y=C(1)
      DO 510 I=1,5
      Y=Y+C(I+1)*X**I 
510   CONTINUE
C     WRITE(14,104) Y 
104   FORMAT("Y2=",E16.8) 
      RE=PP**0.166666*EXP(Y)
      FALLV=VISC*RE/(2.*DENS*A) 
      RETURN
      END 
