/* Wholesale customer analytics - SAS workflow.
   Set the root directory to the absolute path of your local repository.
   Create the data/ and outputs/ directories before running.
*/
%let project_root=.;

/* The raw data in Wholesale customers data.csv is from

   Cardoso,Margarida. (2014). Wholesale customers. UCI Machine Learning Repository. 
   https://doi.org/10.24432/C5030X

   Markelle Kelly, Rachel Longjohn, Kolby Nottingham, The UCI Machine Learning Repository, 
   https://archive.ics.uci.edu 
*/


proc import datafile="&project_root./data/Wholesale customers data.csv"
	out=work.wholesale
	dbms=CSV
	replace;
run;
data wholesale;
	set wholesale;
	if channel=1 then channelname='Horeca';
	if channel=2 then channelname='Retail';
	if region=1 then regionname='Lisbon';
	if region=2 then regionname='Oporto';
	if region=3 then regionname='Other';
	fresh = fresh/100;
	milk = milk/100;
	grocery =grocery/100;
	frozen=frozen/100;
	detergents_paper=detergents_paper/100;
	delicassen=delicassen/100;
run;



title "Wholesale Customers - Dataset Structure";

proc contents data=work.wholesale;
run;

title "First 10 Customer Observations";

proc print data=work.wholesale(obs=10);
run;

title "Distribution of Customers";

proc freq data=work.wholesale;
    tables channelname regionname / missing;
run;

title "Checking Numerical Variables";

proc means data=work.wholesale n nmiss min max;
    var fresh milk grocery frozen
        detergents_paper delicassen;
run;

title;


options nodate nonumber leftmargin=1in rightmargin=1in;

ods escapechar="~";

ods graphics on / width=3in height=2.5in;

options orientation=landscape;

ods rtf file="&project_root./outputs/Question1_Output.rtf"
    nogtitle startpage=no;

ods noproctitle;

title1 "Question 1: Descriptive Analysis";
title2 "Descriptive Statistics by Distribution Channel";

proc means data=work.wholesale
    n mean median std min q1 q3 max skewness
    maxdec=2;
    class channelname;
    var fresh milk grocery frozen
        detergents_paper delicassen;
    ods output Summary=q1_summary;
run;

ods graphics on;

title "Fresh Spending by Distribution Channel";

proc sgplot data=work.wholesale;
    vbox fresh / category=channelname;
    yaxis label="Annual Fresh Spending (100s of units)";
    xaxis label="Distribution Channel";
run;

title;

title "Milk Spending by Distribution Channel";

proc sgplot data=work.wholesale;
    vbox milk / category=channelname;
run;

title "Grocery Spending by Distribution Channel";

proc sgplot data=work.wholesale;
    vbox grocery / category=channelname;
run;

title "Frozen Spending by Distribution Channel";

proc sgplot data=work.wholesale;
    vbox frozen / category=channelname;
run;

title "Detergents and Paper Spending by Distribution Channel";

proc sgplot data=work.wholesale;
    vbox detergents_paper / category=channelname;
run;

title "Delicatessen Spending by Distribution Channel";

proc sgplot data=work.wholesale;
    vbox delicassen / category=channelname;
run;

title;

ods rtf close;

options orientation=portrait;

ods graphics on / reset=all;


options orientation=portrait;

ods graphics on / width=6in height=4.5in;

ods rtf file="&project_root./outputs/Question2_Output.rtf"
    nogtitle startpage=no;

ods noproctitle;

title1 "Question 2: Distribution Channel Classification";
title2 "Initial Logistic Regression Model";

proc logistic data=work.wholesale;
    model channel(event='2') =
        fresh milk grocery frozen
        detergents_paper delicassen;
run;

title;

title1 "Question 2: Distribution Channel Classification";
title2 "Backward Elimination Model Selection";

proc logistic data=work.wholesale;
    model channel(event='2') =
        fresh milk grocery frozen
        detergents_paper delicassen
        / selection=backward slstay=0.05;
run;

title;

title1 "Question 2: Distribution Channel Classification";
title2 "Three-Predictor Logistic Regression Model";

proc logistic data=work.wholesale;
    model channel(event='2') =
        grocery frozen detergents_paper
        / lackfit;
run;

title;

ods graphics on;

title1 "Question 2: Distribution Channel Classification";
title2 "Three-Predictor Model Diagnostics";

proc logistic data=work.wholesale plots(only)=influence;
    model channel(event='2') =
        grocery frozen detergents_paper
        / lackfit;
run;

title;


data wholesale_log;
    set work.wholesale;
    log_grocery = log(grocery);
    log_frozen = log(frozen);
    log_detergents = log(detergents_paper);
run;

title1 "Question 2: Distribution Channel Classification";
title2 "Log-Transformed Logistic Regression Model";

proc logistic data=wholesale_log plots(only)=influence;
    model channel(event='2') =
        log_grocery log_frozen log_detergents
        / lackfit;
run;

title;


title1 "Question 2: Distribution Channel Classification";
title2 "Reduced Log-Transformed Logistic Regression Model";

proc logistic data=wholesale_log plots(only)=influence;
    model channel(event='2') =
        log_grocery log_detergents
        / lackfit;
run;

title;


title1 "Question 2: Distribution Channel Classification";
title2 "Identification of Unusual Observations";

proc logistic data=wholesale_log;
    model channel(event='2') =
        log_grocery log_detergents;
    output out=q2_diagnostics reschi=pearson;
run;

data q2_diagnostics;
    set q2_diagnostics;
    case_number = _n_;
run;

proc print data=q2_diagnostics;
    where abs(pearson) > 5;
    var case_number channel grocery
        detergents_paper pearson;
run;

title;


title1 "Question 2: Distribution Channel Classification";
title2 "Sensitivity Analysis";

proc logistic data=q2_diagnostics;
    where case_number ne 335;
    model channel(event='2') =
        log_grocery log_detergents
        / lackfit;
run;

title;

ods rtf close;

ods graphics on / reset=all;


ods graphics on / width=5in height=3.5in;

ods rtf file="&project_root./outputs/Question3_Output.rtf"
    nogtitle startpage=no;

ods noproctitle;


title1 "Question 3: Regional Classification";
title2 "Initial Multinomial Logistic Regression Model";

proc logistic data=work.wholesale;
    model region(ref='3') =
        fresh milk grocery frozen
        detergents_paper delicassen
        / link=glogit;
run;

title;

title1 "Question 3: Regional Classification";
title2 "Backward Elimination Model Selection";

proc logistic data=work.wholesale;
    model region(ref='3') =
        fresh milk grocery frozen
        detergents_paper delicassen
        / link=glogit selection=backward slstay=0.05;
run;

title;

title1 "Question 3: Regional Classification";
title2 "Log-Transformed Multinomial Logistic Regression";

data wholesale_region_log;
    set work.wholesale;
    log_fresh = log(fresh);
    log_milk = log(milk);
    log_grocery = log(grocery);
    log_frozen = log(frozen);
    log_detergents = log(detergents_paper);
    log_delicassen = log(delicassen);
run;

proc logistic data=wholesale_region_log;
    model region(ref='3') =
        log_fresh log_milk log_grocery log_frozen
        log_detergents log_delicassen
        / link=glogit;
run;

title;


title1 "Question 3: Regional Classification";
title2 "Backward Elimination of Log-Transformed Predictors";

proc logistic data=wholesale_region_log;
    model region(ref='3') =
        log_fresh log_milk log_grocery log_frozen
        log_detergents log_delicassen
        / link=glogit selection=backward slstay=0.05;
run;

title;


title1 "Question 3: Regional Classification";
title2 "Two-Predictor Model Classification";

proc logistic data=wholesale_region_log;
    model region(ref='3') =
        log_milk log_grocery
        / link=glogit;
    output out=q3_pred2 predprobs=i;
run;

proc freq data=q3_pred2;
    tables region*_into_ / norow nocol nopercent;
run;

title2 "Three-Predictor Model Classification";

proc logistic data=wholesale_region_log;
    model region(ref='3') =
        log_milk log_grocery log_frozen
        / link=glogit;
    output out=q3_pred3 predprobs=i;
run;

proc freq data=q3_pred3;
    tables region*_into_ / norow nocol nopercent;
run;

title;


title1 "Question 3: Regional Classification";
title2 "Predicted Probability Verification";

proc contents data=q3_pred2 varnum;
run;

proc print data=q3_pred2(obs=5);
run;

title;


title1 "Question 3: Regional Classification";
title2 "Model Diagnostics";

data q3_diagnostics;
    set q3_pred2;
    case_number = _n_;

    if region = 1 then actual_prob = IP_1;
    else if region = 2 then actual_prob = IP_2;
    else if region = 3 then actual_prob = IP_3;

    deviance = -2*log(actual_prob);
run;

proc means data=q3_diagnostics
    n mean std min median max;
    class regionname;
    var actual_prob deviance;
run;

proc sgplot data=q3_diagnostics;
    vbox actual_prob / category=regionname;
    xaxis label="Actual Region";
    yaxis label="Predicted Probability of Actual Region";
run;

proc sort data=q3_diagnostics;
    by descending deviance;
run;

proc print data=q3_diagnostics(obs=10);
    var case_number regionname milk grocery
        IP_1 IP_2 IP_3 actual_prob deviance;
run;

title;

options orientation=portrait;

ods rtf close;

ods graphics on / reset=all;

options orientation=portrait;

ods graphics on / width=5in height=4in;

ods rtf file="&project_root./outputs/Question4_Output.rtf"
    nogtitle startpage=no;

ods noproctitle;


title1 "Question 4: Modeling Fresh Spending";
title2 "Initial Multiple Linear Regression Model";

ods graphics on;

proc reg data=work.wholesale;
    model fresh = milk grocery frozen
        detergents_paper delicassen / vif;
run;
quit;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Correlation Analysis";

proc corr data=work.wholesale pearson;
    var fresh milk grocery frozen
        detergents_paper delicassen;
run;

title2 "Initial Model Residual Diagnostics";

proc reg data=work.wholesale plots(only)=diagnostics;
    model fresh = milk grocery frozen
        detergents_paper delicassen / vif;
    output out=q4_diagnostics
        p=predicted
        r=residual
        rstudent=studentized
        cookd=cooks_d
        h=leverage;
run;
quit;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Log-Transformed Multiple Regression Model";

proc reg data=wholesale_region_log plots(only)=diagnostics;
    model log_fresh = log_milk log_grocery
        log_frozen log_detergents log_delicassen / vif;
    output out=q4_log_diagnostics
        p=predicted
        r=residual
        rstudent=studentized
        cookd=cooks_d
        h=leverage;
run;
quit;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Backward Elimination of Log-Transformed Predictors";

proc reg data=wholesale_region_log;
    model log_fresh = log_milk log_grocery
        log_frozen log_detergents log_delicassen
        / selection=backward slstay=0.05
        vif adjrsq aic sbc;
run;
quit;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Reduced Log-Transformed Model Diagnostics";

proc reg data=wholesale_region_log plots(only)=diagnostics;
    model log_fresh = log_grocery log_frozen
        log_delicassen / vif;
    output out=q4_reduced_diagnostics
        p=predicted
        r=residual
        rstudent=studentized
        cookd=cooks_d
        h=leverage;
run;
quit;

data q4_reduced_diagnostics;
    set q4_reduced_diagnostics;
    case_number = _n_;
run;

proc sort data=q4_reduced_diagnostics;
    by descending cooks_d;
run;

proc print data=q4_reduced_diagnostics(obs=10);
    var case_number fresh grocery frozen
        delicassen predicted residual
        studentized cooks_d leverage;
run;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Gamma Regression with Log Link";

proc genmod data=wholesale_region_log;
    model fresh = log_milk log_grocery
        log_frozen log_detergents log_delicassen
        / dist=gamma link=log type3;
    output out=q4_gamma_diagnostics
        pred=predicted
        reschi=pearson
        resdev=deviance;
run;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Reduced Gamma Regression Model";

proc genmod data=wholesale_region_log;
    model fresh = log_grocery log_frozen
        log_detergents log_delicassen
        / dist=gamma link=log type3;
    output out=q4_gamma_reduced
        pred=predicted
        reschi=pearson
        resdev=deviance;
run;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Reduced Gamma Model Residual Diagnostics";

proc sgplot data=q4_gamma_reduced;
    scatter x=predicted y=pearson;
    refline 0 / axis=y;
    xaxis label="Predicted Fresh Spending";
    yaxis label="Pearson Residual";
run;

proc sgplot data=q4_gamma_reduced;
    scatter x=predicted y=deviance;
    refline 0 / axis=y;
    xaxis label="Predicted Fresh Spending";
    yaxis label="Deviance Residual";
run;

data q4_gamma_reduced;
    set q4_gamma_reduced;
    case_number = _n_;
    abs_deviance = abs(deviance);
run;

proc sort data=q4_gamma_reduced;
    by descending abs_deviance;
run;

proc print data=q4_gamma_reduced(obs=10);
    var case_number fresh grocery frozen
        detergents_paper delicassen
        predicted pearson deviance;
run;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Gamma Model Sensitivity Analysis";

proc genmod data=q4_gamma_reduced;
    where case_number ne 339;
    model fresh = log_grocery log_frozen
        log_detergents log_delicassen
        / dist=gamma link=log type3;
run;

title;


title1 "Question 4: Modeling Fresh Spending";
title2 "Final Model Prediction Error Comparison";

data q4_original_errors;
    set q4_diagnostics;
    squared_error = (fresh - predicted)**2;
    absolute_error = abs(fresh - predicted);
run;

data q4_smearing;
    set q4_reduced_diagnostics;
    exp_residual = exp(residual);
run;

proc means data=q4_smearing noprint;
    var exp_residual;
    output out=q4_smear_factor mean=smearing;
run;

data q4_log_errors;
    if _n_ = 1 then set q4_smear_factor;
    set q4_reduced_diagnostics;
    predicted_fresh = exp(predicted)*smearing;
    squared_error = (fresh - predicted_fresh)**2;
    absolute_error = abs(fresh - predicted_fresh);
run;

data q4_gamma_errors;
    set q4_gamma_reduced;
    squared_error = (fresh - predicted)**2;
    absolute_error = abs(fresh - predicted);
run;

proc sql;
    select "Original Regression" as Model length=35,
        sqrt(mean(squared_error)) as RMSE format=10.4,
        mean(absolute_error) as MAE format=10.4
    from q4_original_errors

    union all

    select "Reduced Log Regression",
        sqrt(mean(squared_error)),
        mean(absolute_error)
    from q4_log_errors

    union all

    select "Reduced Gamma Regression",
        sqrt(mean(squared_error)),
        mean(absolute_error)
    from q4_gamma_errors;
quit;

title;

ods rtf close;

ods graphics on / reset=all;


options orientation=portrait;

ods graphics on / width=5in height=4in;

ods rtf file="&project_root./outputs/Question5_Output.rtf"
    nogtitle startpage=no;

ods noproctitle;

title1 "Question 5: Cluster Analysis";
title2 "Standardization of Log-Transformed Spending Variables";

proc standard data=wholesale_region_log
    mean=0 std=1 out=wholesale_cluster;
    var log_fresh log_milk log_grocery
        log_frozen log_detergents log_delicassen;
run;

proc means data=wholesale_cluster
    n mean std min max;
    var log_fresh log_milk log_grocery
        log_frozen log_detergents log_delicassen;
run;

title;

title1 "Question 5: Cluster Analysis";
title2 "Hierarchical Clustering Using Ward's Method";

ods graphics on;

proc cluster data=wholesale_cluster
    method=ward
    ccc pseudo
    outtree=q5_tree
    plots=all;
    var log_fresh log_milk log_grocery
        log_frozen log_detergents log_delicassen;
run;

title;


title1 "Question 5: Cluster Analysis";
title2 "Two-Cluster Solution";

proc tree data=q5_tree nclusters=2
    out=q5_ward2 noprint;
run;

proc freq data=q5_ward2;
    tables cluster;
run;

title2 "Three-Cluster Solution";

proc tree data=q5_tree nclusters=3
    out=q5_ward3 noprint;
run;

proc freq data=q5_ward3;
    tables cluster;
run;

title2 "Four-Cluster Solution";

proc tree data=q5_tree nclusters=4
    out=q5_ward4 noprint;
run;

proc freq data=q5_ward4;
    tables cluster;
run;

title;


title1 "Question 5: Cluster Analysis";
title2 "K-Means Clustering with Two Clusters";

proc fastclus data=wholesale_cluster
    maxclusters=2 maxiter=100
    out=q5_kmeans2;
    var log_fresh log_milk log_grocery
        log_frozen log_detergents log_delicassen;
run;

title2 "K-Means Clustering with Three Clusters";

proc fastclus data=wholesale_cluster
    maxclusters=3 maxiter=100
    out=q5_kmeans3;
    var log_fresh log_milk log_grocery
        log_frozen log_detergents log_delicassen;
run;

title2 "K-Means Clustering with Four Clusters";

proc fastclus data=wholesale_cluster
    maxclusters=4 maxiter=100
    out=q5_kmeans4;
    var log_fresh log_milk log_grocery
        log_frozen log_detergents log_delicassen;
run;

title;


title1 "Question 5: Cluster Analysis";
title2 "Spending Profiles of the Three Clusters";

proc means data=q5_kmeans3
    n mean median std min max;
    class cluster;
    var fresh milk grocery frozen
        detergents_paper delicassen;
run;

title2 "Standardized Cluster Profiles";

proc means data=q5_kmeans3 noprint;
    class cluster;
    var log_fresh log_milk log_grocery
        log_frozen log_detergents log_delicassen;
    output out=q5_profiles mean=;
run;

data q5_profiles_long;
    set q5_profiles;
    where _type_=1;
    length product $25;
    array spending[6] log_fresh log_milk log_grocery
        log_frozen log_detergents log_delicassen;
    array products[6] $25 _temporary_
        ("Fresh" "Milk" "Grocery" "Frozen"
         "Detergents and Paper" "Delicatessen");

    do i=1 to 6;
        product=products[i];
        mean_spending=spending[i];
        output;
    end;

    keep cluster product mean_spending;
run;

proc sgplot data=q5_profiles_long;
    vbarparm category=product response=mean_spending /
        group=cluster groupdisplay=cluster;
    refline 0 / axis=y;
    xaxis label="Product Category" discreteorder=data;
    yaxis label="Mean Standardized Log Spending";
run;

title;


title1 "Question 5: Cluster Analysis";
title2 "Association Between Clusters and Distribution Channel";

proc freq data=q5_kmeans3;
    tables cluster*channelname / chisq expected;
run;

title;


title1 "Question 5: Cluster Analysis";
title2 "Association Between Clusters and Region";

proc freq data=q5_kmeans3;
    tables cluster*regionname / chisq expected;
run;

title;

ods rtf close;

ods graphics on / reset=all;
