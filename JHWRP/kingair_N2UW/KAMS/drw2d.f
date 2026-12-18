      SUBROUTINE DRW2D(IBUF)
c....... actual plots were made with an HP assembler-language
c..      routine.  This routine is a Fortran equivalent.
      implicit integer*2 (I-N)
      integer*2 ior
      DIMENSION IBUF(2048)
      data inf/0/
      if(inf.eq.0) then
         inf=1
         call opngks
      endif
      JPT=0 
      call set(0.1,0.9,0.1,0.9,0.,256.,0.,256.,1)
      call gsclip(0)
      DO 1 I=1,2048,2 
      IF(IBUF(I).EQ.-1 .and. ibuf(i+1).eq.-1) GO TO 1 
      X=MOD(I-1,512)/2
      idely=(i-1)/512
      yy=200.-40.*idely
         id=0
      IF(IBUF(I+1)) 8,7,8 
7     call frstpt(x,yy-0.5)
      call vector(x,yy-16.5)
      id=1
      GO TO 10
8     J=IAND(IBUF(I+1),z'7fff')
      DO 2 K=1,15 
      Y=YY-K  
      IF(IAND(J,1).EQ.1) then
         if(id.eq.1) call vector(x,y+0.5)
         id=0
      else
         if(id.eq.0) call frstpt(x,y+0.5)
         id=1
      endif
2     J=J/2
      Y=YY-16. 
      if(ibuf(i+1).lt.0) then
         if(id.eq.1) call vector(x,y+0.5)
         id=0
      else
         if(id.eq.0) call frstpt(x,y+0.5)
         id=1
      endif
10       YY=YY-16. 
      IF(IBUF(I)) 18,17,18
17    if(id.eq.0) call frstpt(x,yy+0.5)
      call vector(x,yy-15.5)
      id=1
      GO TO 1 
18    J=IAND(IBUF(I),z'7fff')
      DO 20 K=1,15 
      Y=YY-K  
      IF(IAND(J,1).EQ.1) then
         if(id.eq.1) call vector(x,y+0.5)
         id=0
      else
         if(id.eq.0) call frstpt(x,y+0.5)
         id=1
      endif
20    J=J/2
      Y=YY-16. 
      if(ibuf(i).lt.0) then
         if(id.eq.1) call vector(x,y+0.5)
         id=0
      else
         if(id.eq.0) call frstpt(x,y+0.5)
         id=1
         call vector(x,y-0.5)
      endif
1     CONTINUE
      call line(0.,200.,256.,200.)
      call line(0.,167.0,256.,167.0)
      call line(0.,160.,256.,160.)
      call line(0.,127.,256.,127.)
      call line(0.,120.,256.,120.)
      call line(0.,87.,256.,87.)
      call line(0.,80.,256.,80.)
      call line(0.,47.,256.,47.)
c....... wait on frame call to PMS where more info written to frame
c     call frame
c     write(6,101) (ibuf(i),i=1,100)
      RETURN
101   format(1x,su,16r20i5)
      END 
