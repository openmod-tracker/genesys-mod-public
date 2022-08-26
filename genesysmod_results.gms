* ################## genesysmod_results.gms ###################
*
* GENeSYS-MOD v3.1 [Global Energy System Model]  ~ March 2022
*
* Based on OSEMOSYS 2011.07.07 conversion to GAMS by Ken Noble, Noble-Soft Systems - August 2012
*
* Updated to newest OSeMOSYS-Version (2016.08) and further improved with additional equations 2016 - 2022
* by Konstantin Lï¿½ffler, Thorsten Burandt, Karlo Hainsch
*
* #############################################################
*
* Copyright 2020 Technische Universitï¿½t Berlin and DIW Berlin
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

$ifthen %switch_only_write_results% == 0
parameter output_energy_balance(*,*,*,*,*,*,*,*,*,*);
output_energy_balance(r,se,t,m,f,l,'Production','PJ','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se) and not TagTechnologyToSector(t,'Transportation'))= RateOfProductionByTechnologyByMode(y,l,t,m,f,r) * YearSplit(l,y);
output_energy_balance(r,'Transportation',t,m,f,l,'Production','billion km','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,'Transportation'))= RateOfProductionByTechnologyByMode(y,l,t,m,f,r) * YearSplit(l,y);
output_energy_balance(r,se,t,m,f,l,'Use','PJ','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se)) = - RateOfUseByTechnologyByMode(y,l,t,m,f,r) * YearSplit(l,y);
output_energy_balance(r,'Demand','Demand','1',f,l,'Use','PJ','%emissionPathway%_%emissionScenario%',y)$(Demand(y,l,f,r) > 0 and not TagDemandFuelToSector(f,'Transportation')) = - Demand(y,l,f,r) ;
output_energy_balance(r,'Demand','Demand','1',f,l,'Use','billion km','%emissionPathway%_%emissionScenario%',y)$(Demand(y,l,f,r) > 0 and TagDemandFuelToSector(f,'Transportation')) = - Demand(y,l,f,r) ;
output_energy_balance(r,'Trade','Trade','1',f,l,'Import','PJ','%emissionPathway%_%emissionScenario%',y) = sum(rr, Import.l(y,l,f,r,rr)) ;
output_energy_balance(r,'Trade','Trade','1',f,l,'Export','PJ','%emissionPathway%_%emissionScenario%',y) = - sum(rr, Export.l(y,l,f,r,rr)) ;
$include genesysmod_baseyear_2020.gms

parameter output_energy_balance_annual(*,*,*,*,*,*,*,*);
output_energy_balance_annual(r,se,t,f,'Production','PJ','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se)  and not TagTechnologyToSector(t,'Transportation')) = sum((l,m),output_energy_balance(r,se,t,m,f,l,'Production','PJ','%emissionPathway%_%emissionScenario%',y));
output_energy_balance_annual(r,se,t,f,'Production','billion km','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se) and TagTechnologyToSector(t,'Transportation')) = sum((l,m),output_energy_balance(r,se,t,m,f,l,'Production','billion km','%emissionPathway%_%emissionScenario%',y));
output_energy_balance_annual(r,se,t,f,'Use','PJ','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se)) = sum((l,m),output_energy_balance(r,se,t,m,f,l,'Use','PJ','%emissionPathway%_%emissionScenario%',y));
output_energy_balance_annual(r,'Demand','Demand',f,'Use','PJ','%emissionPathway%_%emissionScenario%',y)$(sum(l,Demand(y,l,f,r) > 0) and not TagDemandFuelToSector(f,'Transportation')) = sum(l,output_energy_balance(r,'Demand','Demand','1',f,l,'Use','PJ','%emissionPathway%_%emissionScenario%',y)) ;
output_energy_balance_annual(r,'Demand','Demand',f,'Use','billion km','%emissionPathway%_%emissionScenario%',y)$(sum(l,Demand(y,l,f,r) > 0) and TagDemandFuelToSector(f,'Transportation')) = sum(l,output_energy_balance(r,'Demand','Demand','1',f,l,'Use','billion km','%emissionPathway%_%emissionScenario%',y)) ;
output_energy_balance_annual(r,'Trade','Trade',f,'Import','PJ','%emissionPathway%_%emissionScenario%',y) = sum(l, output_energy_balance(r,'Trade','Trade','1',f,l,'Import','PJ','%emissionPathway%_%emissionScenario%',y)) ;
output_energy_balance_annual(r,'Trade','Trade',f,'Export','PJ','%emissionPathway%_%emissionScenario%',y) = sum(l, output_energy_balance(r,'Trade','Trade','1',f,l,'Export','PJ','%emissionPathway%_%emissionScenario%',y)) ;

parameter CapacityUsedByTechnologyEachTS, PeakCapacityByTechnology;
CapacityUsedByTechnologyEachTS(y,l,t,r)$(AvailabilityFactor(r,t,y) <> 0 and CapacityToActivityUnit(r,t) <> 0 and CapacityFactor(r,t,l,y) <> 0) = RateOfProductionByTechnology(y,l,t,'Power',r)*YearSplit(l,y)/(AvailabilityFactor(r,t,y)*CapacityToActivityUnit(r,t)*CapacityFactor(r,t,l,y));
PeakCapacityByTechnology(r,t,y)$(sum(l,CapacityUsedByTechnologyEachTS(y,l,t,r)) <> 0) = smax(l, CapacityUsedByTechnologyEachTS(y,l,t,r));

parameter output_capacity(*,*,*,*,*,*);
output_capacity(r,se,t,'PeakCapacity','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se)) = PeakCapacityByTechnology(y,t,r) ;
output_capacity(r,se,t,'NewCapacity','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se)) = NewCapacity.l(y,t,r) ;
output_capacity(r,se,t,'ResidualCapacity','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se)) = ResidualCapacity(r,t,y) ;
output_capacity(r,se,t,'TotalCapacity','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se)) = TotalCapacityAnnual.l(y,t,r) ;

parameter output_emissions(*,*,*,*,*,*,*);
output_emissions(r,se,e,t,'Emissions','%emissionPathway%_%emissionScenario%',y)$(TagTechnologyToSector(t,se))  = AnnualTechnologyEmission.l(y,t,e,r);
output_emissions(r,'ExogenousEmissions',e,'ExogenousEmissions','ExogenousEmissions','%emissionPathway%_%emissionScenario%',y)  = AnnualExogenousEmission(r,e,y);

parameter output_model(*,*,*,*);
output_model('Objective Value','%emissionPathway%_%emissionScenario%','%emissionPathway%','%emissionScenario%') = z.l;
output_model('Heapsize Before Solve','%emissionPathway%_%emissionScenario%','%emissionPathway%','%emissionScenario%') = heapSizeBeforSolve;
output_model('Heapsize After Solve','%emissionPathway%_%emissionScenario%','%emissionPathway%','%emissionScenario%') = heapSizeAfterSolve;
output_model('Elapsed Time','%emissionPathway%_%emissionScenario%','%emissionPathway%','%emissionScenario%') = elapsed;

parameter z_fuelcosts;
z_fuelcosts('Hardcoal',y,r) = VariableCost(r,'Z_Import_Hardcoal','1',y);
z_fuelcosts('Lignite',y,r) = VariableCost(r,'R_Coal_Lignite','1',y);
z_fuelcosts('Nuclear',y,r) = VariableCost(r,'R_Nuclear','1',y);
z_fuelcosts('Biomass',y,r) = sum(Biomass,VariableCost(r,Biomass,'1',y))/card(Biomass) ;
z_fuelcosts('Gas_Natural',y,r) = VariableCost(r,'Z_Import_Gas','1',y);
z_fuelcosts('Oil',y,r) = VariableCost(r,'Z_Import_Oil','1',y);

parameter z_maxgenerationperyear(r_full,t,y_full);
z_maxgenerationperyear(r,t,y) = CapacityToActivityUnit(r,t)*AvailabilityFactor(r,t,y)*sum(l,CapacityFactor(r,t,l,y)/card(l));

parameter output_exogenous_costs_detailed;
output_exogenous_costs_detailed(r,t,'Capital Costs','M€/GW',y)$(TagTechnologyToSector(t,'Power')) = CapitalCost(r,t,y);
output_exogenous_costs_detailed(r,t,'Fixed Costs','M€/GW',y)$(TagTechnologyToSector(t,'Power')) = FixedCost(r,t,y);
output_exogenous_costs_detailed(r,t,'Variable Costs [excl. Fuel Costs]','M€/PJ',y)$(TagTechnologyToSector(t,'Power')) = VariableCost(r,t,'1',y);
output_exogenous_costs_detailed(r,t,'Variable Costs [incl. Fuel Costs]','M€/PJ',y)$(TagTechnologyToSector(t,'Power')) = VariableCost(r,t,'1',y) + sum((f),InputActivityRatio(r,t,f,'1',y)*z_fuelcosts(f,y,r));
output_exogenous_costs_detailed(r,t,'Levelized Costs [Emissions]','M€/PJ',y)$(TagTechnologyToSector(t,'Power')) = EmissionsPenalty(r,'CO2',y)*sum((f),InputActivityRatio(r,t,f,'1',y)*EmissionContentPerFuel(f,'CO2')*EmissionActivityRatio(r,t,'CO2','1',y));
output_exogenous_costs_detailed(r,t,'Levelized Costs [Capex]','M€/PJ',y)$(z_maxgenerationperyear(r,t,y) and TagTechnologyToSector(t,'Power')) = CapitalCost(r,t,y)/(z_maxgenerationperyear(r,t,y)*OperationalLife(r,t));
output_exogenous_costs_detailed(r,t,'Levelized Costs [Generation]','M€/PJ',y)$(z_maxgenerationperyear(r,t,y) and TagTechnologyToSector(t,'Power')) = VariableCost(r,t,'1',y) + sum((f),InputActivityRatio(r,t,f,'1',y)*z_fuelcosts(f,y,r));
output_exogenous_costs_detailed(r,t,'Levelized Costs [Total]','M€/PJ',y)$(TagTechnologyToSector(t,'Power')) = output_exogenous_costs_detailed(r,t,'Levelized Costs [Generation]','M€/PJ',y)+output_exogenous_costs_detailed(r,t,'Levelized Costs [Capex]','M€/PJ',y)+output_exogenous_costs_detailed(r,t,'Levelized Costs [Emissions]','M€/PJ',y);
output_exogenous_costs_detailed(r,t,'Levelized Costs [Total w/o Emissions]','M€/PJ',y)$(TagTechnologyToSector(t,'Power')) = output_exogenous_costs_detailed(r,t,'Levelized Costs [Generation]','M€/PJ',y)+output_exogenous_costs_detailed(r,t,'Levelized Costs [Capex]','M€/PJ',y);
output_exogenous_costs_detailed(r,t,'Levelized Costs [Total]','€/MWh',y)$(TagTechnologyToSector(t,'Power')) = output_exogenous_costs_detailed(r,t,'Levelized Costs [Total]','M€/PJ',y)*0.36;
output_exogenous_costs_detailed(r,t,'Levelized Costs [Total w/o Emissions]','€/MWh',y)$(TagTechnologyToSector(t,'Power')) = output_exogenous_costs_detailed(r,t,'Levelized Costs [Total w/o Emissions]','M€/PJ',y)*0.36;
output_exogenous_costs_detailed(r,'Carbon','Carbon Price','€/t CO2',y) = EmissionsPenalty(r,'CO2',y);

parameter output_exogenous_costs;
output_exogenous_costs(r,t,'Capital Costs',y) = CapitalCost(r,t,y);
output_exogenous_costs(r,t,'Fixed Costs',y) = FixedCost(r,t,y);
output_exogenous_costs(r,t,'Variable Costs',y) = VariableCost(r,t,'1',y) + sum((f),InputActivityRatio(r,t,f,'1',y)*z_fuelcosts(f,y,r));
output_exogenous_costs(r,'Carbon','Carbon Price',y) = EmissionsPenalty(r,'CO2',y);

parameter output_trade_capacity;
output_trade_capacity(r,rr,'Power Transmissions Capacity',y) = TotalTradeCapacity.l(y, 'power', r, rr);

parameters SelfSufficiencyRate,ElectrificationRate,output_other;
SelfSufficiencyRate(r,y) = ProductionAnnual(y,'Power',r)/(SpecifiedAnnualDemand(r,'Power',y)+UseAnnual(y,'Power',r));
ElectrificationRate(Sector,y)$(sum((f,r)$(TagDemandFuelToSector(f,Sector)>0),TagDemandFuelToSector(f,Sector)*ProductionAnnual(y,f,r)) > 0) = sum((f,t,r)$(ProductionByTechnologyAnnual.l(y,t,f,r) > 0), TagDemandFuelToSector(f,Sector)*TagElectricTechnology(t)*ProductionByTechnologyAnnual.l(y,t,f,r))/sum((f,r)$(TagDemandFuelToSector(f,Sector)>0),TagDemandFuelToSector(f,Sector)*ProductionAnnual(y,f,r));

Set FinalEnergy(f);
FinalEnergy(f) = no;
FinalEnergy('Power') = yes;
FinalEnergy('Biomass') = yes;
FinalEnergy('Hardcoal') = yes;
FinalEnergy('Lignite') = yes;
FinalEnergy('H2') = yes;
FinalEnergy('Gas_Natural') = yes;
FinalEnergy('Oil') = yes;
FinalEnergy('Nuclear') = yes;



parameter TagFinalDemandSector(se);
TagFinalDemandSector('Power')=1;
TagFinalDemandSector('Transportation')=1;
TagFinalDemandSector('Industry')=1;
TagFinalDemandSector('Buildings')=1;
TagFinalDemandSector('CHP')=1;


output_other('SelfSufficiencyRate',r,'X','X',y) = SelfSufficiencyRate(r,y) ;
output_other('ElectrificationRate','X',Sector,'X',y)  = ElectrificationRate(Sector,y) ;
output_other('FinalEnergyConsumption',r,t,f,y) =  UseByTechnologyAnnual.l(y,t,f,r)/3.6;
output_other('FinalEnergyConsumption',r,'InputDemand',f,y) = (SpecifiedAnnualDemand(r,f,y))/3.6;
output_other('FinalEnergyConsumption',r,'InputDemand',Transport,y) = output_other('FinalEnergyConsumption',r,'InputDemand',Transport,y)*3.6;
output_other('ElectricityShareOfFinalEnergy',r,'X','X',y) = (UseAnnual(y,'Power',r)+SpecifiedAnnualDemand(r,'Power',y)) /  (sum(FinalEnergy,UseAnnual(y,FinalEnergy,r))+SpecifiedAnnualDemand(r,'Power',y));
output_other('ElectricityShareOfFinalEnergy','Total','X','X',y) = sum(r,(UseAnnual(y,'Power',r)+SpecifiedAnnualDemand(r,'Power',y))) /  sum(r,(sum(FinalEnergy,UseAnnual(y,FinalEnergy,r))+SpecifiedAnnualDemand(r,'Power',y)));


$ifthen set Info
execute_unload "%gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%_%info%.gdx"
$else
execute_unload "%gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%.gdx"
$endif
output_energy_balance
output_energy_balance_annual
output_capacity
output_emissions
output_model
output_exogenous_costs_detailed
output_exogenous_costs
output_trade_capacity
output_other
*output_energydemandstatistics
;

$endif

$ifthen %switch_write_output% == csv
$ifthen set Info
execute "echo 'Region','Sector','Technology','Mode','Fuel','Timeslice','Type','Unit','PathwayScenario','Year','Value' > %resultdir%Output_Prodcution_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%_%info%.gdx symb=output_energy_balance format=csv noHeader >> %resultdir%Output_Prodcution_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"

execute "echo 'Region','Sector','Technology','Mode','Fuel','Type','Unit','PathwayScenario','Year','Value' > %resultdir%Output_AnnualProdcution_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%_%info%.gdx symb=output_energy_balance_annual format=csv noHeader >> %resultdir%Output_AnnualProdcution_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"

execute "echo 'File','Region','Sector','Technology','Type','PathwayScenario','Year','Value' > %resultdir%Output_Capacity_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%_%info%.gdx symb=output_capacity format=csv noHeader >> %resultdir%Output_Capacity_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"

execute "echo 'File','Region','Sector','Emission','Technology','Type','PathwayScenario','Year','Value' > %resultdir%Output_Emission_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%_%info%.gdx symb=output_emissions format=csv noHeader >> %resultdir%Output_Emission_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"

execute "echo 'File','Name','Region','Sector/Technology','Fuel','Year','Value' > %resultdir%Output_Other_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%_%info%.gdx symb=output_other format=csv noHeader >> %resultdir%Output_Other_%model_region%_%emissionPathway%_%emissionScenario%_%info%.csv"

$else
execute "echo 'Region','Sector','Technology','Mode','Fuel','Timeslice','Type','Unit','PathwayScenario','Year','Value' > %resultdir%Output_Prodcution_%model_region%_%emissionPathway%_%emissionScenario%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%.gdx symb=output_energy_balance format=csv noHeader >> %resultdir%Output_Prodcution_%model_region%_%emissionPathway%_%emissionScenario%.csv"

execute "echo 'Region','Sector','Technology','Mode','Fuel','Type','Unit','PathwayScenario','Year','Value' > %resultdir%Output_AnnualProdcution_%model_region%_%emissionPathway%_%emissionScenario%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%.gdx symb=output_energy_balance_annual format=csv noHeader >> %resultdir%Output_AnnualProdcution_%model_region%_%emissionPathway%_%emissionScenario%.csv"

execute "echo 'File','Region','Sector','Technology','Type','PathwayScenario','Year','Value' > %resultdir%Output_Capacity_%model_region%_%emissionPathway%_%emissionScenario%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%.gdx symb=output_capacity format=csv noHeader >> %resultdir%Output_Capacity_%model_region%_%emissionPathway%_%emissionScenario%.csv"

execute "echo 'File','Region','Sector','Emission','Technology','Type','PathwayScenario','Year','Value' > %resultdir%Output_Emission_%model_region%_%emissionPathway%_%emissionScenario%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%.gdx symb=output_emissions format=csv noHeader >> %resultdir%Output_Emission_%model_region%_%emissionPathway%_%emissionScenario%.csv"

execute "echo 'File','Name','Region','Sector/Technology','Fuel','Year','Value' > %resultdir%Output_Other_%model_region%_%emissionPathway%_%emissionScenario%.csv"
execute "gdxdump %gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%.gdx symb=output_other format=csv noHeader >> %resultdir%Output_Other_%model_region%_%emissionPathway%_%emissionScenario%.csv"
$endif
$endif


$ifthen %switch_write_output% == xls

* Write gdxxrw option file
$onecho >%tempdir%temp_exceloutput.tmp
se=0
        par=output_capacity              Rng=Capacity!A1    rdim=5        cdim=1
text="Region"                            Rng=Capacity!A1
text="Category"                          Rng=Capacity!B1
text="Technology"                        Rng=Capacity!C1
text="Type"                              Rng=Capacity!D1
text="Scenario"                          Rng=Capacity!E1



        par=output_energy_balance        Rng=Production!A1  rdim=9        cdim=1
text="Region"                            Rng=Production!A1
text="Category"                          Rng=Production!B1
text="Technology"                        Rng=Production!C1
text="Mode"                              Rng=Production!D1
text="Fuel"                              Rng=Production!E1
text="Timeslice"                         Rng=Production!F1
text="Type"                              Rng=Production!G1
text="Unit"                              Rng=Production!H1
text="Scenario"                          Rng=Production!I1

        par=output_energy_balance_annual        Rng=AnnualProduction!A1  rdim=7        cdim=1
text="Region"                            Rng=AnnualProduction!A1
text="Category"                          Rng=AnnualProduction!B1
text="Technology"                        Rng=AnnualProduction!C1
text="Fuel"                              Rng=AnnualProduction!D1
text="Type"                              Rng=AnnualProduction!E1
text="Unit"                              Rng=AnnualProduction!F1
text="Scenario"                          Rng=AnnualProduction!G1

        par=output_emissions             Rng=Emissions!A1   rdim=6        cdim=1
text="Region"                            Rng=Emissions!A1
text="Category"                          Rng=Emissions!B1
text="Emission"                          Rng=Emissions!C1
text="Technology"                        Rng=Emissions!D1
text="Timeslice"                         Rng=Emissions!E1
text="Scenario"                          Rng=Emissions!F1
$offecho


$ifthen set info
execute 'gdxxrw.exe i=%gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%_%info%.gdx UpdLinks=3 o=%resultdir%Pivot_Output_%model_region%_%emissionPathway%_%emissionScenario%_%info%.xlsx @%tempdir%temp_exceloutput.tmp';
$else
execute 'gdxxrw.exe i=%gdxdir%Output_%model_region%_%emissionPathway%_%emissionScenario%.gdx UpdLinks=3 o=%resultdir%Pivot_Output_%model_region%_%emissionPathway%_%emissionScenario%.xlsx @%tempdir%temp_exceloutput.tmp';
$endif
$endif
