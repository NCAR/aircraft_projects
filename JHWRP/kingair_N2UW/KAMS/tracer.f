      SUBROUTINE TRACER(MFLAG,VEWI,VNSI,HWDIRI,HWMAGI,TASM,WI,PMB,ATRF,
     $   ZTRACE)
c....... calculate trajectory through wave cloud, after initialization.
c....... input:
c..         MFLAG  - initialize tracking if .NE.0
c..                  (should be set for event 5 from front or back)
c..         VEWI, VNSI - east-west and north-south components of AC 
c..                      ground track (m/s)
c..         HWDIRI, HWMAGI - direction (deg. true) and magnitude (m/s)
c..                      of horizontal wind vector
c..         TASM   - true airspeed (m/s)
c..         WI     - vertical wind (m/s)
c..         PMB    - static pressure (mb)
c..         ATRF   - temperature (C)
c....... output:
c..         ZTRACE - error in altitude vs trajectory (ft)
c
      data CRADEG/0.0174533/,PI/3.1415926/,PLAST/0./,TLAST/0./
c....... gas constant, dry air
c     DATA RDRY/287.056/
c....... acceleration of gravity (standard)
c     DATA GRAVT/9.80665/
c
c
      TRF=ATRF+273.15
      if(pmb.lt.1.) pmb=1.
      if(PLAST.eq.0. .or. TASM.lt.40.) then
         PLAST=PMB
         TLAST=TRF
         ZTRACE=0.
      endif
C....... DELTAZ - true altitude change from integration of hypsometric equation
      RATIO = PLAST / PMB 
      IF(RATIO.LE.0.) RATIO=1.
      TBAR=(TRF+TLAST)/2. 
c     DELTAZ=RDRY*TBAR*ALOG(RATIO)/GRAVT
      DELTAZ=29.2716*TBAR*ALOG(RATIO)
      PLAST=PMB 
      TLAST=TRF 
c....... reset error indicators if MFLAG=0
      IF(MFLAG.ne.0)  ZTRACE=0. 
C 
C....... target altitude for orographic cloud study - parcel tracer 
C....... integrate difference between hypso-eq and wind angle 
C        Result is difference between desired and true altitudes. 
C        Positive result indicates airplane is too high.
      ANGTR=ATAN2(VEWI,VNSI)
      TALPH=HWDIRI*CRADEG 
      COSTA=COS((TALPH+PI-ANGTR)) 
      IF(ABS(COSTA).LT.0.1) COSTA=SIGN(0.1,COSTA) 
      HWP=HWMAGI*COSTA 
      IF(ABS(HWP).LT.1.) HWP=SIGN(1.,HWP) 
      ZTRACE=ZTRACE+(DELTAZ-TASM*WI/HWP)/0.3048 
      RETURN
      END
