/* cap input rows for the captured run */
options obs=100;
/* mock inputs: monthly factors and the monthly volatility forecast the macro reads from saslib */
libname saslib '.';
data saslib.Factors_monthly_new;
  do y=2000 to 2001;
    do m=1 to 12;
      date=mdy(m,28,y);
      mktrf=0.03*sin(y*2+m*1.3);
      rf=0.003;
      output;
    end;
  end;
  format date date9.;
  keep date mktrf rf;
run;
data saslib.Rv_vxo_pre;
  do y=2000 to 2001;
    do m=1 to 12;
      ym=y*100+m;
      forecast=0.2+0.05*sin(y+m*0.9);
      output;
    end;
  end;
  keep ym forecast;
run;
