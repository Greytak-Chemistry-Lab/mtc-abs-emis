%% Load absorption data into qysetup structures and plot vs energy or wavelength
% 
% now demonstrating the uvvis_fancy function 
% See also: uvvis qysetup uvplot 

% This script uses functions in mtc-abg-core and mtc-abs-emis
% toolboxes. If they aren't in your startup.m uncomment below:
% setup_abg('mtc-abg-core');
% setup_abg('mtc-abs-emis');

% Example data collected by Nuwa with oleate-capped QDs and Rhodamine 640
% reference
inputdir=fullfile(getpref('greytaklab','customtoolboxpath'),'mtc-abs-emis-test/og', ...
    'example_data','NJ1-63_QY_oleate_qds');

%% load absorption data with uvvis function
my_spectra=uvvis(fullfile(inputdir,'Oleate Abs.csv'));

%% Take a quick look at the spectra
% uvplot makes a quick plot of absorbance data from a structure or vector
% of structures. 
% uvplot_fancy(DATA,Name,Value)

% indicates figure 1, limits 300 to 800 nm
figure(1);clf
uvplot_fancy(my_spectra,'fig',1,'xlimits',[300 800]) 

%% mark a wavelength
% indicates figure 1, mark and report absorbance at 525 nm, limits 300 to 800 nm
figure(1);clf
uvplot_fancy(my_spectra,'mark',525,'fig',1,'xlimits',[300 800]) 


%% with a vertical offset
% indicates figure 1, mark at 525 nm, limits 300 to 800 nm, vertical offset
% (offset in display, not in reported values in legend)
figure(1);clf
uvplot_fancy(my_spectra,'mark',525,'fig',1,'xlimits',[300 800],'offset',0.1)


%% versus wavelength, but with a top energy axis
% indicates figure 1, mark at 525 nm, limits 300 to 800 nm

figure(1);clf
uvplot_fancy(my_spectra,'mark',525,'fig',1,'xlimits',[300 800],'topaxis',1)

%% versus energy in eV, but with a top wavelength axis
% indicates figure 1, mark at 2.4 and 2.5 eV, limits 1.8 to 3.0 eV

figure(1);clf
uvplot_fancy(my_spectra,'mode','eV','mark',[2.4 2.5],'fig',1,'xlimits',[1.8 3.0],'topaxis',1)

%% different colors: 
% give the name of a colormap function (as a string), from which it will
% set the ColorOrder property of the graph
figure(1);clf
uvplot_fancy(my_spectra,'fig',1,'xlimits',[300 800],'colors','viridis') 
