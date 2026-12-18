********************************************************************************************************;
**  Program Name: /home/jhull/nangrong/prog_sas/p03_gom/p03_00_a.sas
**  Programmer: james r. hull
**  Start Date: 2011 February 21
**  Purpose:
**   1.) Create a dataset that is properly formatted for GoM modeling
**
**  Input Data:
**   '/home/jhull/nangrong/data_sas/2000/current/hh00.xpt'
**   '/home/jhull/nangrong/data_sas/2000/current/indiv00.xpt'
**   '/home/jhull/nangrong/data_sas/2000/current/comm00.xpt'
**   '/home/jhull/nangrong/data_sas/2000/current/plots00.xpt'
**  Output Data:
**   '/home/jhull/nangrong/data_sas/p03_gom/current/p03_00_a.xpt'
**
**  Notes:
**   1.) This file creates all of the variables with prefix "a"
********************************************************************************************************;

*******************************************
**  Options and General Macro Variables  **
*******************************************;

options nocenter linesize=80 pagesize=60;

%let y=00; 

/* sample-data setup: the original reads .xpt transport files from the author's machine;
   here the same librefs point at the current folder and small stand-in tables are built below */
libname in&y.01 ".";
libname in&y.02 ".";
libname in&y.06 ".";


data in&y.01.indiv00;
     length hhid00 $4 cep00 $2 x17 x18 $4;
     input hhid00 $ cep00 $ x1 x3 x4 x13 x17 $ x18 $ x20 code2;
     datalines;
0001 01 1 40 1 1 ..   ..   6  0
0001 02 1 38 2 2 ..   ..   4  0
0001 03 1 10 1 3 1_01 1_02 0  0
0001 04 1 7  2 3 1_01 1_02 0  0
0002 01 1 55 2 1 ..   ..   95 0
0002 02 1 30 1 3 ..   1_01 8  0
0002 03 1 6  1 4 ..   1_01 0  0
0003 01 1 62 1 1 ..   ..   97 0
0003 02 2 12 2 3 1_01 ..   3  0
0004 01 1 29 2 1 ..   ..   12 0
0004 02 1 3  1 3 ..   1_01 0  0
;
run;


********************************************************************************************************;
** a03: child with parent absent in hh **;

%let f=a03;  ** update with each new variable **;

** Determine the location of parents listed on HH roster **;

data w&f.01a (keep=hhid00 cep00 hhidccep x17 fcep hhidfcep) 
     w&f.01b (keep=hhid00 cep00 hhidccep x18 mcep hhidmcep);
     set in&y.01.indiv00 (keep=hhid00 cep00 x17 x18 code2);
     
     hhidccep=hhid00||cep00;
    
     if substr(x17,1,1)="1" then fcep=substr(x17,3,2);
        else fcep=".";
     if substr(x18,1,1)="1" then mcep=substr(x18,3,2);
        else mcep=".";
     if fcep ^in (".") then hhidfcep=hhid00||fcep;
        else hhidfcep=".";
     if mcep ^in (".") then hhidmcep=hhid00||mcep;
        else hhidmcep=".";
     if code2 ne 1 and hhidfcep ^in (".") then output w&f.01a;   ** remove code 2 double entries **;
     if code2 ne 1 and hhidmcep ^in (".") then output w&f.01b;   ** remove code 2 double entries **;
run;

data w&f.02 (drop=hhid00 cep00 x1);
     set in&y.01.indiv00 (keep=hhid00 cep00 x1);
     hhidfcep= hhid00||cep00;
     hhidmcep= hhid00||cep00;
     x1f=x1;
     x1m=x1;
run;

proc sort data=w&f.01a out=w&f.03a;
     by hhidfcep;
run;

proc sort data=w&f.01b out=w&f.03b;
     by hhidmcep;
run;

proc sort data=w&f.02 out=w&f.04a (drop=hhidmcep x1m);
     by hhidfcep;
run;

proc sort data=w&f.02 out=W&f.04b (drop=hhidfcep x1f);
     by hhidmcep;
run;

data w&f.05a;
     merge w&f.03a (in=a)
           w&f.04a (in=b);
     by hhidfcep;
     if a=1 and b=1 then output;
run;

data w&f.05b;
     merge w&f.03b (in=a)
           w&f.04b (in=b);
     by hhidmcep;
     if a=1 and b=1 then output;
run;

proc sort data=w&f.05a out=w&f.06a;
     by hhidccep;
run;

proc sort data=w&f.05b out=w&f.06b;
     by hhidccep;
run;

data w&f.07 (keep=hhid00 cep00 x1f x1m);
     merge w&f.06a (in=a)
           w&f.06b (in=b);
    by hhidccep;
    if a=1 or b=1 then output;
run;

data w&f.08;
     merge w&f.07 (in=a)
           in&y.01.indiv00 (in=b keep=hhid00 cep00 x1 x3 x17 x18);
     by hhid00 cep00;
     if b=1 then output;
run;

data w&f.09 (keep=hhid00 cep00 n&f.age n&f);
     set w&f.08;
     if x3 in (1:97) then n&f.age=x3;
        else n&f.age=.;
     if substr(x17,1,1) in ("1") and x1f in (1) then n&f.floc=1;
        else n&f.floc=0;
     if substr(x18,1,1) in ("1") and x1m in (1) then n&f.mloc=1;
        else n&f.mloc=0;
     if x1 in (1) then n&f.cloc=1;
        else n&f.cloc=0;
     n&f.ploc=n&f.floc+n&f.mloc;
     if n&f.cloc=1 and n&f.ploc=2 then n&f.npar=2;
        else if n&f.cloc=1 and n&f.ploc=1 then n&f.npar=1;
        else n&f.npar=0;
     if n&f.age<13 and x1 in (1) then do;                                 **"child" is under age 12**;
                                        if n&f.npar=2 then n&f=2;
                                           else if n&f.npar=1 then n&f=1;
                                           else n&f=0;
                                      end;
run;

proc sort data=w&f.09 out=w&f.10;
     by hhid00;
run;

data w&f.11;
     set w&f.10;
     retain hhn&f;
     by hhid00;
     if first.hhid00 then do;
                            hhn&f=0;
                          end;
     if n&f=0 then hhn&f=hhn&f+2;
        else if n&f=1 then hhn&f=hhn&f+1;
     if last.hhid00 then output;
run;

data w&f.final (keep=hhid00 n&f c&f);
     set w&f.11;
     n&f=hhn&f;

     if n&f>1 then c&f=1;
        else c&f=0;

     label n&f="num: missing parents by child (may exceed 2)"
           c&f="cat: child with parent absent in hh";

run;

** Coding for Categorical Variable: 0=no children missing parents in hh
                                    1=at least 1 child missing parent in hh **;

