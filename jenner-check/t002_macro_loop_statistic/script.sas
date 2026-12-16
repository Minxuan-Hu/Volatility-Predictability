libname saslib '.';
%let ym=year(date)*100+month(date);
data saslib.Factors_monthly;
set saslib.Factors_monthly_new;
mkt=mktrf+rf; ym=&ym; keep ym mktrf rf mkt; run;
option mprint;
%macro loop_statistic(vol_start,vol_end,fear);
proc sql; create table market as select 0 as flag, 12*mean(log(1+mkt)) as return_ann,
sqrt(12)*std(log(1+mkt)) as std_ann, (calculated std_ann**2) as var_ann,
sqrt(12)*mean(log(1+mkt-rf))/std(log(1+mkt-rf)) as sharp_ratio,((calculated return_ann)-
0.5*&fear*(calculated var_ann)) as utility from saslib.Factors_monthly as a,
saslib.Rv_vxo_pre as b where a.ym=b.ym;
quit;
%do i=&vol_start %to &vol_end;
proc sql; create table combine as select a.*,b.forecast, &i/100/b.forecast as wet,log(((calculated
wet)*mkt+(1-calculated wet)*rf)+1) as rp,log(((calculated wet)*mkt-(calculated
wet)*rf)+1) as rp_rf from saslib.Factors_monthly as a, saslib.Rv_vxo_pre as b where
a.ym=b.ym;
quit;
proc sql; create table loop as select &i as flag,12*mean(rp) as return_ann, sqrt(12)*std(rp) as
std_ann, (calculated std_ann**2) as var_ann, sqrt(12)*mean(rp_rf)/std(rp_rf) as
sharp_ratio,((calculated return_ann)-0.5*&fear*(calculated var_ann)) as utility from
combine;
quit;
proc append base=market data=loop; run;
%end;
%mend loop_statistic;
%loop_statistic(4,16,4);
proc univariate data=combine;
var wet;
histogram; run;
proc sgplot data=market;
where flag>0;
series x=flag y=std_ann;
series x=flag y=sharp_ratio;
series x=flag y=utility; run;
