% Demo of contour plot of absorbance vs wavelength and time
%
% A series of absorption spectra saved from the Pembroke Avenir Aris
% spectrometer are loaded, and the time stamps are recovered to generate a
% contour plot.
%
% Example data is from room-temperature synthesis of CsPbBr3 nanocrystals,
% a reaction that is initiated 8 minutes after the start of data
% collection. An additional reagent addition is performed at 38 minutes.
% Data from Bishal Adhikari.
%
% Makes use of custom functions in matlab-abg-core and matlab-abs-emis


clear; clc; close all;

%% load the data
% construct file path in a platform-independent manner
inputdir=fullfile(getpref('greytaklab','customtoolboxpath'),'mtc-abs-emis-test/og', ...
    'example_data','pembroke_avenir_aris_spectrometer');
inputfile='absorbance_2025_12_25_PQD_wOLAMBr.spz';
% load data
mydata = uvvis(fullfile(inputdir,inputfile),'pembroke');

%% correcting data and assigning variables 
% Apply baseline correction: uvvis does not do this
mydata_cor = uvbase(mydata,[550 600]);
% Adjust for dilution of sample in this experiment when a reagent is added
% at 38 minutes (just prior to spectrum 32)
mydata_cor([32:end]) = uvscale(mydata_cor([32:end]),3030/3000);
% Apply mild smoothing of absorption spectra
for i = 1:length(mydata_cor)
    mydata_cor(i).abs = smooth(mydata_cor(i).abs,7,'loess');
end
% update function handle fields
qyupdate(mydata_cor)
% unpack absorbance data within a selected range into a simple matrix: 
% Z is matrix of aborbance values, Y is vector of wavelengths, X is vector
% of elapsed times in minutes.
clear X Y Z
Y = 430:540;
for i = 1:length(mydata_cor)
    X(i,1) = mydata_cor(i).extra.time/60; % elapsed time in minutes
    Z(:,i) = mydata_cor(i).absf(Y); % 
end


%% Create a contour plot of the absorbance data
figure(1); clf;

colormap(batlow)
cntr=contourf(X, Y, Z, 40, 'LineColor', 'none');
% clim([0 0.5])
c=colorbar;
c.Location='north';
c.AxisLocation='in';
c.Color='white';
c.Label.FontSize=15;
c.Label.String = 'Absorbance (AU)';
ax=gca;
ax.FontSize=15;
ax.LineWidth=1;
xlabel('Time (min)');
ylabel('Wavelength (nm)');

ylim([min(Y) max(Y)])
% check mydata_cor(end).extra.time/60 to get time in minutes of last data
xlim([0 138]) 
