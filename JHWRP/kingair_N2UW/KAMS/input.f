      SUBROUTINE INPUT (ISTAT,IDRW2D,MINI)
c.......    ,&dOHAWAII VERSION 
      implicit integer*2 (I-N)
      COMMON IBUF(2050),NWD,IWD,IYR,IMO,IDY,IHR,IMIN,ISEC,
     A       MSEC, IRNGA, IRNGB, IRATE, IPROBE, 
     A       IAOVLD, IBOVLD, IX, IY, IA, IEDGE, JEDGE, NGAP,ITMWRD(2),
     A       I2DDP, IERR, ISPACE, 
C    $       KX(100), KY(100),
     B       DECL, ISLOW, NREC, NFILE, LU,
     B       VALUE(64), PVALUE(64), IPRAM(5),AVALUE(64),
     $       JTMWRD(684)
      LOGICAL TFLG,DFLG 
      DIMENSION MESSG(24), IPE(2), IEOF(2), IEOT(2) 
      DIMENSION IASP(150), IONED(150) 
C..   CHANGED 2/5/82 BECAUSE INPUT BUFFER ENLARGED
C..   CHANGED 820512 FOR NEW HOOKUPS
C     EQUIVALENCE (IASP,IBUF(1001)), (IONED,IBUF(1151)) 
      EQUIVALENCE (IASP,IBUF(1101)), (IONED,IBUF(1251)) 
      EQUIVALENCE (IBUF(2),IBUF2), (MESSG(4),MESS4), (MESSG(5),MESS5),
     1            (MESSG(14),MESS14), (IPE(2),IPE2), (IEOF(2),IEOF2), 
     2            (IEOT(2),IEOT2) 
      equivalence (DATE,VALUE(1)), (TIME,VALUE(2))
c     DATA DFLG,TFLG/.TRUE.,.FALSE./
c     DATA MESSG /2H *,2HAM,2HS*,2H  ,2H  ,2H R,2HEA,2HDI,2HNG,2H R,
c    1            2HEC,2HOR,2HD ,2H  ,2H  ,2H  ,2H C,2HON,2HTI,2HNU,
c    2            2HE?,2H (,2HY/,2HN)/
c     DATA IPE/2H P,2HE /, IEOF/2H E,2HOF/, IEOT/2H E,2HOT/ 
      DATA IFLSIZ/2000/ 
      DATA MTP/0/ 
      data irw/1/
      data isize/2050/
C 
C 
C..........ISTAT=1 - NORMAL RETURN
C..........        2 - END OF FILE (DATA CONTINUES) 
C..........        3 - END OF TAPE (DATA CONTINUES) 
C..........        4 - OPERATOR STOP
C 
C 
      IF(IFRST.NE.0) GO TO 500
11    write(0,'(" tape drive (0/1) and number of first file")$')
      read(5,*) mtp,ifile
      if(mtp.lt.0 .or. mtp.gt.1) goto 11
      m=ifile
      TFLG=.TRUE. 
      DFLG=.NOT.TFLG
      MINI=0
 33   IFRST=1 
      NREC=0
500   CONTINUE
   90 ISTAT=0 
100   IF(TFLG)CALL TAPE (irw,MTP,IBUF,isize,M,NWD)
c     IF(DFLG)CALL DISC(IPRAM(2),JDUM,IBUF,2050,M,NWD,MINI) 
C100  CALL TAPE(M)
      NREC=NREC + 1 
c     write(6,'(" record, words read, M=",3i9)') nrec,nwd,m
c     CALL CNUMD (NREC,MESS14)
      GO TO (150,110,120,130) M 
c 110 MESS4=IPE 
c     MESS5=IPE2
c     CALL REIO (2,LU,MESSG,16) 
110   write(6,'(" parity error reading tape in input (KAMSM)")')
c     CALL MESSS (4HUP,8,4) 
      knterr=knterr+1
      if(knterr.gt.100) stop 5
      GO TO 100 
c 120 MESS4=IEOF
120   continue
c     MESS5=IEOF2 
      ISTAT=2 
      GO TO 140 
  130 IF(DFLG)GOTO 100
c     MESS4=IEOT
c     MESS5=IEOT2 
C     CALL EXEC(3,500B+MTP) 
      ISTAT=3 
140   IPRAM(2)=IPRAM(2)-1 
      IF(IPRAM(2).GT.0) THEN
          WRITE(6,4837) DATE,TIME 
          GOTO 100
          ENDIF 
4837  FORMAT(" END FILE ON INPUT TAPE, DATE-TIME=",2I7,", CONTINUING")
4838  FORMAT(" END FILE ON INPUT TAPE, DATE-TIME=",2I7) 
4839  FORMAT(" ENTER TAPE LU AND # FILES, OR -1,0 TO STOP:_")
4841  WRITE(6,4838) DATE,TIME 
4840  WRITE(6,4839) 
      READ(5,*) MTP,IPRAM(2)
      IF(MTP.LT.0) GOTO 585 
      IF(MTP.LT.0 .OR. MTP.GT.1) then
         goto 4840
      else
         goto 100
      endif
585   ISTAT=4 
      RETURN
150   continue
  170 ISLOW=IAND (IBUF2,8)
520   CONTINUE
      IF (ISLOW .EQ. 0) RETURN
C 
C..........GET THE SLOW PMS DATA. 
      CALL UNPAK
C.....FOR YEAR PAST 1980, ADD 8 TO YEAR 
      IF(IYR.LT.77) IYR=IYR+80
C 
C........ SUBTRACT REFERENCE COUNTS FROM ANALOG CHANNEL COUNTS
      DO 630 I=1,13 
C..       BUT SKIP THE ZERO-CENTERED CHANNELS 
      IF(I.EQ.2) GO TO 630
      IREF=IBUF(322+552+I)
      DO 635 J=1,10 
      IDX=322+16+2*I+31*(J-1) 
      IBUF(IDX)=IBUF(IDX)-IREF
C..      SKIP THE ROC 
      IF(I.EQ.6) GO TO 635
      IBUF(IDX+1)=IBUF(IDX+1)-IREF  
635   CONTINUE
630   CONTINUE
      IREF=IBUF(322+552+15) 
      DO 637 J=1,50 
      IDX=322+329+4*(J-1) 
      IBUF(IDX)=IBUF(IDX)-IREF
      IDX=IDX+1       
 637  IBUF(IDX)=IBUF(IDX)-IREF
C 
      RETURN
      END 
      subroutine tape(irw,mtp,ibuf,isize,mretrn,nread)
      integer*2 ibuf
c....... read one tape record (irw=1) or write (irw=2)
c....... mtp=0 or 1 (otherwise, error, Masscomp)
c....... ibuf = read buffer
c....... isize = size of buffer in I*2 words
c....... mretrn = return code: (1,good; 2, error; 3 eof; 4 eot)
c..          (first entry: number of first file)
c....... nread = number of I*2 words returned
      integer*2 irw,mtp,isize,mretrn,nread
      character*13 fname
      logical first
      data lunit/9/,modx/1/,jflag/0/
      data idiag/1/
      data fname/'/dev/r1600mt0'/
      data nrec/0/
      data first/.true./
      data nfile/0/
      if(irw.ne.1) then
         write(6,'(" write function not yet available, TAPE")')
         mretrn=4
         return
         endif
      if(first .or. (mtp.ne.mtpold)) then
         first=.false.
         if(mtp.eq.0) then
            fname=fname(1:12)//'0'
          elseif(mtp.eq.1) then
            fname=fname(1:12)//'1'
         else
            write(6,'(" tape number",i5," is not allowed")')
            return
         endif
         call copen(lunit,nunit,fname,modx,ierr,jflag)
         mtpold=mtp
         if(mretrn.gt.1) then
            nskip=mretrn-1
            do 310 i=1,nskip
            call fsftap(nunit,ios,ierr)
            write(6,'(" nunit,ios,ierr at fsf=",3i9)') nunit,ios,ierr
310         continue
         endif
c        write(6,'(" lunit,nunit,fname,modx,ierr,jflag=",
c    $   i3,I5,a10,i2,i3,i2)') lunit,nunit,fname,modx,ierr,jflag
      endif
      nbuf=2*isize
1     call bnread(nunit,ibuf,nbuf,nwdss,ierr,idiag)
      nrec=nrec+1
c     write(6,'(" nread,nrec,ierr,nbuf=",4i10)') nwdss,nrec,ierr,nbuf
      nread=(nwdss+1)/2
c....... look for DEOF indicating end of tape
      mretrn=1
      if(nread.le.0 .and. nrec.eq.0) mretrn=4
      if(nread.le.0 .and. mretrn.eq.1) mretrn=3
      if(nrec.eq.1) nfile=nfile+1
      if(nread.eq.0) nrec=0   
      if(mretrn.eq.4) then
         call cclose(nunit,istat,ierr)
      endif
      return
      end
