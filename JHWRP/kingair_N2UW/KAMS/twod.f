      subroutine twod
c....... note:  actual run on HP was in HP assembler language.
c..      This fortran version is equivalent to it.
      implicit integer*2 (I-N)
      integer*2 iand
      integer*2 ior,xor
      COMMON IBUF(2050),NWD,IWD,IYR,IMO,IDY,IHR,IMIN,ISEC,
     A       MSEC, IRNGA, IRNGB, IRATE, IPROBE, 
     A       IAOVLD, IBOVLD, IX, IY, IA, IEDGE, JEDGE, NGAP,ITMWRD(2),
     A       I2DDP, IERR, ISPACE, 
C    $       KX(100), KY(100),
     B       DECL, ISLOW, NREC, NFILE, LU,
     B       VALUE(64), PVALUE(64), IPRAM(5),AVALUE(64),
     $       JTMWRD(684)
      dimension mask(16)
      data mask/z'8000',z'4000',z'2000',z'1000',z'800',z'400',z'200',
     $   z'100',z'80',z'40',z'20',z'10',z'8',z'4',z'2',z'1'/
      if(ierr.ne.-1) then
         iy=0
         ix=0
         ia=0
         istart=0
         ngap=0
         iedge=0
         jedge=0
         i2ddp=0
      endif
      if(ierr.lt.0 .or. iwd.le.1) then
         iprobe=0
         iaovld=0
         ibovld=0
         call bcd2(ibuf(1),imin,isec)
         call bcd2(ibuf(2),msec,ifgs)
         msec=msec*10+ifgs/10.
c        write(6,'(" msec=",i11,3i7)') msec,imin,isec,ifgs
         iprobe=iand(ibuf(2),1)
         iaovld=iand(ibuf(2),2)/2
         ibovld=iand(ibuf(2),4)/4
         lstwd=-1*nwd
         iwd=1
      endif
1     iwd=iwd+2
      if(iwd+lstwd) 2,90,90
2     i1=ibuf(iwd)
      i2=ibuf(iwd+1)
c     write(6,'(" i1,i2=",16r2i8,"z")') i1,i2
      if(i1.ge.0) iedge=iedge+1
      if(iand(i2,1).eq.0) jedge=jedge+1
c....... if blank line, look for timer word
      if(i1.eq.-1 .and. i2.eq.-1) then
         iwdsav=iwd
3        iwd=iwd+2
         i1=ibuf(iwd)
         i2=ibuf(iwd+1)
         if(iwd+lstwd.ge.0) goto 90
         if(i1.eq.-1 .and. i2.eq.-1) goto 3
c........... first non-zero line, store as timer word
         itmwrd(1)=ibuf(iwd)
         itmwrd(2)=ibuf(iwd+1)
c     write(6,'(" iwd,try tmwd=",i7,16r2i8,"z")') iwd,itmwrd
         if(iprobe.eq.1) then
c........... next word should be all-on (ie,all zeroes)
            iwd=iwd+2
            if(iwd+lstwd.ge.0) goto 90
            if(ibuf(iwd).eq.0 .and. ibuf(iwd+1).eq.0)  goto 100
c........... false timer word. back up, continue
c     write(6,'(" rej time word. next=",16r2i8,"z")') ibuf(iwd),
c    $   ibuf(iwd+1)
            iwd=iwdsav
            ngap=ngap+1
         else
            i2ddp=iand(z'ff00',ibuf(iwd))/z'100'
            i2ddp=xor(i2ddp,z'ff')
            i2ddp=iand(i2ddp,z'ff')
            itmwrd(1)=iand(itmwrd(1),z'ff')
            iwd=iwd+2
            if(iwd+lstwd.ge.0) goto 90
            if(ibuf(iwd+1).eq.0 .and. iand(ibuf(iwd),z'ff').eq.0)
     $            goto 100
c     write(6,'(" rej time word. next=",16r2i8,"z")') ibuf(iwd),
c    $   ibuf(iwd+1)
            iwd=iwdsav
            ngap=ngap+1
         endif
      endif
c....... process line as part of image
      istop=-1
      do 10 i=1,16
      if(iand(mask(i),i1).eq.0) then
         ia=ia+1
         if(istop.eq.-1) istart=i
         istop=i
      endif
10    continue
      do 15 i=1,16
      if(iand(mask(i),i1).eq.0) then
         ia=ia+1
         if(istop.eq.-1) istart=i+16
         istop=i+16
      endif
15    continue
      iyt=istop-istart+1
      if(iy.lt.iyt) iy=iyt
      ix=ix+1
c     write(6,'(" ix,iy,istop,istart=",4i6)') ix,iy,istop,istart
      goto 1
c
c........ end-of-record processing
90    continue
      ierr=-1
c     write(6,'(" eor processing, ierr,iwd=-1")')
      return
c
c....... end-of-image processing
100   continue
c     write(6,'(" end of image, ierr=0")')
      ierr=0
      return
      end

