      subroutine unpak
c....... note:  actual processing run was with an HP assembler
c..             language equivalent of this routine
      implicit integer*2 (I-N)
      COMMON IBUF(2050),NWD,IWD,IYR,IMO,IDY,IHR,IMIN,ISEC,
     A       MSEC, IRNGA, IRNGB, IRATE, IPROBE, 
     A       IAOVLD,IBOVLD,IX,IY,IA,IEDGE,JEDGE,NGAP, 
     $       ITMWRD(2), 
     A       I2DDP, IERR, ISPACE, 
c    $       KX(100),KY(100), 
     B       DECL, ISLOW, NREC, NFILE, LU,
     B       VALUE(64), PVALUE(64), IPRAM(5)
      call bcd2(ibuf(1),imin,isec)
      call bcd2(ibuf(3),iyr,imo)
      call bcd2(ibuf(19),idy,ihr)
      call bcd(ibuf(2),iw)
      irnga=mod(iw,1000)/100
      irngb=mod(iw,100)/10
c     write(6,'(" ibuf(2),iw,irnga,irngb=",4i9)') ibuf(2),iw,
c    $   irnga,irngb
c     write(6,'(" date/time=",6i4)')
c    $   iyr,imo,idy,ihr,imin,isec
      irate=4
      do 10 i=1,10
      i1=3+32*(i-1)
      do 15 j=1,15
      indx=j+15*(i-1)
      call bcd(ibuf(i1+j),ibuf(1100+indx))
      call bcd(ibuf(i1+j+16),ibuf(1250+indx))
15    continue
c     j1=15*(i-1)+1+1100
c     j2=15*i+1100
c     write(6,'(" PMS",15i5)') (ibuf(j),j=j1,j2)
c     j1=15*(i-1)+1+1250
c     j2=15*i+1250
c     write(6,'(" PMS",15i5)') (ibuf(j),j=j1,j2)
10    continue
      return
      end
      subroutine bcd2(ix,ia,ib)
      integer*2 ix,ia,ib
      ib=iand(ix,z'f')+10*(iand(ix,z'f0')/z'10')
      ia=iand(ix,z'f00')/z'100'+10*(iand(ix,z'7000')/z'1000')
     $  +(iand(ix,z'8000')/z'8000')*80
      return
      end
      subroutine bcd(ix,ia)
      integer*2 ix,ia
      ia=iand(ix,z'f')+10*(iand(ix,z'f0')/z'10')
     $  +100*(iand(ix,z'f00')/z'100')+1000*(iand(ix,z'7000')/z'1000')
     $  +(iand(ix,z'8000')/z'8000')*8000
c    $  +ix/z'8000'*8000
      return
      end
      
