      SUBROUTINE OUT(IDCB,IRRR,NAME,ISIZE,ITYPE,ISCC,ICR,ICODE,A)
      implicit integer*2 (I-N)
      COMMON IBUF(2050),NWD,IWD,IYR,IMO,IDY,IHR,IMIN,ISEC,
     A       MSEC, IRNGA, IRNGB, IRATE, IPROBE, 
     A       IAOVLD, IBOVLD, IX, IY, IA, IEDGE, JEDGE, NGAP,ITMWRD(2),
     A       I2DDP, IERR, ISPACE, 
C    $       KX(100), KY(100),
     B       DECL, ISLOW, NREC, NFILE, LU,
     B       VALUE(64), PVALUE(64), IPRAM(5),AVALUE(64),
     $       JTMWRD(684)
c     CHARACTER NAME*32,DIRPATH*9,IFLNAM*6
      character*23 pname
      character*6 name
      character*29 fname
      DIMENSION IDCB(16)
      DIMENSION A(64) 
      DIMENSION OUTB(640) 
      DIMENSION IOUTB(1280) 
      EQUIVALENCE(OUTB,IOUTB) 
      data pname/'/users/science/al/data/'/
      save NN,fname,pname
c....... ICODE < 0: end run; =0: normal output; >0: initialize
      IF(ICODE) 1,2,3 
c....... normal output
2     CONTINUE
      NN=NN+1 
C     DO 10 I=1,64
C10   OUTB(I,NN)=A(I) 
      MM=64*(NN-1)+1
      CALL VMOV(A,1,OUTB(MM),1,64)
C     WRITE(1,1255)A(2),A(43),OUTB(43,NN),IOUTB(128,NN) 
C1255 FORMAT(1X,3F10.2,I20) 
c     IF(IOUTB(128,NN).LE.0)WRITE(4,1256)A(2) 
1256  FORMAT("    VIS PROBLEM DETECTED AT "I10) 
      IF(NN.LT.10) RETURN 
      write(3,ERR=95) (ioutb(kk),kk=1,1280)
c     write(3,ERR=95) ioutb
      MREC = MREC + 10
      NN=0
      RETURN
95    write(6,'(" error writing to file ",(a29))') fname
      close(3,iostat=ios,status='KEEP')
      stop
c     write(6,'(" date,time,mrec=",2f9.0,i7)') buf(1,1),buf(2,1),mrec
c
c....... initialization section
3     CONTINUE
      fname=pname//name
      open(3,file=fname,status='NEW',access='SEQUENTIAL',
     $   form='UNFORMATTED',recl=2560,iostat=ios,ERR=91) 
      write(6,'(" new file created, name=",a29)') fname
      MREC=0
      NN=0
      return    
c
91    write(6,'(" error opening file ",(a),", code",i5)') fname,ios 
      stop
c
c....... termination section
1     CONTINUE
      close(3,iostat=istat,status='KEEP')
      write(6,'(" file closed, number of records=",i6)') MREC
      return  
      END 
