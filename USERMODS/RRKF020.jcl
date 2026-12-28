//RRKF020 JOB 01,RRKF020,CLASS=A,MSGCLASS=X,TYPRUN=HOLD,
//        REGION=4096K
//*
//*********************************************************************
//*
//* Desc: Install usermod RRKF020.
//*       Modify ICHSFR00 to fix and ABEND0C4 trying to move
//*       the APPL name into the ACEE if the RACINIT PLIST is
//*       shorter than 52 bytes.
//*
//*********************************************************************
//*
//RRKF020R EXEC SMPREC
//SMPPTFIN DD  *
++PTF (RRKF020).
++VER (Z038) FMID(TRKF211)
  /*
     PROBLEM DESCRIPTION:
     ABEND0C4 creating an ACEE if the RACINIT parameter list
              less than 52 bytes.
              This occurs after rejection of a job due to an
              unknown UserId or wrong password.
              The next job initiated by te same initiator will
              suffer the abend and an SDUMP is produced.

     TEMPORARY FIX:
     Update the SAF router ICHSFR00 by testing the length
     of the RACINIT parameter list. If the length is less
     than 52 bytes, leave ACEEAPLN to blank.

     SPECIAL CONDITIONS:
       ACTION:
       An IPL with CLPA is needed to make the fix effective.

     The following modules and/or macros are affected by this PTF:
     MODULES:
       ICHSFR00
  */.
++SRCUPD(ICHSFR00) DISTLIB(ASRCLIB).
./ CHANGE NAME=ICHSFR00
*    2026/12/28 @020    Do not move APPL name into ACEE if the     @020 00009310
*                       RACINIT Parmlist is less than 52 to        @020 00009320
*                       prevent an ABEND0C4 trying to move the APPL@020 00009330
*                                                                  @020 00009340
         CLI   0(R8),X'34'         Check length of RACINIT plist   @020 00061510
         BL    RACINAPL            LT 52, do not move appl name    @020 00061520
         BZ    RACINAPL            No: leave blank                 @020 00061700
RACINAPL MVC   ACEELEN,=AL3(ACEEL) LENGTH                          @020 00061900
/*
//SMPCNTL  DD  *
  REJECT SELECT(RRKF020).
  RESETRC.
  RECEIVE SELECT(RRKF020).
/*
//RRKF020A EXEC SMPAPP
//SYSLIB   DD  DISP=SHR,DSN=SYS1.SMPMTS,DCB=BLKSIZE=32720
//         DD  DISP=SHR,DSN=SYS1.SMPSTS
//         DD  DISP=SHR,DSN=SYS1.MACLIB
//         DD  DISP=SHR,DSN=SYS1.AMODGEN
//         DD  DISP=SHR,DSN=RAKF.MACLIB
//SRCLIB    DD  DSN=RAKF.SRCLIB,DISP=SHR
//ASRCLIB   DD  DSN=RAKF.ASRCLIB,DISP=SHR
//SMPCNTL  DD  *
  APPLY SELECT(RRKF020) DIS(WRITE).
/*
//
