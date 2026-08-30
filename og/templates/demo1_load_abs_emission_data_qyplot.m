%% Load absorption and emission data into qysetup structures and compare spectra with qyplot
% 
% now using the updated uvvis function to load data into qysetup structures
% See also: uvvis qysetup qyplot 

% This script uses functions in matlab-abg-core and matlab-abs-emis
% toolboxes. If they aren't in your startup.m uncomment below:
% setup_abg('matlab-abg-core');
% setup_abg('matlab-abs-emis');

% Example data collected by Nuwa with oleate-capped QDs and Rhodamine 640
% reference
inputdir=fullfile(getpref('greytaklab','customtoolboxpath'),'mtc-abs-emis-test','og', ...
    'example_data','NJ1-63_QY_oleate_qds');

%% load absorption data with uvvis function
% uvvis loads absorption spectra from a file into the abs and abs_wl
% fields of qysetup structures. With no second argument, it puts them in
% new structures (vector of structures in case of multiple absorption
% spectra in the same file). uvvis currently assumes the Thermo Evolution
% Array spectrometer; other versions e.g. uvvis_cary and uvvis_oo for
% other instruments.
my_spectra=uvvis(fullfile(inputdir,'Oleate Abs.csv'));
% using "fullfile" above is robust to different OS's: on Windows this
% also works:
% my_spectra=uvvis('..\example_data\NJ1-63_QY_oleate_qds\Oleate Abs.csv');

% Now myspectra(1) will have rhodamine data and myspectra(2) will have QD
% data: let's take a look at the fields
my_spectra(1) 
my_spectra(2)
% myspectra(1).absfile  % filename and spectrum name (from header row)
% myspectra(1).abs      % vector of absorbance values
% myspectra(1).abs_wl   % vector of wavelength values
% myspectra(1).absf     % function handle that returns absorbance for any input wavelength(s)
% myspectra(1).absf(520)  % this form will give the absorbance at 520 nm

%% Take a quick look at the spectra
% uvplot makes a quick plot of absorbance data from a structure or vector
% of structures. UVPLOT(DATA,WAVELENGTH,[FIGHANDLE],[XLIMITS])
uvplot(my_spectra,525,1,[300 800]) % indicates figure 1, mark at 525 nm

% make it nicer if desired
title('Absorption Spectra');xlabel('Wavelength (nm)');ylabel('Absorbance (AU)');

%% unpack test sample and reference spectra for use below
% let's put each spectrum in its own structure
rhodamine640=my_spectra(1);
QD=my_spectra(2);

%% load emission data
% emis_load.m implements loading of emission data from several instruments,
% but here we manually populate the fields for emission spectra:

% In this case we are importing from a comma-separated variable (.csv) file with
% Column 1 and 3 as Wavelengths, 2 = reference counts, 4 = QD counts
emis=importdata(fullfile(inputdir,'Oleate Emi.csv'));

% assign fields of emis structure
rhodamine640.emisfile='Oleate Emi:Rhodamine 640'; % filename, for reference
rhodamine640.emis_wl=emis.data(:,1);   % emission wavelength
rhodamine640.raw=emis.data(:,2);       % emission data
% for largely historical reasons, there are two fields for emission
% intensity, 'raw' and 'cor' (corrected). The second of these will be
% connected to the function handle 'corf', unless 'cor' is blank in which
% case 'raw' is used :
rhodamine640.cor=rhodamine640.raw;
rhodamine640.raw=emis.data(:,2);
QD.emisfile='Oleate Emi:Oleate QD'; 
QD.emis_wl=emis.data(:,3);
QD.raw=emis.data(:,4);
QD.cor=emis.data(:,4);

%% Run qyupdate function
% qyupdate updates the function handles (absf and corf) in a qysetup
% structure using the data in the data fields. It also makes sure all
% fields are present and in the appropriate order so that the structures
% can be put together in an array. Note that unlike most functions, qysetup
% operates directly on the variable you pass it -- in your workspace --
% using the 'assignin' command.
qyupdate(rhodamine640);
qyupdate(QD);

%% plot raw emission data
figure(2);

h2=plot(rhodamine640.emis_wl,rhodamine640.cor,'b:',QD.emis_wl,QD.cor,'b');
xlim([300 700]);
title('Emission Spectra');xlabel('Wavelength (nm)');ylabel('Counts');

%% plot abs and emis with qyplot
% gives emission peak area in legend
qyplot(QD,rhodamine640,520,3);
title('NJ1-63 Oleate Capped QDs vs. Rhodamine 640 QY Plot');

%% end
