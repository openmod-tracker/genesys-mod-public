@echo off
echo This tool merges all gdx files within a folder into combined csv files
echo This is useful to compare results of multiple scenarios
echo -
echo Step 1: merge gdx files
gdxmerge *.gdx

echo Step 2: create production csv
echo 'File','Region','Sector','Technology','Mode','Fuel','Timeslice','Type','Unit','PathwayScenario','Year','Value' > output_production.csv
gdxdump merged.gdx symb=output_energy_balance format=csv noHeader >> output_production.csv

echo Step 3: create capacity csv
echo 'File','Region','Sector','Technology','Type','PathwayScenario','Year','Value' > output_capacity.csv
gdxdump merged.gdx symb=output_capacity format=csv noHeader >> output_capacity.csv

echo Step 4: create emissions csv
echo 'File','Region','Sector','Emission','Technology','Type','PathwayScenario','Year','Value' > output_emissions.csv
gdxdump merged.gdx symb=output_emissions format=csv noHeader >> output_emissions.csv

pause