
      FUNCTION AV(IBUF,ISKIP,NUMBER)
C....... FUNCTION TO AVERAGE 'NUMBER' OF ELEMENTS FROM IBUF,
C        SKIPPING 'ISKIP' BETWEEN EACH, AND RETURN THE RESULT 
C        IN A FLOATING-POINT RETURN.    
C 
      integer*2 ibuf
      DIMENSION IBUF(1) 
      IF(NUMBER.LE.0) RETURN
C 
      J=1 
      A=0.
      DO 1 I=1,NUMBER 
      A=A+IBUF(J) 
1     J=J+ISKIP 
C 
      AV=A/NUMBER 
C 
      RETURN
      END 
      subroutine flta(ibuf,iskip,number,buf) 
C....... THIS IS A SUBROUTINE TO FLOAT INTEGER VALUES.
C....... INPUT: 
C            IBUF : ARRAY OF INTEGER VALUES 
C            ISKIP  INTEGER WORDS TO SKIP BETWEEN VALUES
C            NUMBER:  NUMBER OF ITERATIONS, WORDS TO FLOAT
C....... OUTPUT:
C            BUF : BUFFER FILLED WITH FLOATING POINT NUMBERS
      integer*2 ibuf
      DIMENSION IBUF(1),BUF(1)
      IF(NUMBER.LE.0) RETURN
C 
      J=1 
      DO 1 I=1,NUMBER 
      BUF(I)=IBUF(J)
1     J=J+ISKIP 
C 
      RETURN
      END 
      FUNCTION DEW(TFP) 
C SHOULD ONLY ENTER FOR TFP LESS THAN 0 
      DIMENSION T(47) 
      DATA T/0.002,1.133,2.265,3.392,4.516,5.640,6.760,7.883,9.000, 
     $  10.114,11.226,12.335,13.443,14.550,15.654,16.757,17.855,
     $  18.961,20.056,21.151,22.238,23.331,24.420,25.506,26.611,
     $  27.673,28.752,29.831,30.907,31.980,33.054,34.124,35.194,
     $  36.261,37.324,38.387,39.452,40.511,41.565,42.625,43.671,
     $  44.731,45.775,46.820,47.865,48.909,49.949/
C THESE VALUES ARE FROM SMITHSONIAN TABLES.  ROUTINE USES INTERPOLATION 
C BETWEEN THESE VALUES. 
      IF(TFP.GT.0.) GO TO 9 
      IF(TFP.LE.-46.) GO TO 8 
      J=-TFP
      I=J+1 
      DEW=-T(I)+(TFP+J)*(T(I+1)-T(I)) 
      RETURN
9     DEW=-999. 
      RETURN
8     DEW=-49.949+1.0436*(TFP+46.)
      RETURN
      END 
      function unvrt(ia)
      integer*2 ia(2)
      integer*2 ja(2)
      integer*4 ka
      equivalence (ja,ka)
      ja(1)=ia(1)
      ja(2)=ia(2)
      ja(2)=iand(ja(2),z'7fff')
      a=ka
      if(iand(ja(2),z'8000').ne.0) a=a+2.1474836e9
      unvrt=a
      return
      end
