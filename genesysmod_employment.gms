* ###################### genesysmod_employment.gms #######################
*
* GENeSYS-MOD v3.0 [Global Energy System Model]  ~ December 2020
*
* Based on OSEMOSYS 2011.07.07 conversion to GAMS by Ken Noble, Noble-Soft Systems - August 2012
*
* Updated to newest OSeMOSYS-Version (2016.08) and further improved with additional equations 2016 - 2020
* by Konstantin Löffler, Thorsten Burandt, Karlo Hainsch
*
* #############################################################
*
* Copyright 2020 Technische Universität Berlin and DIW Berlin
*
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
*     http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
*
* #############################################################


set JobType  this set contains job types /ConstructionJobs,ManufacturingJobs,OMJobs,SupplyJobs/
alias (JobType,jt);


* ########## Declaration of Employment Parameters ##########

parameter EFactorConstruction;
parameter EFactorOM;
parameter EFactorManufacturing;
parameter EFactorFuelSupply;
parameter EFactorCoalJobs;
parameter CoalSupply
parameter CoalDigging
parameter RegionalAdjustmentFactor;
parameter LocalManufacturingFactor;
parameter DeclineRate;

parameter ConstructionJobs;
parameter ManufacturingJobs;
parameter OMJobs;
parameter SupplyJobs;
parameter CoalJobs;
parameter EnergyJobs;



* ######### Reading of Output GDX ##########

$ifthen %switch_only_write_results% == 1
* ########## Declaration of Output Parameters ##########

parameter excel_production;
parameter excel_capacity;

$GDXin %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%.gdx
$load excel_production excel_capacity
$endif




* ########## Dataload of Employment Excel ##########

$onecho >%tempdir%temp_%employment_data_file%.tmp
se=0
        dset=Technology              Rng=Sets!A2                         rdim=1        cdim=0
        set=Year                     Rng=Sets!B2                         rdim=1        cdim=0
        set=Region                   Rng=Sets!C2                         rdim=1        cdim=0


        par=EFactorConstruction      Rng=Par_EFactorConstruction!A5                rdim=1        cdim=1
        par=EFactorOM                Rng=Par_EFactorOM!A5                          rdim=1        cdim=1
        par=EFactorManufacturing     Rng=Par_EFactorManufacturing!A5               rdim=1        cdim=1
        par=EFactorFuelSupply        Rng=Par_EFactorFuelSupply!A5                  rdim=1        cdim=1
        par=EFactorCoalJobs          Rng=Par_EFactorCoalJobs!A5                    rdim=1        cdim=1
        par=CoalSupply               Rng=Par_CoalSupply!A5                    rdim=1        cdim=1
        par=CoalDigging              Rng=Par_CoalDigging!A5                    rdim=3        cdim=1
        par=RegionalAdjustmentFactor          Rng=Par_RegionalAdjustmentFactor!A5                    rdim=1        cdim=1
        par=LocalManufacturingFactor          Rng=Par_LocalManufacturingFactor!A5                    rdim=1        cdim=1
        par=DeclineRate                       Rng=Par_DeclineRate!A5                                 rdim=1        cdim=1




$offecho

$ifi %switch_only_load_gdx%==0 $call "gdxxrw %inputdir%%employment_data_file%.xlsx @%tempdir%temp_%employment_data_file%.tmp o=%gdxdir%%employment_data_file%.gdx MaxDupeErrors=999 ";
$GDXin %gdxdir%%employment_data_file%.gdx
$onUNDF
$loadm Region
$loadm EFactorConstruction
$loadm EFactorOM
$loadm EFactorManufacturing
$loadm EFactorFuelSupply
$loadm EFactorCoalJobs
$loadm CoalSupply
$loadm CoalDigging
$loadm RegionalAdjustmentFactor
$loadm LocalManufacturingFactor
$loadm DeclineRate

$offUNDF

$ifthen %switch_endogenous_employment% == 0

EFactorConstruction(t,y)$(EFactorConstruction(t,y) = 0) = (EFactorConstruction(t,y-1)+EFactorConstruction(t,y+1))/2;
EFactorOM(t,y)$(EFactorOM(t,y) = 0) = (EFactorOM(t,y-1)+EFactorOM(t,y+1))/2;
EFactorManufacturing(t,y)$(EFactorManufacturing(t,y) = 0) = (EFactorManufacturing(t,y-1)+EFactorManufacturing(t,y+1))/2;
EFactorFuelSupply(t,y)$(EFactorFuelSupply(t,y) = 0) = (EFactorFuelSupply(t,y-1)+EFactorFuelSupply(t,y+1))/2;
EFactorCoalJobs(t,y)$(EFactorCoalJobs(t,y) = 0) = (EFactorCoalJobs(t,y-1)+EFactorCoalJobs(t,y+1))/2;
CoalSupply(r,y)$(CoalSupply(r,y) = 0) = (CoalSupply(r,y-1)+CoalSupply(r,y+1))/2;
CoalDigging('%model_region%','Coal_Export','%emissionPathway%_%emissionScenario%',y)$(CoalDigging('%model_region%','Coal_Export','%emissionPathway%_%emissionScenario%',y) = 0) = (CoalDigging('%model_region%','Coal_Export','%emissionPathway%_%emissionScenario%',y-1)+CoalDigging('%model_region%','Coal_Export','%emissionPathway%_%emissionScenario%',y+1))/2;
RegionalAdjustmentFactor('%model_region%',y)$(RegionalAdjustmentFactor('%model_region%',y) = 0) = (RegionalAdjustmentFactor('%model_region%',y+1)+RegionalAdjustmentFactor('%model_region%',y+1))/2;
LocalManufacturingFactor('%model_region%',y)$(LocalManufacturingFactor('%model_region%',y) = 0) = (LocalManufacturingFactor('%model_region%',y-1)+LocalManufacturingFactor('%model_region%',y+1))/2;
DeclineRate(t,y)$(DeclineRate(t,y) = 0) = (DeclineRate(t,y-1)+DeclineRate(t,y+1))/2;

*ManufacturingJobs(r,c,t,y,'%emissionPathway%_%emissionScenario%') = excel_capacity(r,c,t,y,'NewCapacity','%emissionPathway%_%emissionScenario%')*EFactorManufacturing(t,y)*RegionalAdjustmentFactor('southafrica',y)*LocalManufacturingFactor('southafrica',y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y);
*ConstructionJobs(r,c,t,y,'%emissionPathway%_%emissionScenario%') = excel_capacity(r,c,t,y,'NewCapacity','%emissionPathway%_%emissionScenario%')*EFactorConstruction(t,y)*RegionalAdjustmentFactor('southafrica',y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y);
*OMJobs(r,c,t,y,'%emissionPathway%_%emissionScenario%') = excel_capacity(r,c,t,y,'TotalCapacity','%emissionPathway%_%emissionScenario%')*EFactorOM(t,y)*RegionalAdjustmentFactor('southafrica',y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y);
*SupplyJobs(r,c,t,y,'Production','%emissionPathway%_%emissionScenario%') = sum((f,m,l),excel_production(r,c,t,m,f,y,l,'Production','PJ','%emissionPathway%_%emissionScenario%'))*EFactorFuelSupply(t,y)*RegionalAdjustmentFactor('southafrica',y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y);

EnergyJobs(r,t,'ManufacturingJobs','%emissionPathway%_%emissionScenario%',y) = sum((c),excel_capacity(r,c,t,'NewCapacity','%emissionPathway%_%emissionScenario%',y)*EFactorManufacturing(t,y)*RegionalAdjustmentFactor('%model_region%',y)*LocalManufacturingFactor('%model_region%',y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y));
EnergyJobs(r,t,'ConstructionJobs','%emissionPathway%_%emissionScenario%',y) =  sum((c),excel_capacity(r,c,t,'NewCapacity','%emissionPathway%_%emissionScenario%',y)*EFactorConstruction(t,y)*RegionalAdjustmentFactor('%model_region%',y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y));
EnergyJobs(r,t,'OMJobs','%emissionPathway%_%emissionScenario%',y) =  sum((c),excel_capacity(r,c,t,'TotalCapacity','%emissionPathway%_%emissionScenario%',y)*EFactorOM(t,y)*RegionalAdjustmentFactor('%model_region%',y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y));
EnergyJobs(r,t,'SupplyJobs','%emissionPathway%_%emissionScenario%',y) = (sum((c),sum((f,m,l),excel_production(r,c,t,m,f,l,'Use','PJ','%emissionPathway%_%emissionScenario%',y))*EFactorFuelSupply(t,y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y)))*(-1);
*EnergyJobs(r,'P_Coal_Hardcoal','SupplyJobs','%emissionPathway%_%emissionScenario%',y) = sum((c),sum((f,m,l),excel_production(r,c,'P_Coal_Hardcoal',m,f,y,l,'Production','PJ','%emissionPathway%_%emissionScenario%')))*RegionalAdjustmentFactor('southafrica',y)*EFactorCoalJobs('P_Coal_Hardcoal',y);

EnergyJobs(r,'Coal_Heat','SupplyJobs','%emissionPathway%_%emissionScenario%',y) = (sum(rr,sum((m,l,c),(excel_production(rr,c,'HLI_Hardcoal',m,'Hardcoal',l,'Use','PJ','%emissionPathway%_%emissionScenario%',y)+excel_production(rr,c,'HMI_HardCoal',m,'Hardcoal',l,'Use','PJ','%emissionPathway%_%emissionScenario%',y)+excel_production(rr,c,'HHI_BF_BOF',m,'Hardcoal',l,'Use','PJ','%emissionPathway%_%emissionScenario%',y))))*EFactorCoalJobs('Coal_Heat',y)*CoalSupply(r,y))*(-1);
EnergyJobs(r,'Coal_Export','SupplyJobs','%emissionPathway%_%emissionScenario%',y) = CoalSupply(r,y)*CoalDigging('%model_region%','Coal_Export','%emissionPathway%_%emissionScenario%',y)*EFactorCoalJobs('Coal_Export',y);

$ontext
Positive Variables
Jobs_Manufacturing
Jobs_Construction
Jobs_OM
Jobs_Supply
Jobs_Total
;


equation EJ1_ManufacturingJobs(REGION_FULL,TECHNOLOGY,YEAR_FULL);
EJ1_ManufacturingJobs(r,t,y).. Jobs_Manufacturing =e= NewCapacity(y,t,r)*EFactorManufacturing(t,y)*RegionalAdjustmentFactor('southafrica',y)*LocalManufacturingFactor('southafrica',y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y));

equation EJ4_SupplyJobsJobs(REGION_FULL,TECHNOLOGY,YEAR_FULL);
EJ4_SupplyJobs(r,t,y).. Jobs_Supply =e= (UseByTechnology(l,t,f,r)*EFactorFuelSupply(t,y)*(1-DeclineRate(t,y))**YearlyDifferenceMultiplier(y)))*(-1)) +
CoalSupply(r,y)*CoalDigging('southafrica','Coal_Export','%emissionPathway%_%emissionScenario%',y)*EFactorCoalJobs('Coal_Export',y);


equation EJX_TotalJobs(r_full,y_full);
EJX_TotalJobs(r,y).. Jobs_Total(r,y) =e=  Jobs_Manufacturing + Jobs_Construction   + Jobs_OM + Jobs_Supply;
$offtext


execute_unload "%gdxdir%employment_data_file%.gdx"
*OMJobs
*ConstructionJobs
*ManufacturingJobs
*SupplyJobs
EnergyJobs
;



* ##########Employment Output Excel Inhalt##########

$onText

$onecho >%tempdir%temp_%employment_data_file%.tmp

se=0


        par=OMJobs                               Rng=OMJobs!A2     rdim=5       cdim=0
text="Region"                            Rng=OMJobs!A1
text="Category"                          Rng=OMJobs!B1
text="Technology"                        Rng=OMJobs!C1
text="Year"                              Rng=OMJobs!D1
text="Scenario"                          Rng=OMJobs!E1
text="Value"                             Rng=OMJobs!F1

        par=ConstructionJobs                       Rng=ConstructionJobs!A2     rdim=5      cdim=0
text="Region"                            Rng=ConstructionJobs!A1
text="Category"                          Rng=ConstructionJobs!B1
text="Technology"                        Rng=ConstructionJobs!C1
text="Year"                              Rng=ConstructionJobs!D1
text="Scenario"                          Rng=ConstructionJobs!E1
text="Value"                             Rng=ConstructionJobs!F1

        par=ManufacturingJobs                       Rng=ManufacturingJobs!A2     rdim=5        cdim=0
text="Region"                            Rng=ManufacturingJobs!A1
text="Category"                          Rng=ManufacturingJobs!B1
text="Technology"                        Rng=ManufacturingJobs!C1
text="Year"                              Rng=ManufacturingJobs!D1
text="Scenario"                          Rng=ManufacturingJobs!E1
text="Value"                             Rng=ManufacturingJobs!F1

        par=SupplyJobs                       Rng=SupplyJobs!A2     rdim=6        cdim=0
text="Region"                            Rng=SupplyJobs!A1
text="Category"                          Rng=SupplyJobs!B1
text="Technology"                        Rng=SupplyJobs!C1
text="Year"                              Rng=SupplyJobs!D1
text="Type"                              Rng=SupplyJobs!E1
text="Scenario"                          Rng=SupplyJobs!F1
text="Value"                             Rng=SupplyJobs!G1

$offText

$onecho >%tempdir%temp_%employment_data_file%.tmp
        par=EnergyJobs                       Rng=EnergyJobs!A1     rdim=4        cdim=1
text="Region"                            Rng=EnergyJobs!A1
text="Technology"                        Rng=EnergyJobs!B1
text="JobType"                           Rng=EnergyJobs!C1
text="Scenario"                          Rng=EnergyJobs!D1

$offecho





$ifthen %switch_write_output_excel% == 1
execute 'gdxxrw.exe i=employment.gdx UpdLinks=3 o=%resultdir%Employment_Results_%model_region%_%emissionPathway%_%emissionScenario%.xlsx @%tempdir%temp_%employment_data_file%.tmp';
$endif


$endif
